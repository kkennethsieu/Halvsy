//
//  ContactSheet.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/10/26.
//

import SwiftUI

/// Edit a person's name, phone number, and Venmo username
struct ContactSheet: View {
    let person: Person
    let onSave: (Person) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var phone: String
    @State private var venmo: String

    init(person: Person, onSave: @escaping (Person) -> Void) {
        self.person = person
        self.onSave = onSave
        _name = State(initialValue: person.name)
        _phone = State(initialValue: person.phoneNumber ?? "")
        _venmo = State(initialValue: person.venmoUsername ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        AvatarView(name: name, color: .accentColor, size: 72)
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }

                Section("Name") {
                    TextField("Name", text: $name)
                        .textInputAutocapitalization(.words)
                        .textContentType(.name)
                }

                Section {
                    TextField("Phone number", text: $phone)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                } header: {
                    Text("Phone")
                } footer: {
                    Text("Used to text them their share.")
                }

                Section {
                    HStack(spacing: 2) {
                        Text("@")
                            .foregroundStyle(.secondary)
                        TextField("username", text: $venmo)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                } header: {
                    Text("Venmo")
                } footer: {
                    Text("Used to request their share on Venmo.")
                }
            }
            .navigationTitle("Contact")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(trimmed(name).isEmpty)
                }
            }
        }
        .presentationDetents([.large])
    }

    private func save() {
        var updated = person
        updated.name = trimmed(name)
        updated.phoneNumber = trimmed(phone).isEmpty ? nil : trimmed(phone)
        updated.venmoUsername = trimmed(venmo).isEmpty ? nil : trimmed(venmo)
        onSave(updated)
        dismiss()
    }

    private func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

#Preview {
    ContactSheet(person: Person(name: "Sam", venmoUsername: "sam-lee", phoneNumber: "555-123-4567")) {
        print($0)
    }
}
