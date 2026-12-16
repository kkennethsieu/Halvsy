//
//  RequestProblem.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 12/9/26.
//

import SwiftUI
import UIKit

enum RequestProblem {
    case cantBuildLink(Person)
    case venmoNotInstalled(Person, Decimal)
    
    var title: String {
        switch self {
        case .cantBuildLink: "Can't open Venmo"
        case .venmoNotInstalled: "Venmo isn't installed"
        }
    }
    
    var message: String {
        switch self {
        case .cantBuildLink(let p):
            "Check \(p.name)'s Venmo username and try again."
        case .venmoNotInstalled(let p, let amount):
            "Request \(amount.usd) from \(p.name) in another app, or install Venmo."
        }
    }
    
}

extension View {
    /// Shows the right alert for a Request problem
    func requestProblemAlert(
        _ problem: Binding<RequestProblem?>,
        onEditUsername: @escaping (Person) -> Void
    ) -> some View {
        modifier(RequestProblemAlert(problem: problem, onEditUsername: onEditUsername))
    }
}

private struct RequestProblemAlert: ViewModifier {
    @Binding var problem: RequestProblem?
    let onEditUsername: (Person) -> Void

    @Environment(\.openURL) private var openURL

    func body(content: Content) -> some View {
        content.alert(
            problem?.title ?? "",
            isPresented: Binding(
                get: { problem != nil },
                set: { if !$0 { problem = nil } }
            ),
            presenting: problem
        ) { problem in
            switch problem {
            case .cantBuildLink(let person):
                Button("Edit username") { onEditUsername(person) }
            case .venmoNotInstalled(_, let amount):
                Button("Copy amount") {
                    UIPasteboard.general.string = amount.formatted(.number.precision(.fractionLength(2)))
                }
                Button("Get Venmo") {
                    if let url = URL(string: "itms-apps://apps.apple.com/app/id351727428") {
                        openURL(url)
                    }
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: { problem in
            Text(problem.message)
        }
    }
}
