//
//  AmountRow.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/3/26.
//


import SwiftUI

/// "Label ............ $12.00"
struct AmountRow: View {
    let label: String
    let amount: Decimal
    var style: Style = .normal

    enum Style {
        case normal     // regular rows
        case bold       // totals
        case detail     // smaller, inside a breakdown
    }

    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(style == .bold ? .primary : .secondary)
            Spacer()
            Text(amount, format: .usd)
                .monospacedDigit()
        }
        .font(font)
    }

    private var font: Font {
        switch style {
        case .normal: .body
        case .bold:   .headline
        case .detail: .subheadline
        }
    }
}

#Preview {
    VStack(spacing: 10) {
        AmountRow(label: "Subtotal", amount: 50.95)
        AmountRow(label: "Tax", amount: 4.25, style: .detail)
        AmountRow(label: "Total", amount: 55.20, style: .bold)
    }
    .padding()
}
