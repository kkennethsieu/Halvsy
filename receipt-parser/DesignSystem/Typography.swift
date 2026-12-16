//
//  Typography.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//

import SwiftUI

extension Font {
    // Money in rows and cards
    static let amount = Font.headline.monospacedDigit()
    // Big money: headers, footers, totals
    static let amountLarge = Font.title3.bold().monospacedDigit()
    // Small uppercase-style labels and captions
    static let label = Font.caption.weight(.semibold)
}

