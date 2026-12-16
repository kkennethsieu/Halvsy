//
//  SummaryScreen.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/3/26.
//

import SwiftData
import SwiftUI

struct SummaryScreen: View {
    // MARK: Data coming in
    @Environment(SplitSession.self) private var session
    @Environment(\.modelContext) private var context

    // MARK: Data shared with me
    @Binding var path: [Route]

    // MARK: Data I Own
    @State private var expandedPersonID: Person.ID?
    @State private var requestProblem: RequestProblem?
    @State private var confirmEdit = false
    @State private var editContactPerson: Person?
    @State private var textDraft: TextDraft?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                SuccessCard(
                    merchant: session.receipt.merchant,
                    grandTotal: session.grandTotal
                )

                LabelDivider(label: "Check Summary")
                    .padding(.top, 4)

                CheckSummaryCard(
                    merchant: session.receipt.merchant,
                    date: session.receipt.date,
                    subtotal: session.receipt.itemsSum,
                    tax: session.tax,
                    tip: session.tipAmount,
                    total: session.grandTotal,
                    people: session.people,
                    color: session.color(for:),
                    amount: { session.shares[$0.id]?.total ?? 0 }
                )

                LabelDivider(label: "Who Owes What")
                    .padding(.top, 4)

                peopleList
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle("Split Complete")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") {
                    finish()
                }
            }
            ToolbarItem(placement: .topBarLeading) {
                Button("Edit", systemImage: "chevron.left") {
                    confirmEdit = true
                }
                .labelStyle(.titleAndIcon)

            }
        }
        .confirmationDialog(
            "Edit this split?",
            isPresented: $confirmEdit,
            titleVisibility: .visible
        ) {
            Button("Edit Split") {
                session.record.isCompleted = false
                try? context.save()
                path.removeLast()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(
                "You can change items, people, or the tip. It'll be marked as a draft until you finish again."
            )
        }
        .sheet(item: $editContactPerson) { person in
            ContactSheet(person: person) {
                saveContact($0)
            }
        }
        .sheet(item: $textDraft) { draft in
            MessageComposer(recipients: [draft.phone], body: draft.body) {
                textDraft = nil
            }
            .ignoresSafeArea()
        }
        .requestProblemAlert($requestProblem) { editContactPerson = $0 }
    }

    // MARK: - People List
    private var peopleList: some View {
        let shares = session.shares

        return VStack(spacing: 12) {
            ForEach(session.people) { person in
                let total = shares[person.id]?.total ?? 0

                PersonShareCard(
                    person: person,
                    color: session.color(for: person),
                    share: shares[person.id],
                    portions: session.items(for: person),
                    isExpanded: expandedPersonID == person.id,
                    onToggle: { toggle(person) },
                    isYou: person.id == session.people.first?.id,
                    venmoUsername: person.venmoUsername,
                    onEditVenmo: { editContactPerson = person },
                    onRequest: {
                        sendRequest(
                            for: person,
                            amount: total
                        )
                    },
                    onShowContact: { editContactPerson = person },
                    onText: { sendText(to: person, amount: total) }
                )
            }
        }
    }

    private func finish() {
        Friend.save(session.people, in: context)
        try? context.save()
        path.removeAll()
    }

    private func sendText(to person: Person, amount: Decimal) {
        guard let phone = person.phoneNumber, !phone.isEmpty else {
            editContactPerson = person
            return
        }

        guard MessageComposer.canSendText else {
            return
        }

        textDraft = TextDraft(
            phone: phone,
            body: session.textMessage(for: person, amount: amount)
        )

    }

    private func toggle(_ person: Person) {
        withAnimation(.easeInOut(duration: 0.25)) {
            expandedPersonID = (expandedPersonID == person.id) ? nil : person.id
        }
    }

    private func saveContact(_ person: Person) {
        session.updatePerson(person)
        Friend.save(session.people, in: context)
        try? context.save()
    }

    private func sendRequest(for person: Person, amount: Decimal) {
        let note = "\(session.receipt.merchant ?? "Dinner") Split"
        guard let username = person.venmoUsername,
              let appLink = venmoAppURL(from: username, amount: amount, note: note),
              let webLink = venmoRequestURL(from: username, amount: amount, note: note)
        else {
            requestProblem = .cantBuildLink(person)
            return
        }

        Task {
            // 1. Venmo app, directly
            if await UIApplication.shared.open(appLink) { return }
            
            // 2. Universal link (opens the app if Venmo claims this path)
            if await UIApplication.shared.open(webLink, options: [.universalLinksOnly: true]) { return }
            requestProblem = .venmoNotInstalled(person, amount)

        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var path: [Route] = [.summary]

    NavigationStack {
        SummaryScreen(path: $path)
            .environment(SplitSession.preview)
    }
}
#endif
