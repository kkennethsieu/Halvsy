//
//  PeopleFooter.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//


import SwiftUI

/// Count stepper and the Split button
struct PeopleFooter: View {
    let count: Int
    let canContinue: Bool
    let onAdd: () -> Void
    let onRemoveLast: () -> Void
    let onContinue: () -> Void

    var body: some View {
        HStack(spacing: Spacing.lg) {
            CountStepper(count: count, onDecrement: onRemoveLast, onIncrement: onAdd)

            Button("Split", action: onContinue)
                .buttonStyle(.primary)
                .disabled(!canContinue)
                .animation(.easeInOut(duration: 0.25), value: canContinue)
        }
        .footerStyle()
    }
}
