//
//  ScanningReceiptView.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/10/26.
//

import SwiftUI

struct ScanningReceiptView: View {
    let image: UIImage
    var messages: [String] = ["Reading receipt…", "Finding items…", "Splitting tax & tip…"]

    @State private var scanProgress: CGFloat = 0
    @State private var messageIndex = 0

    var body: some View {
        VStack(spacing: 24) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 420)
                .overlay(Color.black.opacity(0.25))
                .overlay(alignment: .top) {
                    GeometryReader { geo in
                        scanLine
                            .frame(height: 90)
                            .offset(y: scanProgress * geo.size.height - 87)
                    }
                    .clipped()
                }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: .black.opacity(0.15), radius: 12, y: 6)
                .padding(.horizontal, 32)

            Text(messages[messageIndex])
                .font(.headline)
                .foregroundStyle(.secondary)
                .contentTransition(.opacity)
                .id(messageIndex)
                .transition(.opacity)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                scanProgress = 1
            }
        }
        .task {
            // Advance the message every 1.4 seconds, stopping at the last one
            while messageIndex < messages.count - 1 {
                try? await Task.sleep(for: .seconds(1.4))
                withAnimation(.easeInOut(duration: 0.3)) {
                    messageIndex += 1
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(messages[messageIndex])
    }

    // A soft mint glow with a crisp line at the bottom edge.
    private var scanLine: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [.halvsyMint.opacity(0), .halvsyMint.opacity(0.35)],
                           startPoint: .top, endPoint: .bottom)
            Rectangle()
                .fill(Color.halvsyMint)
                .frame(height: 3)
                .shadow(color: .halvsyMint, radius: 6)
        }
    }
}

// MARK: - Previews

#Preview("Parsing") {
    ScanningReceiptView(image: UIImage(named: "SampleReceipt")!)
        .padding()
        .screenBackground()
}
