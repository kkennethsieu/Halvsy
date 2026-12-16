//
//  ScanErrors.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import Foundation

enum ScanErrors: LocalizedError {
    case couldNotLoadImage
    case visionFailed
    case noTextFound
    case noItemsFound
    
    var errorDescription: String?{
        switch self{
        case .couldNotLoadImage:
            "Couldn't open that photo. Try a different one."
        case .visionFailed:
            "Something went wrong reading the receipt. Try again."
        case .noTextFound:
            "Couldn't find any text. Try better lighting or a closer photo."
        case .noItemsFound:
            "Found text, but no items with prices. You can add items manually"
        }
    }
}
