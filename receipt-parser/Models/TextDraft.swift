//
//  TextDraft.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/10/26.
//

import Foundation

/// A text waiting to be sent
struct TextDraft: Identifiable {
    let id = UUID()
    let phone: String
    let body: String
}
