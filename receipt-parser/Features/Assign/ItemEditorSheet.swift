//
//  ItemEditorSheet.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//

import SwiftUI

struct ItemEditorSheet: View {
    // MARK: Data coming in
    @Environment(\.dismiss) var dismiss

    let item: ReceiptItem?
    let onSave: (ReceiptItem) -> Void

    // MARK: - Data I Own
    @State private var name: String
    @State private var priceText: String
    @State private var quantity: Int
    @FocusState private var focusedField: Field?
    private enum Field { case name, price }

    init(item: ReceiptItem?, onSave: @escaping (ReceiptItem) -> Void) {
        self.item = item
        self.onSave = onSave

        _name = State(initialValue: item?.name ?? "")
        _priceText = State(
            initialValue: item.map { Self.text(for: $0.price) } ?? ""
        )
        _quantity = State(initialValue: item?.quantity ?? 1)

    }

    private var isAdding: Bool { item == nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Name", text: $name)
                        .textInputAutocapitalization(.words)
                        .focused($focusedField, equals: .name)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .price }

                }
                Section("Total Price") {
                    HStack {
                        Text("$")
                            .foregroundStyle(.secondary)
                        TextField("0.00", text: $priceText)
                            .keyboardType(.numbersAndPunctuation)
                            .focused($focusedField, equals: .price)
                    }
                }

                Section {
                    Stepper(
                        "Quantity: \(quantity)",
                        value: $quantity,
                        in: 1...99
                    )
                } footer: {
                    if quantity > 1, let price {
                        Text(
                            "\((price / Decimal(quantity)).roundedToCents().usd) each. The price is the total for all \(quantity)."
                        )
                    } else {
                        Text("Use a negative price for discounts or coupons.")
                    }
                }

            }
            .navigationTitle(isAdding ? "Add Item" : "Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(!canSave)
                }
            }
            .onAppear {
                if isAdding { focusedField = .name }
            }

        }
        .presentationDetents([.medium, .large])
    }
    // MARK: - Validation

    /// The typed price as a Decimal, or nil if it isn't a valid amount
    private var price: Decimal? {
        guard let value = Decimal(userInput: priceText), value != 0 else { return nil }
        return value
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespaces)
    }

    private var canSave: Bool {
        !trimmedName.isEmpty && price != nil
    }

    // MARK: - Save

    private func save() {
        guard let price else { return }

        var result = item ?? ReceiptItem(name: "", price: 0)
        result.name = trimmedName
        result.price = price
        result.quantity = quantity

        onSave(result)
        dismiss()
    }

    /// 12.5 → "12.50", for pre-filling the price field
    private static func text(for price: Decimal) -> String {
        price.formatted(
            .number.precision(.fractionLength(2)).grouping(.never)
                .locale(Locale(identifier: "en_US_POSIX"))
        )
    }

}

#Preview("Edit") {
    ItemEditorSheet(
        item: ReceiptItem(name: "Iced Tea", quantity: 2, price: 6.00)
    ) { print($0) }
}

#Preview("Add") {
    ItemEditorSheet(item: nil) { print($0) }
}
