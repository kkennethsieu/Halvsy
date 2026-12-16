//
//  TipPicker.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/2/26.
//

import SwiftUI

/// Tip percentage chips: None, 15%, 18%, 20%, 25%, Custom

struct TipPicker: View {
    let selected: Int?
    let base: Decimal
    var customAmount: Decimal? = nil
    let onSelect: (Int) -> Void
    let onCustom: (Decimal) -> Void
    
    private let options = [0, 15, 18, 20]
    
    @State private var isEditingCustom = false
    @State private var customTip: Decimal?
    @FocusState private var customFocused: Bool

    /// Custom is "on" while typing, or when the current tip isn't one of the presets
    private var isCustomSelected: Bool {
        isEditingCustom || customAmount != nil
    }
    
    var body: some View {
        HStack{
            ForEach(options, id: \.self){percent in
                let isSelected = selected == percent && !isCustomSelected
                VStack{
                    chip(isSelected: isSelected) {
                        Text(percent == 0 ? "None" : "\(percent)%")
                    }
                    
                }
                    .onTapGesture {
                        isEditingCustom = false
                        customFocused = false
                        onSelect(percent)
                    }
            }
            customChip
        }
        .animation(.easeInOut(duration: 0.15), value: selected)
        .animation(.easeInOut(duration: 0.15), value: isEditingCustom)
    }
    
    private func amount(for percent: Int) -> Decimal {
        (base * Decimal(percent) / 100).roundedToCents()
    }
    
    @ViewBuilder
        private var customChip: some View {
            if isEditingCustom {
                // Editing: a text field inside a selected-looking chip
                chip(isSelected: true) {
                    HStack(spacing: 1) {
                        TextField("$0.00", value: $customTip, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.center)
                            .focused($customFocused)
                            .fixedSize()
                            .onAppear { customFocused = true }
                    }
                }
                .onChange(of: customFocused) { _, focused in
                    // Left the field empty → go back to the "Custom" label
                    guard !focused else { return}
                    if let tip = customTip, tip > 0 {
                        onCustom(tip.roundedToCents())
                    }
                    isEditingCustom = false
                }
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Done") { customFocused = false }
                    }
                }
            } else {
                // Not editing: shows "Custom", or the custom value once set
                chip(isSelected: isCustomSelected) {
                    Text(customAmount.map { $0.formatted(.currency(code: "USD")) } ?? "Custom")
                }
                .onTapGesture {
                    customTip = customAmount
                    isEditingCustom = true
                }
            }
        }
    
    // MARK: - Shared chip style

    private func chip<Content: View>(isSelected: Bool, @ViewBuilder content: () -> Content) -> some View {
        content()
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .foregroundStyle(isSelected ? .white : .primary)
            .tint(.white)                                   // white text cursor on blue
            .background(Capsule().fill(isSelected ? Color.accentColor : .clear))
            .overlay(Capsule().strokeBorder(isSelected ? .clear : .gray.opacity(0.3), lineWidth: 1))
            .contentShape(Capsule())
    }
    
}

#Preview {
    @Previewable @State var selected: Int? = 20

    VStack(spacing: 20) {
        TipPicker(selected: selected, base: 50.95) { selected = $0 } onCustom: {tip in print(tip)}
        Text("Selected: \(selected.map { "\($0)%" } ?? "none")")
    }
    .padding()
}
