//
//  PersonChip.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/2/26.
//

import SwiftUI

// MARK: - PersonChip

/// A tappable name chip: outlined when off, tinted in the person's color when on
struct PersonChip: View {
    let name: String
    let color: Color
    let isSelected: Bool

    var body: some View {
        HStack(spacing: Spacing.xs + 2) {
            AvatarView(name: name, color: color, size: 24)
            Text(name)
                .font(.subheadline.weight(.medium))
                .lineLimit(1)
        }
        .padding(.leading, Spacing.xs)
        .padding(.trailing, Spacing.md)
        .padding(.vertical, Spacing.xs)
        .chipStyle(isSelected: isSelected, tint:color)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

#Preview {
    HStack {
        PersonChip(name: "Ken", color: AvatarView.color(for: 0), isSelected: true)
        PersonChip(name: "Sam", color: AvatarView.color(for: 1), isSelected: false)
    }
    .padding()
}
