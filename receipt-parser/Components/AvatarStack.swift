//
//  AvatarStack.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/2/26.
//


import SwiftUI

/// Overlapping avatars, like "👤👤👤 +2"
struct AvatarStack: View {
    let people: [Person]
    let color: (Person) -> Color
    var size: CGFloat = 28
    var maxShown = 4

    var body: some View {
        HStack(spacing: -size * 0.3) {          // negative spacing = overlap
            ForEach(people.prefix(maxShown)) { person in
                AvatarView(name: person.name, color: color(person), size: size)
                    .overlay(
                        Circle().stroke(Color(.systemGroupedBackground), lineWidth: 2)
                    )
            }
            if people.count > maxShown {
                Text("+\(people.count - maxShown)")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                    .frame(width: size, height: size)
                    .background(Circle().fill(Color(.tertiarySystemFill)))
            }
        }
    }
}

#Preview {
    let names = ["Ken", "Sam", "Alex", "Jordan", "Taylor", "Morgan", "Riley"]
    let everyone = names.map { Person(name: $0) }

    // Same color logic as the app: position in the list → palette color
    let color: (Person) -> Color = { person in
        let index = everyone.firstIndex { $0.id == person.id } ?? 0
        return AvatarView.color(for: index)
    }

    VStack(alignment: .leading, spacing: 20) {
        LabeledContent("1 person") {
            AvatarStack(people: Array(everyone.prefix(1)), color: color)
        }
        LabeledContent("3 people") {
            AvatarStack(people: Array(everyone.prefix(3)), color: color)
        }
        LabeledContent("4 people (the max shown)") {
            AvatarStack(people: Array(everyone.prefix(4)), color: color)
        }
        LabeledContent("7 people → +3") {
            AvatarStack(people: everyone, color: color)
        }
        LabeledContent("Larger size") {
            AvatarStack(people: everyone, color: color, size: 40)
        }
    }
    .padding()
    .background(Color(.systemGroupedBackground))
}
