//
//  ReceiptParserTests.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import Testing
import Foundation
@testable import receipt_parser
// MARK: - Helpers

@Suite("prices(in:)")
struct PriceTests {
    @Test(arguments: [
        ("5, 49N",                ["5.49"]),          // OCR split the decimal
        ("5. 49N",                ["5.49"]),
        ("14.791",                ["14.79"]),         // T read as 1
        ("4.99T",                 ["4.99"]),          // tax flag
        ("$12.50",                ["12.50"]),
        ("1,299.00",              ["1299.00"]),
        ("ITEM -5.00",            ["-5.00"]),
        ("2 @ 1.99 3.98",         ["1.99", "3.98"]),
        ("CA TAX 10.2500% 1.52",  ["1.52"]),          // tax rate isn't a price
        ("12.5",                  []),
        ("1975 3773 6497 689 78", []),                // survey ID
    ])
    func extracts(_ c: (line: String, expected: [String])) {
        #expect(prices(in: c.line) == c.expected.map(d))
    }
}

@Suite("splitLine")
struct SplitLineTests {
    @Test(arguments: [
        ("BANANAS 5, 49N",   "BANANAS",   "5.49"),
        ("COKE S 2.50",      "COKE",      "2.50"),   // $ read as S
        ("Sub Total $12.35", "Sub Total", "12.35"),
        ("4.99",             "",          "4.99"),   // price-only row
    ])
    func splits(_ c: (line: String, name: String, price: String)) throws {
        let result = try #require(splitLine(c.line))
        #expect(result.name == c.name)
        #expect(result.price == d(c.price))
    }

    @Test func noPriceReturnsNil() {
        #expect(splitLine("Survey ID :") == nil)
    }
}

@Suite("Name cleanup")
struct NameTests {
    @Test func stripsSKUAndSymbols() {
        #expect(cleanName("$ 170112 METHOD SEA SURF B 28") == "METHOD SEA SURF B 28")
    }

    @Test(arguments: [
        ("2 x COKE",                      2, "COKE"),
        ("3X LATTE",                      3, "LATTE"),
        ("1 369240 EXTRA PPMNT 35P 35CT", 1, "369240 EXTRA PPMNT 35P 35CT"),
        ("110112 METHOD",                 1, "110112 METHOD"),   // SKU isn't a quantity
    ])
    func quantity(_ c: (raw: String, qty: Int, rest: String)) {
        let result = splitQuantity(c.raw)
        #expect(result.quantity == c.qty)
        #expect(result.name == c.rest)
    }

    @Test func fixesCyrillicLookalikes() {
        #expect(normalizeOCR("СА ТАХ") == "CA TAX")
        #expect(normalizeOCR("ЗБСТ") == "35CT")
    }
}

@Suite("Classifying rows")
struct KindTests {
    @Test(arguments: [
        ("Sub Total",       RowKind.subtotal),
        ("SUBTOTAL",        .subtotal),
        ("Order Total",     .total),
        ("CA TAX 10.2500%", .tax),
        ("Gratuity 18%",    .tip),
        ("SERVICE CHARGE",  .item),
        ("Visa",            .ignore),
        ("METHOD SEA SURF", .item),
    ])
    func classifies(_ c: (name: String, kind: RowKind)) {
        #expect(kind(of: c.name) == c.kind)
    }

    @Test func dateRows() {
        #expect(isDate("December 14, 20"))
        #expect(!isDate("MARGARINE 3.99"))
    }
}

// MARK: - Full receipts

@Suite("Full receipts")
struct ReceiptTests {
    let parser = RuleReceiptParser()

    static let cvs = [
        "•CVS pharmacy®",
        "3458 S SEPULVEDA BLVD",
        "LOS ANGELES,",
        "310-839-9055 CSHR#2946404 STR#09563",
        "REG#01 TRN#5657 06:44 PM",
        "December 14, 2026",
        "$ 170112 METHOD SEA SURF B 28 14.79T",
        "369240 EXTRA PPMNT 35P 35CT 5.49N",
        "1 369240 EXTRA PPMNT 35P 35CT 5. 49N",
        "Survey ID :",
        "1975 3773 6497 689 78",
        "SUBTOTAL 25.77",
        "СА ТАХ 10.2500% 1.52",               // Cyrillic, as OCR returned it
        "TOTAL 27.29",
        "CHARGE ************2734 27.29 RF",
        "CHANGE 0.00",
    ]

    @Test func cvs() async {
        let r = await parser.parse(lines: Self.cvs)

        #expect(r.merchant == "CVS pharmacy")
        #expect(r.items.map(\.price) == [d("14.79"), d("5.49"), d("5.49")])
        await #expect(r.items.first?.name == "METHOD SEA SURF B 28")
        #expect(r.subtotal == d("25.77"))
        #expect(r.tax == d("1.52"))
        #expect(r.total == d("27.29"))
        expectDate(r.date, 2026, 12, 14)
    }

    @Test func cvsMisreadSubtotalIsRepaired() async {
        let rows = Self.cvs.map { $0 == "SUBTOTAL 25.77" ? "SUBTOTAL 25.17" : $0 }
        let r = await parser.parse(lines: rows)
        #expect(r.subtotal == d("25.77"))
    }

    @Test func cava() async {
        let rows = [
            "CAVA Century City Mall 2.0",
            "10250 Santa Monica Blvd",
            "Suite 2120",
            "Los Angeles, CA 90067",
            "Phone 213-694-6153",
            "12/14/2026 3:37:34 PM",
            "Order Id: AC2TDN32ACKY",
            "#10 - For Here",
            "1 Greens and Grains Bowl $12.35",
            "Chicken $0.00",                    // modifier
            "Sub Total $12.35",
            "Sales Tax $1.27",
            "Order Total $13.62",
            "Visa $13.62",
            "AUTHORIZED AMOUNT $13.62",
            "Card#: ************2734",
        ]
        let r = await parser.parse(lines: rows)

        #expect(r.merchant == "CAVA Century City Mall 2.0")
        #expect(r.items.count == 1)
        #expect(r.items.first?.price == d("12.35"))
        #expect(r.items.first?.name.contains("Greens and Grains Bowl") == true)
        #expect(r.subtotal == d("12.35"))
        #expect(r.tax == d("1.27"))
        #expect(r.total == d("13.62"))
        expectDate(r.date, 2026, 12, 14)
    }

    // ⚠️ Labels are placeholders: replace with the real rows from that receipt
    @Test func tipSuggestionsAreIgnored() async {
        let rows = [
            "Subtotal $163.98",
            "Tax $16.82",
            "Tip $28.38",
            "Total $209.18",
            "+ 2%: (Tip $3.15 Total $183.95)",
            "+ 3%: (Tip $4.73 Total $185.53)",
            "+ 5%: (Tip $7.88 Total $188.68)",
            "+ 7%: (Tip $11.04 Total $191.84)",
        ]
        let r = await parser.parse(lines: rows)

        #expect(r.subtotal == d("163.98"))
        #expect(r.tax == d("16.82"))
        #expect(r.gratuity == d("28.38"))
        #expect(r.total == d("209.18"))
    }

    private func expectDate(_ date: Date?, _ y: Int, _ m: Int, _ day: Int,
                            sourceLocation: SourceLocation = #_sourceLocation) {
        guard let date else {
            Issue.record("No date parsed", sourceLocation: sourceLocation)
            return
        }
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        #expect(c.year == y && c.month == m && c.day == day, sourceLocation: sourceLocation)
    }
}
