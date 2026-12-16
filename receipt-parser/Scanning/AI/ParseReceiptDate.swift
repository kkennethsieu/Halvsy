//
//  ParseReceiptDate.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/16/26.
//

import Foundation

func parseReceiptDate(_ text: String) -> Date? {
    let formats = [
        "M/d/yyyy",  // 12/13/2026
        "M/d/yy",  // 12/12/26
        "MMM d, yyyy",  // Dec 13, 2026
        "yyyy-MM-dd",  // 2026-12-13
    ]

    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")

    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    for format in formats {
        formatter.dateFormat = format
        if let date = formatter.date(from: trimmed) {
            return date
        }
    }
    return nil
}
