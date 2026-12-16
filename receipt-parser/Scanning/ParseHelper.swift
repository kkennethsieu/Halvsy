//
//  PriceHelpers.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//


import Foundation

typealias PriceMatch = Regex<(Substring, neg: Substring?, dollars: Substring, cents: Substring)>

func pricePattern() -> PriceMatch {
    /(?:^|[^\d])(?<neg>-)?\$?\s?(?<dollars>\d{1,3}(?:,\d{3})+|\d+)\s?[.,]\s?(?<cents>\d{2})(?:[TN1])?(?!\d)/
}

private func decimal(neg: Substring?, dollars: Substring, cents: Substring) -> Decimal? {
    let whole = dollars.replacingOccurrences(of: ",", with: "")
    guard let value = Decimal(string: "\(whole).\(cents)") else { return nil }
    return neg != nil ? -value : value
}

// Every price on a line
func prices(in line: String) -> [Decimal] {
    line.matches(of: pricePattern()).compactMap {
        decimal(neg: $0.neg, dollars: $0.dollars, cents: $0.cents)
    }
}

// Name + the last price on a line
func splitLine(_ line: String) -> (name: String, price: Decimal)? {
    guard let m = line.matches(of: pricePattern()).last,
          let price = decimal(neg: m.neg, dollars: m.dollars, cents: m.cents)
    else { return nil }

    // Name = everything before the price starts
    let priceStart = m.neg?.startIndex ?? m.dollars.startIndex
    var name = String(line[..<priceStart]).trimmingCharacters(in: .whitespaces)

    // Drop a trailing "$" or "-" left before the number
    while name.hasSuffix("$") || name.hasSuffix("-") {
        name.removeLast()
        name = name.trimmingCharacters(in: .whitespaces)
    }

    // Drop a standalone "S" (OCR'd "$"): "COKE S 2.50" → "COKE"
    if name == "S" || name.hasSuffix(" S") {
        name.removeLast()
        name = name.trimmingCharacters(in: .whitespaces)
    }

    return (name, price)
}

// FIND A QUANTITY
func splitQuantity(_ name: String) -> (quantity: Int, name: String) {
    var words = name.split(whereSeparator: \.isWhitespace).map(String.init)
    guard let first = words.first?.lowercased() else { return (1, name) }

    var quantity = 1

    if let n = Int(first), (1...99).contains(n) {
        // "2 COKE", "2 x COKE"
        quantity = n
        words.removeFirst()
        if words.first?.lowercased() == "x" { words.removeFirst() }
    } else if first.hasSuffix("x"), let n = Int(first.dropLast()), (1...99).contains(n) {
        // "2x COKE"
        quantity = n
        words.removeFirst()
    } else if first.hasPrefix("x"), let n = Int(first.dropFirst()), (1...99).contains(n) {
        // "x2 COKE"
        quantity = n
        words.removeFirst()
    }

    // "2 @ 1.99": drop the "@ unit price" part
    if words.first == "@" {
        words.removeFirst()
        if let next = words.first, !prices(in: next).isEmpty { words.removeFirst() }
    }

    return (quantity, words.joined(separator: " "))
}

func normalizeOCR(_ text: String) -> String {
    let lookalikes: [Character: Character] = [
        "А": "A", "В": "B", "С": "C", "Е": "E", "Н": "H", "К": "K", "М": "M",
        "О": "O", "Р": "P", "Т": "T", "Х": "X", "У": "Y",
        "а": "a", "с": "c", "е": "e", "о": "o", "р": "p", "х": "x", "у": "y",
        "З": "3", "Б": "5"   // seen on scan: "ЗБСТ" = "35CT"
    ]
    return String(text.map { lookalikes[$0] ?? $0 })
}

func cleanName(_ name: String) -> String {
    let parts: [Substring] = name.split(whereSeparator: \.isWhitespace)

    let words = parts.filter { word in
        let isSKU = word.count >= 4 && word.allSatisfy(\.isNumber)        // "369240"
        let hasContent = word.contains { $0.isLetter || $0.isNumber }      // drops "$", "*", "-"
        return !isSKU && hasContent
    }

    let joined = words.joined(separator: " ")
    let junk = CharacterSet(charactersIn: "$*#-:.").union(.whitespaces)
    return joined.trimmingCharacters(in: junk)
}

func parseDate(in rows: [String]) -> Date? {
    guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue)
    else { return nil }

    for row in rows {
        let range = NSRange(row.startIndex..., in: row)
        for match in detector.matches(in: row, range: range) {
            guard let date = match.date else { continue }
            let text = (row as NSString).substring(with: match.range)

            // A time alone ("3:37 PM") becomes *today*, so require a real date part
            let hasDatePart = text.contains("/") || text.contains("-")
                || text.range(of: #"[A-Za-z]{3}"#, options: .regularExpression) != nil
            guard hasDatePart else { continue }

            // Sanity check: not in the future, not older than 2 years
            guard date <= .now.addingTimeInterval(86_400),
                  date > .now.addingTimeInterval(-2 * 365 * 86_400) else { continue }

            return date
        }
    }
    return nil
}

func parseMerchant(in rows: [String]) -> String? {
    let junk = CharacterSet.alphanumerics.union(.whitespaces).inverted

    for row in rows.prefix(6) {
        let clean = row.trimmingCharacters(in: junk)          // "•CVS pharmacy®" → "CVS pharmacy"
        guard clean.filter(\.isLetter).count >= 3 else { continue }

        if clean.first?.isNumber == true { continue }          // address: "3458 S SEPULVEDA"
        if !prices(in: clean).isEmpty { continue }             // has a price
        if parseDate(in: [clean]) != nil { continue }          // a date row

        let skip = ["WELCOME", "RECEIPT", "PHONE", "TEL", "ORDER"]
        if skip.contains(where: clean.uppercased().hasPrefix) { continue }

        return clean
    }
    return nil
}
