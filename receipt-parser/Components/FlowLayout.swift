//
//  FlowLayout.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/2/26.
//


//
//  FlowLayout.swift
//  receipt-parser
//

import SwiftUI

/// Lays views out left to right, wrapping onto a new line when the row is full
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    /// How big the whole layout needs to be
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var widestRow: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)

            // Doesn't fit on this row → start a new one
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }

            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widestRow = max(widestRow, x - spacing)
        }

        return CGSize(width: widestRow, height: y + rowHeight)
    }

    /// Where each view actually goes
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)

            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }

            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}