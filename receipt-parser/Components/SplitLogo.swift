//
//  SplitLogo.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/10/26.
//


import SwiftUI

/// The two halves of the logo, together or split apart
struct SplitLogo: View { 
    let isSplit: Bool

    var body: some View {
        HStack(spacing: isSplit ? 26 : 16) {
            Image("SlipLeft")
                .offset(y: isSplit ? 8 : 4)
                .rotationEffect(.degrees(isSplit ? -4 : 0), anchor: .bottom)
            Image("SlipRight")
                .offset(y: isSplit ? -8 : -4)
                .rotationEffect(.degrees(isSplit ? 4 : 0), anchor: .bottom)
        }
    }
}

#Preview {
    HStack(spacing: 40) {
        SplitLogo(isSplit: false)
        SplitLogo(isSplit: true)
    }
}
