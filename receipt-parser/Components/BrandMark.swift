//
//  BrandMark.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/11/26.
//


import SwiftUI

// The app's logo and name, for toolbars and headers
struct BrandMark: View {
    // Grows and shrinks with the user's text size setting
    @ScaledMetric(relativeTo: .headline) private var logoSize: CGFloat = 26

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image("LaunchLogo")
                .resizable()
                .scaledToFit()
                .frame(height: logoSize)
                .accessibilityHidden(true)

            Text("Halvsy")
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundStyle(.primary)
        }
        .fixedSize()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Halvsy")
        .accessibilityAddTraits(.isHeader)
    }
}

#Preview {
    BrandMark()
        .padding()
}
