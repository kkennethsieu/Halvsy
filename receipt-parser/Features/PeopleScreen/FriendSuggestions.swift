//
//  FriendSuggestions.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/8/26.
//

import SwiftUI
import SwiftData

struct FriendSuggestions: View {
    @Environment(\.modelContext) private var context
    var suggestions: [Friend]
    
    var add: (Friend) -> Void
    
    var body: some View {
        Section {
            if suggestions.isEmpty {
                Text("People you split with are saved here automatically.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(suggestions.enumerated()), id: \.element.id) { index, friend in
                    Button {
                        add(friend)
                        //                        editingFriend = friend
                    } label: {
                        ContactRow(friend: friend, color: AvatarView.color(for: index), showsChevron: true)
                    }
                    .buttonStyle(.plain)
                }
                .onDelete { offsets in
                    for index in offsets { context.delete(suggestions[index]) }
                    try? context.save()
                }
            }
        } header: {
            Text("Contacts")
        }
        //        VStack(alignment: .leading, spacing: Spacing.sm) {
        //            Text("Recent")
        //                .font(.label)
        //                .foregroundStyle(.secondary)
        //                .textCase(.uppercase)
        //
        //            FlowLayout(spacing: Spacing.sm) {
        //                ForEach(suggestions.prefix(10)) { friend in
        //                    Button {
        //                        add(friend)
        //                    } label: {
        //                        Label(friend.name, systemImage: "plus")
        //                            .font(.subheadline.weight(.medium))
        //                            .padding(.horizontal, Spacing.md)
        //                            .padding(.vertical, Spacing.xs + 2)
        //                            .chipStyle(isSelected: false)
        //                    }
        //                    .buttonStyle(.plain)
        //                }
        //            }
        //            .frame(maxWidth: .infinity, alignment: .leading)
        //        }
        //        .padding(.bottom, Spacing.sm)
        //    }
    }
}

//#Preview {
//    FriendSuggestions()
//}
