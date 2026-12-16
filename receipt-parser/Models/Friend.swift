//
//  Friend.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//

import Foundation
import SwiftData

@Model
final class Friend {
    var name: String
    var venmoUsername: String?
    var phoneNumber: String?
    var lastUsed: Date
    
    init(name: String, venmoUsername: String? = nil, phoneNumber: String? = nil) {
        self.name = name
        self.venmoUsername = venmoUsername
        self.phoneNumber = phoneNumber
        self.lastUsed = .now
    }
}

extension Friend {
    /// Saves everyone from a finished split (except you) as friends.
    /// Existing friends are matched by name and get their lastUsed and Venmo updated.
    static func save(_ people: [Person], in context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<Friend>())) ?? []

        for person in people.dropFirst() {                    // skip "You"
            let name = person.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { continue }

            if let friend = existing.first(where: { $0.name.lowercased() == name.lowercased() }) {
                friend.lastUsed = .now
                if let venmo = person.venmoUsername, !venmo.isEmpty {
                    friend.venmoUsername = venmo
                }
                if let phone = person.phoneNumber, !phone.isEmpty {
                    friend.phoneNumber = phone
                }
            } else {
                context.insert(Friend(name: name, venmoUsername: person.venmoUsername, phoneNumber: person.phoneNumber))
            }
        }
    }
    
    /// "@sam-lee · (555) 123-4567"
    var contactDetails: String? {
        let parts = [venmoUsername.map { "@\($0)" }, phoneNumber]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
    
}
