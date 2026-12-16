//
//  Colors.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//

import SwiftUI

import SwiftUI

extension Color {
    // Backgrounds
    static let screenBackground = Color(.systemGroupedBackground)
    static let cardBackground = Color(.secondarySystemGroupedBackground)
    static let cardHeader = Color.gray.opacity(0.08)

    // Lines and borders
    static let subtleBorder = Color.gray.opacity(0.3)

    // Status
    static let statusDone = Color.green
    static let statusPending = Color.orange
    
    static let controlFill = Color.gray.opacity(0.15)
    
    // Logo Colors
    
    static let halvsyGreen = Color(red: 14 / 255, green: 59 / 255, blue: 46 / 255)    // #0E3B2E
    static let halvsyMint  = Color(red: 61 / 255, green: 220 / 255, blue: 151 / 255)  // #3DDC97
    static let halvsyCream = Color(red: 255 / 255, green: 248 / 255, blue: 236 / 255) // #FFF8EC
}
