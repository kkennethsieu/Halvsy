//
//  ReceiptParser.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import Foundation

protocol ReceiptParser {
    func parse(lines: [String]) async -> Receipt
}
