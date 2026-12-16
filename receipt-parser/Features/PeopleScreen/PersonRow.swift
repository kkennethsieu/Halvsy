//
//  PersonRow.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//


import SwiftUI

/// One editable person: avatar, name field, and a "You" badge or remove button
struct PersonRow: View {
    @Binding var person: Person
    let color: Color
    let isYou: Bool
    var focused: FocusState<Person.ID?>.Binding
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: Spacing.md) {
            AvatarView(name: person.name, color: color)

            TextField(isYou ? "Your name" : "Name", text: $person.name)
                .textInputAutocapitalization(.words)
                .submitLabel(.next)
                .focused(focused, equals: person.id)

            if isYou {
                Text("You")
                    .font(.label)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xs)
                    .background(Capsule().fill(Color.controlFill))
            } else {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove \(person.name)")
            }
        }
        .cardStyle(padding: Spacing.md)
    }
}
