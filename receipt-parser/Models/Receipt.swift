//
//  Receipt.swift
//  receipt-parser
//

import DataDetection
import Foundation

struct Receipt: Codable, Equatable {
    var merchant: String?
    var date: Date?
    var items: [ReceiptItem]
    var subtotal: Decimal?
    var tax: Decimal?
    var total: Decimal?
    var gratuity: Decimal?

    var itemsSum: Decimal { items.reduce(0) { $0 + $1.price } }

    var addsUp: Bool {
        if let subtotal {
            return itemsSum == subtotal
        }
        if let total {
            return itemsSum + (tax ?? 0) + (gratuity ?? 0) == total
        }
        return false
    }
}

struct ReceiptItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var quantity: Int = 1
    var price: Decimal

    var unitPrice: Decimal { price / Decimal(quantity) }
}

// How well the parser read the receipt, captured once right after scanning

struct ParseCheck: Codable, Equatable {
    let addsUp: Bool
    let itemsSum: Decimal
    let subtotal: Decimal?

    init(_ receipt: Receipt) {
        addsUp = receipt.addsUp
        itemsSum = receipt.itemsSum
        subtotal = receipt.subtotal
    }
}
