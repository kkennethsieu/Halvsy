//
//  SplitCalculatorTests.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import Testing
@testable import receipt_parser
import Foundation

func d(_ s: String) -> Decimal {
    Decimal(string: s)!
}

struct SplitCalculatorTests {
    let a = Person(name: "A")
    let b = Person(name: "B")
    let c = Person(name: "C")

    @Test func separateItems() {
        let burger = ReceiptItem(name: "Burger", price: d("15.00"))
        let salad = ReceiptItem(name: "Salad", price: d("10.00"))
        let receipt = Receipt(items: [burger, salad])

        let shares = calculateShares(
            receipt: receipt,
            people: [a, b],
            assignments: [burger.id: [a.id], salad.id: [b.id]]
        )

        #expect(shares[a.id]?.total == d("15.00"))
        #expect(shares[b.id]?.total == d("10.00"))
    }

    @Test func sharedItem() {
        let pizza = ReceiptItem(name: "Pizza", price: d("12.00"))
        let receipt = Receipt(items: [pizza])

        let shares = calculateShares(
            receipt: receipt,
            people: [a, b, c],
            assignments: [pizza.id: [a.id, b.id, c.id]]
        )

        #expect(shares[a.id]?.total == d("4.00"))
        #expect(shares[b.id]?.total == d("4.00"))
        #expect(shares[c.id]?.total == d("4.00"))
    }

    @Test func taxIsProportionalWithoutTip() {
        // A has 75% of the food, so A pays 75% of the tax. No tip line.
        let steak = ReceiptItem(name: "Steak", price: d("30.00"))
        let soup = ReceiptItem(name: "Soup", price: d("10.00"))
        let receipt = Receipt(items: [steak, soup], tax: d("4.00"))

        let shares = calculateShares(
            receipt: receipt,
            people: [a, b],
            assignments: [steak.id: [a.id], soup.id: [b.id]]
        )

        #expect(shares[a.id]?.taxShare == d("3.00"))
        #expect(shares[b.id]?.taxShare == d("1.00"))
        #expect(shares[a.id]?.total == d("33.00"))
        #expect(shares[b.id]?.total == d("11.00"))
    }

    @Test func tipIsProportional() {
        let steak = ReceiptItem(name: "Steak", price: d("30.00"))
        let soup = ReceiptItem(name: "Soup", price: d("10.00"))
        let receipt = Receipt(items: [steak, soup], tax: d("4.00"), gratuity: d("8.00"))

        let shares = calculateShares(
            receipt: receipt,
            people: [a, b],
            assignments: [steak.id: [a.id], soup.id: [b.id]]
        )

        #expect(shares[a.id]?.tipShare == d("6.00"))
        #expect(shares[b.id]?.tipShare == d("2.00"))
    }

    @Test func pennyRounding() {
        let pizza = ReceiptItem(name: "Pizza", price: d("10.00"))
        let receipt = Receipt(items: [pizza])

        let shares = calculateShares(
            receipt: receipt,
            people: [a, b, c],
            assignments: [pizza.id: [a.id, b.id, c.id]]
        )

        // Every share is in whole cents, and together they add up exactly
        let sum = shares.values.map(\.total).reduce(0, +)
        #expect(sum == d("10.00"))
        #expect(shares.values.contains { $0.total == d("3.34") })
    }

    @Test func personWithNothingOwesZero() {
        let burger = ReceiptItem(name: "Burger", price: d("10.00"))
        let receipt = Receipt(items: [burger])

        let shares = calculateShares(
            receipt: receipt,
            people: [a, b],
            assignments: [burger.id: [a.id]]
        )

        #expect(shares[b.id]?.total == 0)     // B is in the result, at $0
    }

    @Test func nobodyAssignedChargesNothing() {
        let burger = ReceiptItem(name: "Burger", price: d("10.00"))
        let receipt = Receipt(items: [burger], tax: d("1.00"))

        let shares = calculateShares(
            receipt: receipt,
            people: [a, b],
            assignments: [:]
        )

        // No food assigned, so no one should get charged the tax either
        #expect(shares.values.allSatisfy { $0.total == 0 })
    }
}
