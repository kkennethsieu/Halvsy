//
//  SplitRecordRow.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/3/26.
//

import SwiftUI
import SwiftData

struct SplitRecordRow: View {
    let record: SplitRecord

    var body: some View {
        let data = record.data

        HStack(alignment: .center, spacing: Spacing.md) {
            thumbnail

            VStack(alignment: .leading, spacing: Spacing.xs) {
                // Name + draft badge
                HStack(spacing: Spacing.xs) {
                    Text(data.receipt.merchant ?? "Receipt")
                        .font(.headline)
                        .lineLimit(1)
                    if !record.isCompleted {
                        draftBadge
                    }
                }

                // Date
                Text(data.receipt.date ?? record.createdAt, format: .dateTime.month().day().year())
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                // People
                if !data.people.isEmpty {
                    HStack(spacing: Spacing.xs) {
                        AvatarStack(people: data.people, color: { color(for: $0, in: data.people) }, size: 20)
                        Text(peopleLabel(data.people.count))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                // Total
                Text(record.grandTotal, format: .usd)
                    .font(.amount)
                    .padding(.top, Spacing.xxs)
            }

            Spacer(minLength: Spacing.sm)

            // Looks like a button; the whole card is what's tapped
            Text(record.isCompleted ? "View" : "Resume")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(record.isCompleted ? Color.accentColor : .white)
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.xs + 2)
                .background(
                    Capsule().fill(record.isCompleted ? Color.accentColor.opacity(0.12) : Color.accentColor)
                )
        }
        .cardStyle(padding: Spacing.md)
        .overlay(
            RoundedRectangle(cornerRadius: Radius.card)
                .strokeBorder(Color.subtleBorder, lineWidth: 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityHint(record.isCompleted ? "Opens this split" : "Resumes this split")
    }

    // MARK: - Pieces

    @ViewBuilder
    private var thumbnail: some View {
        Group {
            if let data = record.receiptImage, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Color.controlFill
                    Image(systemName: "receipt")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(width: 64, height: 84)
        .clipShape(RoundedRectangle(cornerRadius: Radius.small - 2, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.small - 2, style: .continuous)
                .strokeBorder(Color.subtleBorder, lineWidth: 0.5)
        )
        .accessibilityHidden(true)
    }

    private var draftBadge: some View {
        Text("Draft")
            .font(.caption2.bold())
            .foregroundStyle(Color.statusPending)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xxs)
            .background(Capsule().fill(Color.statusPending.opacity(0.15)))
    }

    // MARK: - Helpers

    private func peopleLabel(_ count: Int) -> String {
        "\(count) \(count == 1 ? "person" : "people")"
    }

    /// Same color as the person has inside the split
    private func color(for person: Person, in people: [Person]) -> Color {
        let index = people.firstIndex { $0.id == person.id } ?? 0
        return AvatarView.color(for: index)
    }
}

// MARK: - Preview

#if DEBUG
#Preview {
    let completed = SplitRecord(scanned: Receipt(
        merchant: "Lazy Dog Restaurant & Bar",
        date: .now,
        items: [ReceiptItem(name: "Burger", price: 46.05)],
        tax: 4.49
    ))
    completed.data.people = [Person(name: "Ken"), Person(name: "Sam"), Person(name: "Alex")]
    completed.isCompleted = true
    completed.receiptImage = UIImage(named: "SampleReceipt")?.jpegData(compressionQuality: 0.7)

    let draft = SplitRecord(scanned: Receipt(
        merchant: "Joe's Diner",
        date: .now.addingTimeInterval(-86_400 * 3),
        items: [ReceiptItem(name: "Pancakes", price: 12.50)]
    ))
    draft.data.people = [Person(name: "Ken"), Person(name: "Jordan")]

    let noName = SplitRecord(scanned: Receipt(items: [ReceiptItem(name: "Item", price: 8.00)]))

    return VStack(spacing: Spacing.md) {
        SplitRecordRow(record: completed)
        SplitRecordRow(record: draft)
        SplitRecordRow(record: noName)
    }
    .padding()
    .screenBackground()
    .modelContainer(previewContainer)
}

#endif
