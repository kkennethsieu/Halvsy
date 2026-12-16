//
//  PeopleScreen.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import SwiftData
import SwiftUI

struct PeopleScreen: View {
    // MARK: - Data In
    @Environment(SplitSession.self) private var session
    @AppStorage("myName") private var myName = ""
    @Query(sort: \Friend.lastUsed, order: .reverse) private var friends: [Friend]
    @FocusState private var focusedID: Person.ID?

    // MARK: - Data shared with me
    @Binding var path: [Route]
    
    var body: some View {
        @Bindable var session = session

        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Add names and split the bill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, Spacing.xs)
                
                ForEach($session.people) { $person in
                    PersonRow(
                        person: $person,
                        color: session.color(for: person),
                        isYou: person.id == session.people.first?.id,
                        focused: $focusedID,
                        onRemove: { session.removePerson(person) }
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                
                FriendSuggestions(suggestions: suggestions){friend in
                    add(friend)
                }
            }
            .padding()
            .animation(.easeInOut(duration: 0.25), value: session.people.map(\.id))
        }
        
        .screenBackground()
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Who's Splitting")
        .safeAreaInset(edge: .bottom) {
            PeopleFooter(
                count: session.people.count,
                canContinue: canContinue,
                onAdd: addPerson,
                onRemoveLast: removeLast,
                onContinue: continueToAssign
            )
        }
        .onAppear {
            if session.people.isEmpty {
                session.people.append(Person(name: myName))
            }
        }
    }
    
    // MARK: - Derived data

    /// Recent friends not already in this split
    private var suggestions: [Friend] {
        let added = Set(session.people.map { $0.name.lowercased() })
        return friends.filter { !added.contains($0.name.lowercased()) }
    }

    /// Everyone has a name (not just spaces)
    private var canContinue: Bool {
        !session.people.isEmpty &&
        session.people.allSatisfy { !$0.name.trimmingCharacters(in: .whitespaces).isEmpty }
    }
    
    
    // MARK: - Actions

    private func addPerson() {
        let person = Person(name: "")
        session.people.append(person)
        focusedID = person.id
    }

    private func removeLast() {
        if let last = session.people.last { session.removePerson(last) }
    }
    
    // Fill an empty row (other than yours) if there is one, otherwise add a row
    private func add(_ friend: Friend) {
        let person = Person(name: friend.name, venmoUsername: friend.venmoUsername, phoneNumber: friend.phoneNumber)

        if let index = session.people.indices.dropFirst().first(where: {
            session.people[$0].name.trimmingCharacters(in: .whitespaces).isEmpty
        }) {
            session.people[index] = person
        } else {
            session.people.append(person)
        }
    }
    

    private func continueToAssign() {
        if let me = session.people.first?.name.trimmingCharacters(in: .whitespaces), !me.isEmpty {
            myName = me
        }
        focusedID = nil
        path.append(.assign)
    }
}

#if DEBUG
#Preview("With people") {
    @Previewable @State var path: [Route] = []

    NavigationStack(path: $path) {
        PeopleScreen(path: $path)
    }
    .environment(SplitSession.preview)
    .modelContainer(for: SplitRecord.self, inMemory: true)
}

#Preview("Empty") {
    @Previewable @State var path: [Route] = []

    NavigationStack(path: $path) {
        PeopleScreen(path: $path)
    }
    .environment(SplitSession(record: SplitRecord(scanned: Receipt(items: []))))
    .modelContainer(previewContainer)
}

#endif
