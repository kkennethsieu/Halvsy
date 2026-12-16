//
//  SplashView.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/10/26.
//


import SwiftUI

/// Matches the launch screen, splits the logo once, then fades into the app
struct SplashView: View {
    let onFinished: () -> Void

    @State private var isSplit = false
    @State private var isFading = false

    var body: some View {
        ZStack {
            Color("LaunchBackground")
                .ignoresSafeArea()
 
            SplitLogo(isSplit: isSplit)
                .scaleEffect(isFading ? 1.1 : 1)
                .opacity(isFading ? 0 : 1)
        }
        .task {
            // 1. Hold the launch screen look for a moment
            try? await Task.sleep(for: .seconds(0.15))

            // 2. Split the halves apart
            withAnimation(.spring(duration: 0.45, bounce: 0.3)) {
                isSplit = true
            }
            try? await Task.sleep(for: .seconds(0.45))

            // 3. Grow slightly and fade out
            withAnimation(.easeIn(duration: 0.25)) {
                isFading = true
            }
            try? await Task.sleep(for: .seconds(0.25))

            // 4. Tell the app it's done
            onFinished()
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    SplashView { print("finished") }
}
