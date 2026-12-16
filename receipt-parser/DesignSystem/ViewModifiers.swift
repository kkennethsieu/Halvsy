//
//  ViewModifiers.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//

import SwiftUI

extension View {
    /// Standard card: padded, rounded, on the card background, with a soft shadow
    func cardStyle(padding: CGFloat = Spacing.lg) -> some View {
        self
            .padding(padding)
            .background(Color.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: Radius.card))
            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
    }

    /// Pinned bottom bar with the translucent system material
    func footerStyle() -> some View {
        self
            .padding(.horizontal, Spacing.xl)
            .padding(.vertical, Spacing.md)
            .background(.bar)
    }

    /// Grouped gray background for full screens
    func screenBackground() -> some View {
        background(Color.screenBackground)
    }

    /// Capsule chip: outlined when off, filled with a tint when on
    func chipStyle(isSelected: Bool, tint: Color = .accentColor, filled: Bool = false) -> some View {
        self
            .background(
                Capsule().fill(isSelected ? (filled ? tint : tint.opacity(0.15)) : .clear)
            )
            .overlay(
                Capsule().strokeBorder(isSelected ? (filled ? .clear : tint) : Color.subtleBorder, lineWidth: 1)
            )
            .contentShape(Capsule())
    }
}
