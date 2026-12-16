//
//  LabelDivider.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/2/26.
//

import SwiftUI

struct LabelDivider: View {
    let label: String
    
    var body: some View {
        HStack (spacing: Spacing.md){
            line
            
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .fixedSize()
            
            line
        }
    }
    
    private var line: some View {
        Rectangle()
            .fill(.gray.opacity((0.3)))
            .frame(height: 1)
    }
}
