//
//  TaxTipSection.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//

import SwiftUI

/// Tax and tip cards for the Assign screen
struct TaxTipSection: View {
    @Environment(SplitSession.self) private var session

    @State private var isEditingTax = false
    @State private var taxText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            taxCard
            tipCard

            Text(
                "Based on \(session.receipt.itemsSum.usd) before tax. Split by what each person ordered."
            )
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.horizontal, Spacing.xs)
        }
        .alert("Tax amount", isPresented: $isEditingTax) {
            TextField("0.00", text: $taxText)
                .keyboardType(.decimalPad)
            Button("Save") {
                if let amount = Decimal(userInput: taxText), amount >= 0 {
                    session.setTax(amount: amount)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Enter the tax shown on the receipt.")
        }
        .animation(.easeInOut(duration: 0.2), value: session.tax)
        .animation(.easeInOut(duration: 0.2), value: session.tipAmount)
    }

    // MARK: - Tax

    private var taxCard: some View {
        Button {
            taxText = session.tax > 0 ? "\(session.tax)" : ""
            isEditingTax = true
        } label: {
            HStack {
                Label("Tax", systemImage: "building.columns")
                Spacer()
                Text(session.tax, format: .usd)
                    .font(.amount)
                    .contentTransition(.numericText())
                Image(systemName: "pencil")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .cardStyle()
    }

    // MARK: - Tip

    private var tipCard: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                Label("Tip", systemImage: "heart")
                Spacer()
                Text(session.tipAmount, format: .usd)
                    .font(.amount)
                    .contentTransition(.numericText())
            }

            TipPicker(
                selected: session.tipPercent,
                base: session.receipt.itemsSum,
                onSelect: {
                    percent in session.setTip(percent: percent)
                },
                onCustom: { tip in session.setCustomTip(amount: tip) }
            )
        }
        .cardStyle()
    }
}
