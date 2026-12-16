//
//  Inp.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/16/26.
//

import Foundation

/// Keeps only the items + totals part of the receipt.
/// Drops payment info, staff names and phone numbers, and stops after the Total line.
func aiInput(from rows: [String]) -> String {
    let dropWords = ["visa", "mastercard", "amex", "discover", "card", "auth",
                     "approval", "server", "cashier", "transaction"]

    var kept: [String] = []
    for row in rows {
        let lower = row.lowercased()

        // Keep the Total line, then stop: suggested tips and payment info come after it
        if lower.contains("total"), !lower.contains("subtotal"), !lower.contains("sub total") {
            kept.append(row)
            break
        }

        if dropWords.contains(where: lower.contains) { continue }       // payment, staff
        if row.contains(/x{4,}/) { continue }                            // masked card: xxxxxxxx6346
        if row.contains(/\d{3}[-.\s]\d{3}[-.\s]\d{4}/) { continue }      // phone: 626-219-6935

        kept.append(row)
    }
    return kept.joined(separator: "\n")
}
