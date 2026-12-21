//
//  ParseStatusBanner.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/2/26.
//


import SwiftUI

/// Green when the items add up, orange when something looks off
struct ParseStatusBanner: View {
    let check: ParseCheck

    var onDismiss: (() -> Void)? = nil

    private var tint: Color { check.addsUp ? .green : .orange }

    private var title: String {
        check.addsUp ? "Receipt read successfully" : "Double-check the items"
    }

    private var message: String {
        let sum = check.itemsSum.formatted(.currency(code: "USD"))
        if check.addsUp {
            return "Items add up to \(sum)"
        }
        if let subtotal = check.subtotal {
            let diff = subtotal - check.itemsSum
            let amount = abs(diff).formatted(.currency(code: "USD"))
            return diff > 0
                ? "\(amount) short of the subtotal. An item may be missing."
                : "\(amount) over the subtotal. An item may be extra or misread."
        }
        return "Items add up to \(sum). Some may be missing or misread."
    }

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.sm + 2) {
            Image(systemName: check.addsUp ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(tint)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(tint)
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            
            if let onDismiss {
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(Spacing.md)
        .background(RoundedRectangle(cornerRadius: Radius.small).fill(tint.opacity(0.12)))
        .animation(.default, value: check.addsUp)
    }
}

#Preview {
    VStack(spacing: 16) {
        // ✅ Items match the subtotal: 12.00 + 11.50 = 23.50
        ParseStatusBanner(check: ParseCheck(Receipt(
            items: [
                ReceiptItem(name: "Turkey Burger", price: 12.00),
                ReceiptItem(name: "Chicken Pot Pie", price: 11.50),
            ],
            subtotal: 23.50
        )))

        // ✅ No subtotal, but items + tax match the total: 23.50 + 2.25 = 25.75
        ParseStatusBanner(check: ParseCheck(Receipt(
            items: [
                ReceiptItem(name: "Turkey Burger", price: 12.00),
                ReceiptItem(name: "Chicken Pot Pie", price: 11.50),
            ],
            tax: 2.25,
            total: 25.75
        )))

        // ⚠️ Items don't match the subtotal (an item was probably missed)
        ParseStatusBanner(check: ParseCheck(Receipt(
            items: [
                ReceiptItem(name: "Turkey Burger", price: 12.00),
                ReceiptItem(name: "Chicken Pot Pie", price: 11.50),
            ],
            subtotal: 26.50
        )))

        // ⚠️ No subtotal, and items + tax don't match the total
        ParseStatusBanner(check: ParseCheck(Receipt(
            items: [
                ReceiptItem(name: "Turkey Burger", price: 12.00),
            ],
            tax: 2.25,
            total: 30.00
        )))
    }
    .padding()
}
