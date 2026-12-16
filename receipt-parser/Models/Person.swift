//
//  Person.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import Foundation

struct Person: Identifiable, Hashable, Codable {
    var id = UUID()
    var name: String
    var venmoUsername: String?
    var phoneNumber: String?

}
