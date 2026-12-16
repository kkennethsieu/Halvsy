//
//  AddItemButton.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//


import SwiftUI

/// A dashed card at the end of the list for adding a missing item
struct AddItemButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                Image(systemName: "plus")
                    .font(.headline)
                    .foregroundStyle(Color.accentColor)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(Color.accentColor.opacity(0.12)))

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("Add item")
                        .font(.headline)
                    Text("Missing something from the receipt?")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding(Spacing.lg)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: Radius.card)
                    .fill(Color.cardBackground.opacity(0.5))
            )
            .overlay(
                RoundedRectangle(cornerRadius: Radius.card)
                    .strokeBorder(Color.subtleBorder, style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
            )
            .contentShape(RoundedRectangle(cornerRadius: Radius.card))
        }
        .buttonStyle(PressableStyle())
    }
}

/// Shrinks slightly while pressed, so a plain card still feels tappable
private struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    VStack(spacing: Spacing.md) {
        AddItemButton { print("add") }
    }
    .padding()
    .screenBackground()
}
