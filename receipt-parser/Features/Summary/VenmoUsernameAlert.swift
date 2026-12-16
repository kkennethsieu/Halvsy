//
//  VenmoUsernameAlert.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/9/26.
//

import SwiftUI

extension View {
    func venmoUsernameAlert(
        for person: Binding<Person?>,
        text: Binding<String>,
        onSave: @escaping (String, Person) -> Void
    ) -> some View {
        modifier(VenmoUsernameAlert(person: person, text: text, onSave: onSave))
    }
}

private struct VenmoUsernameAlert: ViewModifier {
    @Binding var person: Person?
    @Binding var text: String
    let onSave: (String, Person) -> Void
    
    func body(content: Content) -> some View {
        content.alert(
            "Venmo username",
            isPresented: Binding(
                get: { person != nil },
                set: { if !$0 { person = nil } }
            ),
            presenting: person
        ) { person in
            TextField("username", text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            Button("Save") {
                onSave(text, person)
            }
            Button("Cancel", role: .cancel) {}
        } message: { person in
            Text("Enter \(person.name)'s Venmo username, without the @.")
        }
    }
}
