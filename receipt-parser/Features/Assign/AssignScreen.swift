//
//  AssignScreen.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import SwiftUI
import SwiftData

struct AssignScreen: View {
    // MARK: Data coming in
    @Environment(SplitSession.self) private var session
    @Environment(\.modelContext) private var context

    // MARK: Data shared with me
    @Binding var path: [Route]

    // MARK: Data I Own
    @State private var editingItem: ReceiptItem?
    @State private var addItem = false
    @State private var itemToDelete: ReceiptItem?
    @State private var showReceipt = false
    @State private var bannerDismissed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {

                ReceiptHeader(
                    receipt: session.receipt,
                    grandTotal: session.grandTotal
                )

                HStack {
                    AvatarStack(
                        people: session.people,
                        color: session.color(for:)
                    )
                    Text(peopleLabel)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                if !bannerDismissed {
                    ParseStatusBanner(check: session.parseCheck) {
                        withAnimation { bannerDismissed = true }
                    }
                    .transition(.opacity)
                }

                LabelDivider(label: "Tap names to assign items")
                    .padding(.top, Spacing.xs)

                itemsList

                // Tax & Tip
                LabelDivider(label: "Tax & Tip")

                TaxTipSection()
            }
            .padding()
        }
        .screenBackground()
        .navigationTitle("Assign Items")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) { AssignFooter {
            session.record.isCompleted = true
            Friend.save(session.people, in: context)
            try? context.save()
            path.append(.summary)
            
        } }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Receipt", systemImage: "doc.text.image") {
                    showReceipt = true
                }
            }
        }
        .sheet(item: $editingItem) { item in
            ItemEditorSheet(item: item, onSave: session.updateItem)
        }
        .sheet(isPresented: $addItem) {
            ItemEditorSheet(item: nil, onSave: session.addItem)
        }
        .sheet(isPresented: $showReceipt){
            if let imageData = session.record.receiptImage {
                ReceiptImageSheet(imageData: imageData)
            }
        }
    }

    // MARK: Items

    private var itemsList: some View {
        LazyVStack {
            if session.receipt.items.isEmpty {
                emptyItems
            }

            ForEach(session.receipt.items) { item in
                ItemCard(
                    item: item,
                    people: session.people,
                    isAssigned: { session.isAssigned($0, on: item) },
                    color: { session.color(for: $0) },
                    onToggle: { session.toggleItem($0, on: item) },
                    onAssignAll: { session.assignAllOnItem(on: item) },
                    onDelete: { item in itemToDelete = item },
                    onEdit: { item in editingItem = item }
                )
                .confirmationDialog(
                    "Delete this item?",
                    isPresented: Binding(
                        get: { itemToDelete != nil },
                        set: { if !$0 { itemToDelete = nil } }
                    ),
                    titleVisibility: .visible,
                    presenting: itemToDelete
                ) { item in
                    Button("Delete \(item.name)", role: .destructive) {
                        session.receipt.items.removeAll {
                            $0.id == item.id
                        }
                    }
                }
            }
            AddItemButton { addItem = true }
        }
    }

    private var emptyItems: some View {
        VStack(spacing: Spacing.sm) {
            Image(systemName: "list.bullet.rectangle")
                .font(.title)
                .foregroundStyle(.secondary)
            Text("No items yet")
                .font(.headline)
            Text("Add the items from your receipt below.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.xl)
    }
    // HELPERS

    private var peopleLabel: String {
        let count = session.people.count
        return "\(count) \(count == 1 ? "person" : "people")"
    }

}

#if DEBUG

#Preview {
    @Previewable @State var path: [Route] = [.assign]

    NavigationStack(path: $path) {
        Text("Previous screen")
            .navigationTitle("People")
            .navigationDestination(for: Route.self) { _ in
                AssignScreen(path: $path)
            }
    }
    .environment(SplitSession.preview)
}

#endif
