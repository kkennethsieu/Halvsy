//
//  RuleReceiptParser.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import Foundation

enum RowKind { case item, subtotal, tax, fee, tip, discount, total, ignore }

func kind(of name: String) -> RowKind {
    let u = name.uppercased()
    func has(_ words: [String]) -> Bool {words.contains {u.contains($0)}}
    
    if has(["SUGGESTED", "TIP GUIDE", "TIP CALC"]) { return .ignore }
    if has(["SUBTOTAL", "SUB TOTAL"])               { return .subtotal }
    if has(["TAX"])                                 { return .tax }
    if has(["TIP", "GRATUITY"])                     { return .tip }
    if has(["SERVICE CHARGE", "FEE", "SURCHARGE"])  { return .item }
    if has(["DISCOUNT", "COUPON", "SAVINGS", "PROMO"]) { return .discount }
    if has(["TOTAL", "AMOUNT DUE", "BALANCE DUE"])  { return .total }
    if has(["CHANGE", "CHARGE", "CASH", "VISA", "MASTERCARD", "AMEX",
            "DISCOVER", "DEBIT", "CREDIT", "TENDER", "AUTHORIZED"]) { return .ignore }
    return .item
}

// "December 14, 20", "DEC 14" … but not "MARGARINE 3.99"
func isDate(_ row: String) -> Bool {
    let months = /\b(JAN(UARY)?|FEB(RUARY)?|MAR(CH)?|APR(IL)?|MAY|JUNE?|JULY?|AUG(UST)?|SEPT?(EMBER)?|OCT(OBER)?|NOV(EMBER)?|DEC(EMBER)?)\.?\s+\d{1,2}\b/
    return row.uppercased().contains(months)
}

struct RuleReceiptParser: ReceiptParser {

    func parse(lines rows: [String]) async -> Receipt {
        let rows = rows.map(normalizeOCR)

        var items: [ReceiptItem] = []
        var subtotal: Decimal?
        var tax: Decimal?
        var tip: Decimal?
        var fee: Decimal?
        var discount: Decimal?
        var total: Decimal?

        let merchant = parseMerchant(in: rows)
        let date = parseDate(in: rows)
        
        for row in rows {
            if total != nil {
                continue
            }
            if isDate(row) {
                continue
            }

            guard let (name, price) = splitLine(row) else {continue}
            
            let kind = kind(of: name)
            switch kind {
            case .subtotal: subtotal = price
            case .tax:      tax = (tax ?? 0) + price
            case .tip:      tip = (tip ?? 0) + price
            case .fee:      fee = (fee ?? 0) + price
            case .discount: discount = (discount ?? 0) + price
            case .total:    if total == nil { total = price }
            case .ignore:   break
            case .item:
                guard total == nil, price != 0 else {continue}
                
                let (quantity, _) = splitQuantity(name)

                items.append(ReceiptItem(name: cleanName(name), quantity: quantity, price: price))
            }
        }
        // Repair: if items + extras = total, the subtotal is the misread one
        let itemSum = items.map(\.price).reduce(0, +)
        let extras = (tax ?? 0) + (tip ?? 0) + (fee ?? 0) + (discount ?? 0)
        if let total, itemSum + extras == total, subtotal != itemSum {
            subtotal = itemSum
        }

//        #if DEBUG
//        print("\n🏪 merchant: \(merchant ?? "—")")
//        print("📅 date:     \(date.map { $0.formatted() } ?? "—")")
//        print("\n🛒 ITEMS (\(items.count))")
//        items.forEach { print("   \($0.price)  │  \($0.name.isEmpty ? "(no name)" : $0.name)") }
//        print("\n💰 TOTALS")
//        print("   items sum: \(itemSum)")
//        print("   subtotal:  \(subtotal.map { "\($0)" } ?? "—")")
//        print("   tax:       \(tax.map { "\($0)" } ?? "—")")
//        print("   tip:       \(tip.map { "\($0)" } ?? "—")")
//        print("   fee:       \(fee.map { "\($0)" } ?? "—")")
//        print("   discount:  \(discount.map { "\($0)" } ?? "—")")
//        print("   total:     \(total.map { "\($0)" } ?? "—")")
//        if let total {
//            print("   items + extras = total? \(itemSum + extras == total ? "✅" : "❌ (off by \(total - itemSum - extras))")")
//        }
//        #endif

        var receipt = Receipt(items: items)
        receipt.merchant = merchant
        receipt.date = date
        receipt.subtotal = subtotal
        receipt.tax = tax
        receipt.total = total
        receipt.gratuity = tip
        return receipt
    }
}
