//
//  SplitSession.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import Foundation
import Observation
import SwiftUI
// MARK: - Per-person items

/// One line on a person's breakdown: the item, their portion, and how many shared it
struct ItemPortion: Identifiable {
    let item: ReceiptItem
    let amount: Decimal          // this person's part of the item
    let sharedWith: Int          // number of people splitting it

    var id: ReceiptItem.ID { item.id }
}

@Observable
final class SplitSession {
    let record: SplitRecord
    
    // MARK: Var's coming in
    var receipt: Receipt
    var people: [Person]
    var assignments: [ReceiptItem.ID: Set<Person.ID>]
    var tip: Decimal
    var tipPercent: Int?
    var taxRate: Decimal?
    var parseCheck: ParseCheck?
    
    // MARK: Computed Vars
    var unassignedItems: [ReceiptItem] {
        receipt.items.filter { assignments[$0.id, default: []].isEmpty }
    }

    var grandTotal: Decimal { data.grandTotal }
    
    var tax: Decimal { data.tax }
    
    var tipAmount: Decimal { data.tipAmount }

    var shares: [Person.ID: PersonShare] {
        calculateShares(
            receipt: receipt,
            people: people,
            assignments: assignments,
            tip: tipAmount,
            tax: tax
        )
    }
    
    // MARK: Init
    init(record: SplitRecord){
        self.record = record
        let saved = record.data
        receipt = saved.receipt
        people = saved.people
        assignments = saved.assignments
        tip = saved.tip
        tipPercent = saved.tipPercent
        taxRate = saved.taxRate
        parseCheck = saved.parseCheck
    }
    
    var data: SplitData {
        SplitData(receipt: receipt, people: people, assignments: assignments,
                  tip: tip, tipPercent: tipPercent, taxRate: taxRate, parseCheck: parseCheck)
    }
    
    
    // MARK: - People
    
    func addPerson(named name: String){
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {return}
        people.append(Person(name:trimmed))
    }
    
    func removePerson(_ person: Person){
        people.removeAll{$0.id == person.id}
        
        for itemID in assignments.keys{
            assignments[itemID]?.remove(person.id)
        }
    }
    
    func updatePerson(_ person: Person) {
        guard let index = people.firstIndex(where: { $0.id == person.id }) else { return }
        people[index] = person
    }
    
    // MARK: - Items
    
    func removeItem(_ item: ReceiptItem){
        receipt.items.removeAll {$0.id == item.id}
        assignments[item.id] = nil
        
    }
    
    func updateItem(_ item: ReceiptItem){
        guard let index = receipt.items.firstIndex(where: {$0.id == item.id}) else { return }
        
        receipt.items[index] = item
    }
    
    func addItem(_ item: ReceiptItem){
        receipt.items.append(item)
    }
    
    // MARK: - Everything one person paid for

    func items(for person: Person) -> [ItemPortion] {
        receipt.items.compactMap { item in
            let sharers = assignments[item.id, default: []]
            guard sharers.contains(person.id) else { return nil }
            return ItemPortion(
                item: item,
                amount: (item.price / Decimal(sharers.count)).roundedToCents(),
                sharedWith: sharers.count
            )
        }
    }
    
    // MARK: - Assigning Items to people
    
    func toggleItem(_ person: Person, on item: ReceiptItem){
        var sharers = assignments[item.id, default: []]
        if sharers.contains(person.id){
            sharers.remove(person.id)
        } else {
            sharers.insert(person.id)
        }
        assignments[item.id] = sharers
    }
    
    func isAssigned(_ person: Person, on item: ReceiptItem) -> Bool{
        return assignments[item.id]?.contains(person.id) ?? false
    }
    
    func assignAllOnItem(on item: ReceiptItem){
        assignments[item.id] = Set(people.map(\.id))
    }
    
    // to determine the color
    
    func color(for person: Person) -> Color {
        let index = people.firstIndex { $0.id == person.id } ?? 0
        return AvatarView.color(for: index)
    }
    
    // MARK: - Tip & Tax
    
    func setTip(percent: Int) {
        tipPercent = percent
    }
    
    func setCustomTip(amount: Decimal) {
        tipPercent = nil
        tip = max(0, amount).roundedToCents()
    }
    func setTax(amount: Decimal) {
        guard receipt.itemsSum > 0 else {
            taxRate = nil
            receipt.tax = amount
            return
        }
        taxRate = amount / receipt.itemsSum
    }
    
    // MARK: - VENMO SETS
    
    func setVenmo(_ username: String, for person: Person) {
        guard let index = people.firstIndex(where: { $0.id == person.id }) else { return }
        let cleaned = username
            .trimmingCharacters(in: .whitespaces)
            .trimmingCharacters(in: CharacterSet(charactersIn: "@"))
        people[index].venmoUsername = cleaned.isEmpty ? nil : cleaned
    }

}
