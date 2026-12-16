//
//  CountStepper.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//


import SwiftUI

/// A compact "−  3  +" capsule
struct CountStepper: View {
    let count: Int
    var minimum = 1
    let onDecrement: () -> Void
    let onIncrement: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: onDecrement) {
                Image(systemName: "minus").frame(width: 44, height: 44)
            }
            .disabled(count <= minimum)

            Text("\(count)")
                .font(.amount)
                .frame(minWidth: 24)
                .contentTransition(.numericText(value: Double(count)))
                .animation(.snappy, value: count)

            Button(action: onIncrement) {
                Image(systemName: "plus").frame(width: 44, height: 44)
            }
        }
        .background(Capsule().fill(Color.controlFill))
    }
}

#Preview {
    @Previewable @State var count = 3
    CountStepper(count: count, onDecrement: { count -= 1 }, onIncrement: { count += 1 })
}
