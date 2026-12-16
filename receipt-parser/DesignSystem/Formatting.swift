//
//  Formatting.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//

import Foundation

extension FormatStyle where Self == Decimal.FormatStyle.Currency {
    /// Text(price, format: .usd)
    static var usd: Self { .currency(code: "USD") }
}

extension Decimal {
    /// "$12.50", for building strings
    var usd: String { formatted(.usd) }
}

extension Decimal {
    /// Parses what a user typed: "12", "12.5", "$1,200.00", "-5" → rounded to cents
    init?(userInput: String) {
        let cleaned = userInput
            .replacingOccurrences(of: "$", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespaces)
        guard let value = Decimal(string: cleaned) else { return nil }
        self = value.roundedToCents()
    }
}

