//
//  SplitCalculator.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import Foundation

struct PersonShare {
    var itemsShare: Decimal
    var taxShare: Decimal
    var tipShare: Decimal
    var total: Decimal { itemsShare + taxShare + tipShare }
}

extension Decimal {
    /// Rounds to 2 decimal places: 3.3333 → 3.33, 3.335 → 3.34
    func roundedToCents() -> Decimal {
        var value = self
        var result = Decimal()
        NSDecimalRound(&result, &value, 2, .plain)
        return result
    }
}

func calculateShares(
    receipt: Receipt,
    people: [Person],
    assignments: [ReceiptItem.ID: Set<Person.ID>],
    tip: Decimal? = nil,
    tax: Decimal? = nil
) -> [Person.ID: PersonShare] {

    // Everyone starts at 0.
    var itemShares: [Person.ID: Decimal] = [:]
    for person in people {
        itemShares[person.id] = 0
    }

    // step 1: Split each item among the people sharing it

    for item in receipt.items {
        let sharers = assignments[item.id, default: []]
        guard !sharers.isEmpty else { continue }

        let curTotal = item.price / Decimal(sharers.count)
        for people in sharers {
            itemShares[people, default: 0] += curTotal
        }
    }

    // step 2: total assigned subtotal

    var subtotal: Decimal = 0

    for total in itemShares.values {
        subtotal += total
    }

    // step 3: calculate tax & tip
    let tax = tax ?? receipt.tax ?? 0
    let tip = tip ?? receipt.gratuity ?? 0

    var shares: [Person.ID: PersonShare] = [:]

    for (personID, total) in itemShares {
        let fraction = subtotal == 0 ? 0 : total / subtotal

        let sharedTax = fraction * tax
        let sharedTip = fraction * tip
        shares[personID] = PersonShare(
            itemsShare: total.roundedToCents(),
            taxShare: sharedTax.roundedToCents(),
            tipShare: sharedTip.roundedToCents()
        )
    }

    // step 4: fix leftover pennies so the shares add up exactly

    // What the group really owes (nothing, if nothing was assigned)
    let target = subtotal == 0 ? 0 : (subtotal + tax + tip).roundedToCents()

    // What the rounded shares currently add up to
    let roundedSum = shares.values.map(\.total).reduce(0, +)
    let leftover = target - roundedSum  // usually 0, or a cent or two

    // Give the leftover to the person paying the most
    if leftover != 0,
        let biggest = shares.max(by: { $0.value.total < $1.value.total })?.key
    {
        shares[biggest]?.itemsShare += leftover
    }

    return shares

}
