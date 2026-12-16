//
//  SuccessCard.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/3/26.
//

import SwiftUI

// MARK: - Success Card

struct SuccessCard: View {
    let merchant: String?
    let grandTotal: Decimal

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.largeTitle)
                .foregroundStyle(.green)

            VStack(alignment: .leading, spacing: 2) {
                Text("Receipt Split!")
                    .font(.headline)
                Text(merchant ?? "Restaurant")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(grandTotal, format: .currency(code: "USD"))
                    .font(.title3.bold())
                    .monospacedDigit()
                Text("Total")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .cardStyle()
    }
}
