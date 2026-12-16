//
//  ModelReceiptParser.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/16/26.
//

import Foundation
import FoundationModels

struct ModelReceiptParser: ReceiptParser {
    func parse(lines: [String]) async -> Receipt {
        guard SystemLanguageModel.default.availability == .available else {
            return Receipt(items: [])
        }
        let session = LanguageModelSession(
            instructions: """
                You read restaurant receipts that were scanned with OCR.
                Lines may have small OCR mistakes. Extract the receipt exactly as printed.
                Never invent items or prices that aren't in the text.
                """
        )

        do {
            let response = try await session.respond(
                to: aiInput(from: lines),
                generating: ParsedReceipt.self,
                options: GenerationOptions(samplingMode: .greedy)
            )
            #if DEBUG
            print("🤖 AI input:\n\(aiInput(from: lines))")
            #endif
            return response.content.toReceipt()
        } catch let err as LanguageModelSession.GenerationError {
            #if DEBUG
            print("🤖 description:", err.localizedDescription)
            print("🤖 reason:", err.failureReason ?? "—")
            print("🤖 suggestion:", err.recoverySuggestion ?? "—")
            if case .guardrailViolation(let context) = err {
                print("🤖 guardrail context:", context.debugDescription)
            }
            #endif
            return Receipt(items: [])
        } catch {
            // every other error type
            #if DEBUG
            print("🤖 error type:", type(of: error))
            print("🤖 error:", String(reflecting: error))
            #endif
            return Receipt(items: [])
        }
    }
}
