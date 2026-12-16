//
//  PrimaryButtonStyle.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//


import SwiftUI

/// Filled capsule: the main action on a screen
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PrimaryButton(configuration: configuration)
    }

    private struct PrimaryButton: View {
        let configuration: Configuration
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundStyle(.white)
                .background(Capsule().fill(isEnabled ? Color.accentColor : Color.gray.opacity(0.4)))
                .opacity(configuration.isPressed ? 0.8 : 1)
        }
    }
}

/// Outlined capsule: secondary actions like "Done"
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundStyle(Color.accentColor)
            .background(Capsule().fill(Color.accentColor.opacity(0.12)))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

// So you can write .buttonStyle(.primary) like the built-in styles
extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: Self { .init() }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondary: Self { .init() }
}
