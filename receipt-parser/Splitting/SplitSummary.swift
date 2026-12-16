//
//  SplitSummary.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/10/26.
//

import Foundation

extension SplitSession {
    /// "Hey Sam! Your share of Lazy Dog is $25.48."
    func textMessage(for person: Person, amount: Decimal) -> String {
        let place = receipt.merchant ?? "dinner"
        return "Hey \(person.name)! Your share of \(place) is \(amount.usd)."
    }
}
