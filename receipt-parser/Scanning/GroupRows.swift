//
//  GroupRows.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/15/26.
//

import Vision

struct LineBox {
    let text: String
    let points: [NormalizedPoint]  // TL, TR, BR, BL
}

func groupRows(_ boxes: [LineBox]) -> [String] {
    let boxes = boxes.filter { $0.points.count == 4 }

    // 1. Slope from wide lines only (short ones come back flat)
    let slopes = boxes.compactMap { b -> Double? in
        let tl = b.points[0]
        let tr = b.points[1]
        guard tr.x - tl.x > 0.3 else { return nil }
        return (tr.y - tl.y) / (tr.x - tl.x)
    }.sorted()
    let slope = slopes.isEmpty ? 0 : slopes[slopes.count / 2]

    // 2. Straightened items
    struct Item {
        let text: String
        let minX: Double
        let maxX: Double
        let row: Double
        let height: Double
    }
    let items = boxes.map { b -> Item in
        let xs = b.points.map(\.x)
        let cx = xs.reduce(0, +) / 4
        let cy = b.points.map(\.y).reduce(0, +) / 4
        return Item(
            text: b.text,
            minX: xs.min()!,
            maxX: xs.max()!,
            row: cy - slope * cx,
            height: b.points[0].y - b.points[3].y
        )
    }

    let heights = items.map(\.height).sorted()
    guard !heights.isEmpty else { return [] }
    let lineHeight = heights[heights.count / 2]
    let tolerance = lineHeight * 0.5

    func center(_ row: [Item]) -> Double {
        row.map(\.row).reduce(0, +) / Double(row.count)
    }
    func overlaps(_ a: Item, _ b: Item) -> Bool {
        a.minX < b.maxX && b.minX < a.maxX
    }

    // 3. Group: compare to the row's center (no chaining),
    //    and never put two horizontally overlapping lines in one row
    var rows: [[Item]] = []
    for item in items.sorted(by: { $0.row > $1.row }) {
        if let last = rows.last,
            abs(center(last) - item.row) < tolerance,
            !last.contains(where: { overlaps($0, item) })
        {
            rows[rows.count - 1].append(item)
        } else {
            rows.append([item])
        }
    }
    // 4. Attach price-only rows to the nearest neighbor row without a price
    func text(_ row: [Item]) -> String {
        row.sorted { $0.minX < $1.minX }.map(\.text).joined(separator: " ")
    }
    func hasPrice(_ row: [Item]) -> Bool { !prices(in: text(row)).isEmpty }
    func isPriceOnly(_ row: [Item]) -> Bool {
        let t = text(row)
        return hasPrice(row)
            && !t.contains { $0.isLetter && !"TN".contains($0) }
    }

    var i = 0
    while i < rows.count {
        if isPriceOnly(rows[i]) {
            let c = center(rows[i])
            let neighbor = [i - 1, i + 1]
                .filter { rows.indices.contains($0) && !hasPrice(rows[$0]) }
                .filter { abs(center(rows[$0]) - c) < lineHeight * 1.5 }
                .min { abs(center(rows[$0]) - c) < abs(center(rows[$1]) - c) }
            if let j = neighbor {
                rows[j].append(contentsOf: rows[i])
                rows.remove(at: i)
                if j < i { i -= 1 }
                continue
            }
        }
        i += 1
    }

    // 5. Each row left → right
    return rows.map(text)
}
