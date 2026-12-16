//
//  ParsedReceipt.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/16/26.
//

import FoundationModels
import Foundation

@Generable
struct ParsedReceipt {
    @Guide(description: "The restaurant or store name, usually near the top")
    var merchant: String?

    @Guide(
        description:
            "The date exactly as printed on the receipt, like 12/13/2026"
    )
    var date: String?

    @Guide(
        description:
            "Every line that has its own price, top to bottom. Lines without a price, like 'Mild' or 'Combo Side', are modifiers, not items. A service charge is considered an item."
    )
    var items: [ParsedItem]

    var subtotal: Decimal?
    var tax: Decimal?

    var total: Decimal?

    @Guide(description: """
        Only an amount on a line labeled Tip or Gratuity that is included in the Total. \
        If the receipt only shows suggested tip percentages, leave this empty.
        """)
    var gratuity: Decimal?
}

@Generable
struct ParsedItem {
    @Guide(
        description:
            "Item name without menu numbers like '#6' and without the quantity"
    )
    var name: String

    @Guide(.range(1...99))
    var quantity: Int?

    @Guide(description: "The price printed for this line")
    var price: Decimal
}


extension ParsedReceipt {
    func toReceipt() -> Receipt {
        Receipt(
            merchant: merchant,
            date: date.flatMap(parseReceiptDate),
            items: items.map {
                ReceiptItem(
                    name: $0.name,
                    quantity: $0.quantity ?? 1,
                    price: $0.price.roundedToCents()
                )
            },
            subtotal: subtotal?.roundedToCents(),
            tax: tax?.roundedToCents(),
            total: total?.roundedToCents(),
            gratuity: gratuity?.roundedToCents()
        )
    }
}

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
