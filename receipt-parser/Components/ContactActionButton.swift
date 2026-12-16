//
//  ContactActionButton.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/10/26.
//

import SwiftUI

/// Half-width button: "＋ Venmo" when empty, "Request" once a username is saved
struct ContactActionButton: View {
    let hasValue: Bool
    let addLabel: String
    let addIcon: String
    let actionLabel: String
    let actionIcon: String
    var isActionEnabled = true
    let onEdit: () -> Void
    let onAction: () -> Void

    var body: some View {
        if hasValue {
            Button(action: onAction) {
                Label(actionLabel, systemImage: actionIcon)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.sm)
                    .foregroundStyle(.white)
                    .background(Capsule().fill(isActionEnabled ? Color.accentColor : Color.gray.opacity(0.4)))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .disabled(!isActionEnabled)
            .contextMenu {
                Button("Edit", systemImage: "pencil", action: onEdit)
            }
        } else {
            Button(action: onEdit) {
                Label(addLabel, systemImage: addIcon)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.sm)
                    .foregroundStyle(Color.accentColor)
                    .overlay(Capsule().strokeBorder(Color.accentColor.opacity(0.5), lineWidth: 1))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Ready-made versions

extension ContactActionButton {
    static func venmo(username: String?, amount: Decimal,
                      onEdit: @escaping () -> Void,
                      onRequest: @escaping () -> Void) -> ContactActionButton {
        ContactActionButton(
            hasValue: !(username ?? "").isEmpty,
            addLabel: "Venmo",
            addIcon: "plus",
            actionLabel: "Request",
            actionIcon: "arrow.up.forward.app",
            isActionEnabled: amount > 0,
            onEdit: onEdit,
            onAction: onRequest
        )
    }

    static func text(phone: String?, amount: Decimal,
                     onEdit: @escaping () -> Void,
                     onText: @escaping () -> Void) -> ContactActionButton {
        ContactActionButton(
            hasValue: !(phone ?? "").isEmpty,
            addLabel: "Phone",
            addIcon: "plus",
            actionLabel: "Text",
            actionIcon: "message",
            isActionEnabled: amount > 0,
            onEdit: onEdit,
            onAction: onText
        )
    }
}

#Preview {
    VStack(spacing: Spacing.lg) {
        HStack(spacing: Spacing.sm) {   // nothing added
            ContactActionButton.venmo(username: nil, amount: 12.54, onEdit: {}, onRequest: {})
            ContactActionButton.text(phone: nil, amount: 12.54, onEdit: {}, onText: {})
        }
        HStack(spacing: Spacing.sm) {   // Venmo only
            ContactActionButton.venmo(username: "sam", amount: 12.54, onEdit: {}, onRequest: {})
            ContactActionButton.text(phone: nil, amount: 12.54, onEdit: {}, onText: {})
        }
        HStack(spacing: Spacing.sm) {   // both
            ContactActionButton.venmo(username: "sam", amount: 12.54, onEdit: {}, onRequest: {})
            ContactActionButton.text(phone: "5551234567", amount: 12.54, onEdit: {}, onText: {})
        }
    }
    .padding()
}
