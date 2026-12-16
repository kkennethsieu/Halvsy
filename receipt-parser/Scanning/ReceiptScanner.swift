//
//  ReceiptScanner.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import Foundation
import Vision

struct ReceiptScanner {
    let ruleParser = RuleReceiptParser()
    let aiParser = ModelReceiptParser()
    
    func scan(_ data: Data) async throws -> (receipt: Receipt, image: Data) {
        // step 1: straighten the image
        let flat = await flatten(data)
        
        let observations: [DocumentObservation]
        do {
            observations = try await RecognizeDocumentsRequest().perform(on: flat)
        } catch {
            print("❌ RecognizeDocumentsRequest failed:", error)
            throw ScanErrors.visionFailed
        }

        guard let doc = observations.first?.document else {
            print("❌ No document found")
            throw ScanErrors.noTextFound
        }
        
        let boxes = doc.text.lines.map {
            LineBox(text: $0.transcript, points: $0.boundingRegion.points)
        }
        
        let rows = groupRows(boxes)
        guard !rows.isEmpty else { throw ScanErrors.noTextFound }
        
//        #if DEBUG
//
//        rows.enumerated().forEach { print(String(format: "%3d", $0), "│", $1) }
//        
//        // Returns the index of the first row containing any keyword
//        func firstRow(in rows: [String], containing keywords: [String]) -> Int? {
//            rows.firstIndex { row in
//                let upper = row.uppercased()
//                return keywords.contains { upper.contains($0) }
//            }
//        }
//
//        let subtotalIndex = firstRow(in: rows, containing: ["SUBTOTAL", "SUB TOTAL"]) ?? rows.endIndex
//        let itemRows = rows[..<subtotalIndex]
//            .filter { !prices(in: $0).isEmpty }
//        
//        func amount(in rows: [String], keywords: [String], excluding: [String] = []) -> Decimal? {
//            rows.first { row in
//                let upper = row.uppercased()
//                return keywords.contains { upper.contains($0) }
//                    && !excluding.contains { upper.contains($0) }
//            }
//            .flatMap { prices(in: $0).last }
//        }
//
//        let subtotal = amount(in: rows, keywords: ["SUBTOTAL", "SUB TOTAL"])
//        let tax      = amount(in: rows, keywords: ["TAX"])
//        let total    = amount(in: rows, keywords: ["TOTAL"], excluding: ["SUBTOTAL", "SUB TOTAL"])
//        
//        dump(doc)
//
//        print("\n🛒 ITEMS (\(itemRows.count))")
//        for row in itemRows {
//            if let (name, price) = splitLine(row) {
//                print("   \(price)  │  \(name.isEmpty ? "(no name)" : name)")
//            }
//        }
//
//        let itemSum = itemRows.compactMap { splitLine($0)?.price }.reduce(0, +)
//        print("\n💰 TOTALS")
//        print("   items sum: \(itemSum)")
//        print("   subtotal:  \(subtotal.map { "\($0)" } ?? "—")")
//        print("   tax:       \(tax.map { "\($0)" } ?? "—")")
//        print("   total:     \(total.map { "\($0)" } ?? "—")")
//
//        if let subtotal, let tax, let total {
//            print("   items = subtotal?       \(itemSum == subtotal ? "✅" : "❌")")
//            print("   subtotal + tax = total? \(subtotal + tax == total ? "✅" : "❌")")
//        }
//        #endif
        
//        // 1. Rules
//        let ruleReceipt = await ruleParser.parse(lines: rows)
//        if !ruleReceipt.items.isEmpty, ruleReceipt.addsUp {
//            print("Used Rule Receipt")
//            return (ruleReceipt, flat)
//        }
//        
//        // 2. Ai
//        let aiReceipt = await aiParser.parse(lines: rows)
//        if !aiReceipt.items.isEmpty, aiReceipt.addsUp {
//            print("Used AI Receipt")
//            return (aiReceipt, flat)
//        }
//
//        // 3. Neither
//        let fallback = ruleReceipt.items.isEmpty ? aiReceipt : ruleReceipt
//        
//        guard !fallback.items.isEmpty else { throw ScanErrors.noItemsFound }
//
//        print("used fallback receipt")
//        return (fallback, flat)
        let aiReceipt = await aiParser.parse(lines: rows)
        print("Used AI Parser")
        return (aiReceipt, flat)
    }
    
    
    #if DEBUG
    private func dump(_ doc: DocumentObservation.Container) {
        print("\n📄 LINES (\(doc.text.lines.count))")
        for (i, line) in doc.text.lines.enumerated() {
            print(String(format: "%3d", i), "│", line.transcript)
        }
        print()
    }
    #endif
    
}
