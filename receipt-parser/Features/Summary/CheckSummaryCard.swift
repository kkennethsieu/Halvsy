//
//  CheckSummaryCard.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/9/26.
//

import SwiftUI

struct CheckSummaryCard: View {
    let merchant: String?
    let date: Date?
    let subtotal: Decimal
    let tax: Decimal
    let tip: Decimal
    let total: Decimal
    let people: [Person]
    let color: (Person) -> Color
    let amount: (Person) -> Decimal
    
    var body: some View {
        VStack(spacing: Spacing.md) {
            HStack {
                Text(merchant ?? "Restaurant")
                    .font(.headline)
                Spacer()
                Text(
                    date ?? .now,
                    format: .dateTime.month().day().year()
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            Divider()

            AmountRow(label: "Subtotal", amount: subtotal)
            AmountRow(label: "Tax", amount: tax)
            AmountRow(label: "Tip", amount: tip)

            Divider()

            AmountRow(label: "Total", amount: total, style: .bold)

            HStack {
                Text("Split between")
                Spacer()
                AvatarStack(
                    people: people,
                    color: color,
                    size: 24
                )
                Text("\(people.count) \(people.count == 1 ? "person" : "people")")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            
            Divider()

            ForEach(people) { person in
                HStack(spacing: Spacing.sm) {
                    AvatarView(name: person.name, color: color(person), size: 24)
                    Text(person.name)
                    Spacer()
                    Text(amount(person).usd)
                        .monospacedDigit()
                }
                .font(.subheadline)
            }
        }
        .cardStyle()
    }
}

//#Preview {
//    CheckSummaryCard()
//}
