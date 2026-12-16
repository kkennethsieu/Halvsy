//
//  VenmoSection.swift
//  receipt-parser
//

import SwiftUI

struct VenmoSection: View {
    let username: String?
    let amount: Decimal
    let onEdit: () -> Void
    let onRequest: () -> Void

    var body: some View {
        if let username, !username.isEmpty {
            HStack(spacing: Spacing.sm) {
                Button(action: onEdit) {
                    HStack(spacing: Spacing.xs) {
                        Text("@\(username)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        Image(systemName: "pencil")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Edit Venmo username, currently \(username)")

                Spacer()

                Button(action: onRequest) {
                    Label("Request \(amount.usd)", systemImage: "arrow.up.forward.app")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, Spacing.sm)
                        .foregroundStyle(.white)
                        .background(Capsule().fill(amount > 0 ? Color.accentColor : Color.gray.opacity(0.4)))
                }
                .buttonStyle(.plain)
                .disabled(amount <= 0)
            }
        } else {
            Button(action: onEdit) {
                Label("Add Venmo username", systemImage: "at")
                    .font(.subheadline.weight(.medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.sm)
                    .foregroundStyle(Color.accentColor)
                    .overlay(
                        Capsule().strokeBorder(Color.accentColor.opacity(0.5), lineWidth: 1)
                    )
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    VStack(spacing: Spacing.lg) {
        VenmoSection(username: "jackson-v", amount: 12.54, onEdit: {}, onRequest: {})
        VenmoSection(username: nil, amount: 12.54, onEdit: {}, onRequest: {})
        VenmoSection(username: "sam", amount: 0, onEdit: {}, onRequest: {})
    }
    .padding()
}
