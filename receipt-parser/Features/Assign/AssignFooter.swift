//
//  AssignFooter.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//


import SwiftUI

/// Total, assignment progress, and the Review Split button
struct AssignFooter: View {
    @Environment(SplitSession.self) private var session
    let onContinue: () -> Void

    var body: some View {
        let unassigned = session.unassignedItems.count
        let allAssigned = unassigned == 0

        HStack(spacing: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(session.grandTotal, format: .usd)
                    .font(.amountLarge)
                    .contentTransition(.numericText())

                Label(
                    allAssigned ? "All items assigned" : "\(unassigned) left to assign",
                    systemImage: allAssigned ? "checkmark.circle.fill" : "circle.dashed"
                )
                .font(.caption)
                .foregroundStyle(allAssigned ? Color.statusDone : Color.statusPending)
                .contentTransition(.numericText())
            }

            Spacer()

            Button(action: onContinue) {
                Text("Review Split")
                    .lineLimit(1)
                    .padding(.horizontal, Spacing.lg)
            }
            .buttonStyle(.primary)
            .fixedSize()
            .disabled(!allAssigned || session.receipt.items.isEmpty)
        }
        .footerStyle()
        .animation(.easeInOut(duration: 0.2), value: unassigned)
    }
}