//
//  ProfileSheet.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/11/26.
//

import SwiftUI
import SwiftData

struct ProfileSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @AppStorage("myName") private var myName = ""
    @AppStorage("myPhone") private var myPhone = ""
    @AppStorage("myVenmo") private var myVenmo = ""

    @State private var name: String = ""
    @State private var phone: String = ""
    @State private var venmo: String = ""
    
    @Query(sort: \Friend.name, animation: .default) private var friends: [Friend]
    @State private var editingFriend: Friend?
    @State private var friendToDelete: Friend?
    
    var body: some View {
        NavigationStack{
            List {
                yourInfoSection
                contactsSection
            }
            
            .onAppear{
                name = myName
                phone = myPhone
                venmo = myVenmo
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar{
                ToolbarItem(placement:.cancellationAction){
                    Button("Cancel"){
                        dismiss()
                    }
                }
                ToolbarItem(placement:.confirmationAction){
                    Button("Save"){
                        save()
                    }
                }
            }
            .confirmationDialog(
                "Delete \(friendToDelete?.name ?? "contact")?",
                isPresented: Binding(
                    get: { friendToDelete != nil },
                    set: { if !$0 { friendToDelete = nil } }
                ),
                titleVisibility: .visible,
                presenting: friendToDelete
            ) { friend in
                Button("Delete", role: .destructive) {
                    Task {
                        try? await Task.sleep(for: .milliseconds(300))
                        withAnimation {
                            context.delete(friend)
                            try? context.save()
                        }
                    }
                }
            } message: { _ in
                Text("Their name, Venmo and phone number won't be suggested anymore. Past splits aren't affected.")
            }
            .sheet(item: $editingFriend) { friend in
                ContactSheet(person: Person(name: friend.name,
                                            venmoUsername: friend.venmoUsername,
                                            phoneNumber: friend.phoneNumber)) { updated in
                    friend.name = updated.name
                    friend.venmoUsername = updated.venmoUsername
                    friend.phoneNumber = updated.phoneNumber
                    try? context.save()
                }
            }
        }
    }
    
    // MARK: - Contacts

    private var contactsSection: some View {
        Section {
            if friends.isEmpty {
                Text("People you split with are saved here automatically.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(friends.enumerated()), id: \.element.id) { index, friend in
                    Button {
                        editingFriend = friend
                    } label: {
                        ContactRow(friend: friend, color: AvatarView.color(for: index), showsChevron: true)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing) {
                        Button("Delete", systemImage: "trash") {
                            friendToDelete = friend
                        }
                        .tint(.red)
                    }
                }
            }
        } header: {
            Text("Contacts")
        }
    }
    
    // MARK: - Your info

    private var yourInfoSection: some View {
        Section {
            HStack(spacing: Spacing.md) {
                AvatarView(name: name, color: .accentColor, size: 28)
                TextField("Your name", text: $name)
                    .textInputAutocapitalization(.words)
                    .textContentType(.name)
            }

            LabeledField(icon: "phone", placeholder: "Phone number", text: $phone)
                .keyboardType(.phonePad)
                .textContentType(.telephoneNumber)

            HStack(spacing: Spacing.sm) {
                Image(systemName: "at")
                    .foregroundStyle(.secondary)
                    .frame(width: 24)
                TextField("Venmo username", text: $venmo)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
        } header: {
            Text("Your Information")
        } footer: {
            Text("Your Venmo lets friends pay you from the split summary you send them.")
        }
    }
    
    // MARK: - Save

    private func save() {
        myName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        myPhone = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        myVenmo = venmo
        dismiss()
    }
}

/// An icon followed by a text field
private struct LabeledField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 24)
            TextField(placeholder, text: $text)
        }
    }
}
#if DEBUG
#Preview {
    NavigationStack {
        ProfileSheet()
            .environment(SplitSession.preview)
            .modelContainer(previewContainer)
    }
}
#endif
