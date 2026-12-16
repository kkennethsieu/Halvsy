//
//  AvatarView.swift
//  receipt-parser
//

import SwiftUI

/// A colored circle with a person's initials
struct AvatarView: View {
    let name: String
    let color: Color
    var size: CGFloat = 40

    /// "Ken" → "K", "Ken Sieu" → "KS", "  sam " → "S", "" → "?"
    private var initials: String {
        let words = name
            .split(separator: " ")
            .prefix(2)                                  // at most 2 letters
        let letters = words.compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.42, weight: .semibold, design: .rounded))
            .minimumScaleFactor(0.5)
            .lineLimit(1)
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Circle().fill(color.gradient))
    }
}

// MARK: - Colors

extension AvatarView {
    /// The color palette, shared by every screen
    static let palette: [Color] = [.blue, .orange, .green, .purple, .pink, .teal, .indigo, .mint]

    /// Same index always gets the same color
    static func color(for index: Int) -> Color {
        palette[abs(index) % palette.count]
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        HStack(spacing: 12) {
            AvatarView(name: "Ken", color: AvatarView.color(for: 0))
            AvatarView(name: "Ken Sieu", color: AvatarView.color(for: 1))
            AvatarView(name: "  sam  ", color: AvatarView.color(for: 2))
            AvatarView(name: "", color: AvatarView.color(for: 3))
        }

        HStack(spacing: 12) {
            AvatarView(name: "Alex", color: AvatarView.color(for: 4), size: 24)
            AvatarView(name: "Alex", color: AvatarView.color(for: 5), size: 40)
            AvatarView(name: "Alex", color: AvatarView.color(for: 6), size: 64)
        }
    }
    .padding()
}
