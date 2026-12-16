//
//  ReceiptHeader.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/2/26.
//

import SwiftUI

/// Restaurant name, date, and total at the top of a screen
struct ReceiptHeader: View {
    let receipt: Receipt
    let grandTotal: Decimal

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(receipt.merchant ?? "Receipt")
                    .font(.title3.bold())
                if let date = receipt.date {
                    Text(date, format: .dateTime.month().day().year())
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: Spacing.xxs) {
                Text(grandTotal, format: .usd)
                    .font(.amountLarge)
                    .monospacedDigit()
                Text("Total")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .animation(.easeIn(duration: 0.2), value: grandTotal)
    }
}

#Preview {
    VStack(spacing: 24) {
        // Full receipt: merchant, date, and total
        ReceiptHeader(
            receipt: Receipt(
                merchant: "Lazy Dog Restaurant & Bar",
                date: .now,
                items: [
                    ReceiptItem(name: "Turkey Burger", price: 12.00),
                    ReceiptItem(name: "Iced Tea", price: 3.00),
                ],
                total: 59.64
            ),
            grandTotal: 59.64
        )

        // No merchant or date found by the parser
        ReceiptHeader(
            receipt: Receipt(
                items: [
                    ReceiptItem(name: "Burger", price: 14.50),
                    ReceiptItem(name: "Fries", price: 4.00),
                ],
                total: 20.17
            ),
            grandTotal: 20.17
        )
    }
    .padding()
}
