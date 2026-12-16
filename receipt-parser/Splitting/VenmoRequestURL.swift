//
//  VenmoLink.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/9/26.
//

import Foundation

func venmoRequestURL(from username: String, amount: Decimal, note: String) -> URL? {
    var handle = username
        .trimmingCharacters(in: .whitespacesAndNewlines)
    
    if handle.hasPrefix("@") {
        handle.removeFirst()
    }
    
    guard !handle.isEmpty, amount > 0 else { return nil }
    
    var components = URLComponents()
    components.scheme = "https"
    components.host = "venmo.com"
    components.path = "/\(handle)"
    
    var items = [
        URLQueryItem(name:"txn", value: "charge"),
        URLQueryItem(
            name: "amount",
            value: amount.formatted(
                .number
                    .precision(.fractionLength(2))
                    .grouping(.never)
                    .locale(Locale(identifier: "en_US_POSIX"))
            )
        ),
        URLQueryItem(name: "audience", value: "private")
    ]
    
    let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmedNote.isEmpty {
        items.append(URLQueryItem(name: "note", value: trimmedNote))
    }

    components.queryItems = items
    
    return components.url
    
}

/// venmo://paycharge?txn=charge&recipients=sam&amount=12.54&note=Dinner%20Split
func venmoAppURL(from username: String, amount: Decimal, note: String) -> URL? {
    let handle = cleanVenmoUsername(username)
    guard !handle.isEmpty else { return nil }

    var components = URLComponents()
    components.scheme = "venmo"
    components.host = "paycharge"
    components.queryItems = [
        URLQueryItem(name: "txn", value: "charge"),
        URLQueryItem(name: "recipients", value: handle),
        URLQueryItem(name: "amount", value: "\(amount.roundedToCents())"),
        URLQueryItem(name: "note", value: note)
    ]
    return components.url
}

/// "  @Sam-Lee " → "Sam-Lee"
/// "venmo.com/u/sam-lee" or "https://venmo.com/sam-lee" → "sam-lee"
func cleanVenmoUsername(_ input: String) -> String {
    var handle = input.trimmingCharacters(in: .whitespacesAndNewlines)

    // Pasted a profile link? Keep only the last part of the path
    if handle.lowercased().contains("venmo.com/") {
        handle = handle.split(separator: "/").last.map(String.init) ?? handle
        handle = handle.split(separator: "?").first.map(String.init) ?? handle
    }

    // Remove a leading @
    if handle.hasPrefix("@") {
        handle.removeFirst()
    }

    // Venmo usernames only use letters, numbers, - and _
    return handle.filter { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }
}
