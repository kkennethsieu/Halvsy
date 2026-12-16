//
//  SplitRecord.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/3/26.
//

import Foundation
import SwiftData

struct SplitData: Codable, Equatable {
    var receipt: Receipt
    var people: [Person]
    var assignments: [ReceiptItem.ID: Set<Person.ID>]
    var tip: Decimal
    var tipPercent: Int?
    var taxRate: Decimal?
    var parseCheck: ParseCheck?
    
    static let empty = SplitData(receipt: Receipt(items: []), people: [],
                                 assignments: [:], tip: 0, tipPercent: nil, taxRate: nil, parseCheck: nil)
}

extension SplitData {
    var tax: Decimal {
        guard let taxRate else { return receipt.tax ?? 0 }
        return (receipt.itemsSum * taxRate).roundedToCents()
    }

    var tipAmount: Decimal {
        guard let tipPercent else { return tip }
        return (receipt.itemsSum * Decimal(tipPercent) / 100).roundedToCents()
    }

    var grandTotal: Decimal {
        receipt.itemsSum + tax + tipAmount
    }
}

// Split saved on the device: A draft until isCompleted

@Model
final class SplitRecord {
    var createdAt: Date
    var isCompleted: Bool
    var data: SplitData
    
    // store the scanned receipt photo
    @Attribute(.externalStorage) var receiptImage: Data? = nil
    
    init(data: SplitData){
        createdAt = .now
        isCompleted = false
        self.data = data
    }
}


extension SplitRecord {
    convenience init(scanned receipt: Receipt) {
        // Tax rate from the receipt's own numbers, e.g. 4.59 / 50.95 ≈ 9%
        let base = receipt.subtotal ?? receipt.itemsSum
        let rate: Decimal? = {
            guard let tax = receipt.tax, base > 0 else { return nil }
            return tax / base
        }()
        
        self.init(data: SplitData(
            receipt: receipt,
            people: [],
            assignments: [:],
            tip: receipt.gratuity ?? 0,
            tipPercent: nil,
            taxRate: rate,
            parseCheck: ParseCheck(receipt)
        ))
    }
    
    var grandTotal: Decimal { data.grandTotal }
    
}
