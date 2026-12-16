//
//  SplitSession+Preview.swift
//  receipt-parser
//

#if DEBUG
import Foundation

extension SplitSession {
    /// A realistic session for previews: a receipt, 3 people, some items assigned
    static var preview: SplitSession {
        func usd(_ s: String) -> Decimal { Decimal(string: s)! }

        let burger = ReceiptItem(name: "Turkey Burger", price: usd("12.00"))
        let potPie = ReceiptItem(name: "Chicken Pot Pie", price: usd("11.50"))
        let chicken = ReceiptItem(name: "Roast Chicken", price: usd("13.50"))
        let sprouts = ReceiptItem(name: "Brussels Sprouts", price: usd("7.95"))
        let tea = ReceiptItem(name: "Iced Tea", quantity: 3, price: usd("6.00"))

        let receipt = Receipt(
            merchant: "Lazy Dog Restaurant & Bar",
            date: .now,
            items: [burger, potPie, chicken, sprouts, tea],
            subtotal: usd("50.95"),
            tax: usd("4.59"),
            total: usd("55.54")
        )

        let session = SplitSession(record: SplitRecord(scanned: receipt))

        let ken = Person(name: "Ken")
        let sam = Person(name: "Sam")
        let alex = Person(name: "Alex")
        session.people = [ken, sam, alex]

        session.assignments = [
            burger.id: [ken.id],
            potPie.id: [sam.id],
            tea.id: [ken.id, sam.id, alex.id],
            // chicken and sprouts left unassigned
        ]
        session.tip = usd("9.17")

        return session
    }

    /// A brand-new, empty session
    static var empty: SplitSession {
        SplitSession(record: SplitRecord(scanned: Receipt(items: [])))
    }
}

import SwiftData

@MainActor
let previewContainer: ModelContainer = {
    let container = try! ModelContainer(
        for: SplitRecord.self, Friend.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    for name in ["Sam", "Alex", "Jordan", "Taylor"] {
        container.mainContext.insert(Friend(name: name))
    }
    return container
}()


#endif
