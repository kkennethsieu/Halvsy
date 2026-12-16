//
//  ItemCard.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/2/26.
//

import SwiftUI

struct ItemCard: View {
    let item: ReceiptItem
    let people: [Person]
    let isAssigned: (Person) -> Bool
    let color: (Person) -> Color
    let onToggle: (Person) -> Void
    let onAssignAll: () -> Void
    let onDelete: (ReceiptItem) -> Void
    let onEdit: (ReceiptItem) -> Void

    private var sharerCount: Int {
        people.filter(isAssigned).count
    }

    private var isUnassigned: Bool { sharerCount == 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {

            // MARK: Header: name, price, menu
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(item.name)
                        .font(.headline)
                    if item.quantity > 1 {
                        Text("Qty: \(item.quantity)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Text(item.price, format: .usd)
                    .font(.amount)

                Menu {
                    actions
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundStyle(.secondary)
                        .frame(width: 28, height: 28)
                        .contentShape(Rectangle())
                }
            }

            Divider()

            // MARK: Bottom Section: Who's Sharing list

            FlowLayout(spacing: 8) {
                ForEach(people) { person in
                    PersonChip(
                        name: person.name,
                        color: color(person),
                        isSelected: isAssigned(person)
                    )
                    .onTapGesture {
                        onToggle(person)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // Split status
            Label(
                statusText,
                systemImage: isUnassigned
                    ? "circle.dashed" : "checkmark.circle.fill"
            )
            .font(.caption)
            .foregroundStyle(
                isUnassigned ? Color.statusPending : Color.statusDone
            )
            .contentTransition(.numericText())

        }
        .cardStyle()
        .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: Radius.card))
        .contextMenu {actions}
    }

    // Actions for menu and long press
    @ViewBuilder
    private var actions: some View {
        Button("Edit", systemImage: "pencil") { onEdit(item) }
        Button("Everyone shares", systemImage: "person.3", action: onAssignAll)
        Divider()
        Button("Delete", systemImage: "trash", role: .destructive) {
            onDelete(item)
        }
    }

    private var statusText: String {
        switch sharerCount {
        case 0:
            return "Not assigned yet"
        case 1:
            return "1 person"
        default:
            let each = item.price / Decimal(sharerCount)
            return
                "Split \(sharerCount) ways · \(each.formatted(.currency(code: "USD"))) each"
        }
    }

}

#Preview {
    @Previewable @State var people: [Person] = [
        Person(name: "Ken"),
        Person(name: "Sam"),
        Person(name: "Alex"),
        Person(name: "Jordan"),
        Person(name: "Taylor"),
    ]

    @Previewable @State var item = ReceiptItem(
        name: "Huckleberry Haze IPA",
        quantity: 3,
        price: 10.95
    )

    @Previewable @State var sharers: Set<Person.ID> = []

    ItemCard(
        item: item,
        people: people,
        isAssigned: { sharers.contains($0.id) },
        color: { person in
            let index = people.firstIndex { $0.id == person.id } ?? 0
            return AvatarView.color(for: index)
        },
        onToggle: { person in
            if sharers.contains(person.id) {
                sharers.remove(person.id)
            } else {
                sharers.insert(person.id)
            }
        },
        onAssignAll: { sharers = Set(people.map(\.id)) },
        onDelete: { item in print("delete") },
        onEdit: { item in print("edit") }
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}
