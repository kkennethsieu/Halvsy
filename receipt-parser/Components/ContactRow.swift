//
//  ContactRow.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/11/26.
//


import SwiftUI

struct ContactRow: View {
    let friend: Friend
    let color: Color
    var showsChevron: Bool = true

    var body: some View {
        HStack(spacing: Spacing.md) {
            AvatarView(name: friend.name, color: color, size: 36)

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(friend.name)
                    .font(.body.weight(.medium))

                if let details = friend.contactDetails {
                    Text(details)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .contentShape(Rectangle())
    }
}
