//
//  PersonShareCard.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/3/26.
//


import SwiftUI

/// One person's total, expandable to show what they're paying for
struct PersonShareCard: View {
    let person: Person
    let color: Color
    let share: PersonShare?
    let portions: [ItemPortion]
    let isExpanded: Bool
    let onToggle: () -> Void
    
    let isYou: Bool
    let venmoUsername: String?
    let onEditVenmo: () -> Void
    let onRequest: () -> Void
    let onShowContact: () -> Void
    let onText: () -> Void

    private var total: Decimal { share?.total ?? 0 }


    var body: some View {
        VStack(spacing: 0) {
            // Header: the whole row is tappable
            header

            // Details: items, then the items/tax/tip breakdown
            if !isYou {
                HStack(spacing: Spacing.sm) {
                    ContactActionButton.venmo(
                        username: person.venmoUsername,
                        amount: total,
                        onEdit: onShowContact,
                        onRequest: onRequest
                    )
                    ContactActionButton.text(
                        phone: person.phoneNumber,
                        amount: total,
                        onEdit: onShowContact,
                        onText: onText
                    )
                }
                .padding(.top, Spacing.md)
            }

            if isExpanded {
                details
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            
        }
        .cardStyle()
    }
    
    // MARK: - HEader
    
    private var header: some View {
        Button(action: onToggle) {
            HStack(spacing: Spacing.md) {
                AvatarView(name: person.name, color: color, size: 36)

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    HStack(spacing: Spacing.xs) {
                        Text(person.name)
                            .font(.body.weight(.medium))
                        if isYou {
                            Text("You")
                                .font(.label)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, Spacing.xs + 2)
                                .padding(.vertical, Spacing.xxs)
                                .background(Capsule().fill(Color.controlFill))
                        }
                        Button(action: onShowContact) {
                            Image(systemName: "info.circle")
                                .font(.title3)
                                .foregroundStyle(Color.accentColor)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Contact info for \(person.name)")
                        
                    }
                    Text(itemsLabel)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(total, format: .usd)
                    .font(.amount)

                Image(systemName: "chevron.down")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Details

    private var details: some View {
        VStack(spacing: Spacing.sm) {
            Divider()
                .padding(.vertical, Spacing.xs)

            ForEach(portions) { portion in
                HStack(spacing: Spacing.xs) {
                    Text(portion.item.name)
                    if portion.sharedWith > 1 {
                        Text("÷\(portion.sharedWith)")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    Spacer()
                    Text(portion.amount, format: .usd)
                        .monospacedDigit()
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            Divider()
                .padding(.vertical, Spacing.xs)

            AmountRow(label: "Items", amount: share?.itemsShare ?? 0, style: .detail)
            AmountRow(label: "Tax", amount: share?.taxShare ?? 0, style: .detail)
            AmountRow(label: "Tip", amount: share?.tipShare ?? 0, style: .detail)
        }
        .padding(.top, Spacing.sm)
    }
    

    private var itemsLabel: String {
        let count = portions.count
        return "\(count) \(count == 1 ? "item" : "items")"
    }
}
