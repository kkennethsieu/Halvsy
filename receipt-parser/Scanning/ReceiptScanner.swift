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
//        #if debug
//        dump(doc)
//        #endif

            // 1. Run both at the same time.
        async let ruleTask = ruleParser.parse(lines: rows)
        async let aiTask = aiParser.parse(lines: rows)

        let aiReceipt = await aiTask
        if !aiReceipt.items.isEmpty, aiReceipt.addsUp {
            #if DEBUG
            print("used ai receipt")
            #endif
            return (aiReceipt.withoutFreeItems(), flat)
        }

        let ruleReceipt = await ruleTask
        if !ruleReceipt.items.isEmpty, ruleReceipt.addsUp {
            #if DEBUG
            print("used rule receipt")
            #endif
            return (ruleReceipt.withoutFreeItems(), flat)
        }
//
//        // 2. Neither
        let candidates = [ruleReceipt, aiReceipt].filter {
            $0.looksLikeReceipt && $0.isGrounded(in: rows)
        }
        guard let fallback = candidates.first else { throw ScanErrors.noItemsFound }

        #if DEBUG
        print("used fallback receipt")
        #endif
        return (fallback.withoutFreeItems(), flat)
        
        // ai TEST
//        let aiReceipt = await aiParser.parse(lines: rows)
//        print("Used AI Parser")
//        return (aiReceipt.withoutFreeItems(), flat)
        
        // RULE TEST
//        let ruleReceipt = await ruleParser.parse(lines: rows)
//        print("used rule receipt")
//        return (ruleReceipt.withoutFreeItems(), flat)
        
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

extension Receipt {
    /// Removes $0.00 lines (free add-ons like "Rice (4 @0.00)")
    func withoutFreeItems() -> Receipt {
        var copy = self
        copy.items.removeAll { $0.price == 0 }
        return copy
    }
}
