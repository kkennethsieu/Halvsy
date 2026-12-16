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
