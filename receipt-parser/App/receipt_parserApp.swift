//
//  receipt_parserApp.swift
//  receipt-parser
//
//  Created by Kenneth Sieu on 11/25/26.
//

import SwiftUI
import SwiftData

@main
struct receipt_parserApp: App {
    @State private var path: [Route] = []
    @State private var session: SplitSession?
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack{
                NavigationStack(path: $path){
                    HomeScreen(path: $path, session: $session)
                        .navigationDestination(for: Route.self){route in
                            switch route{
                            case .people: PeopleScreen(path: $path)
                            case .assign:
                                AssignScreen(path: $path)
                            case .summary:
                                SummaryScreen(path: $path)
                            default:
                                PeopleScreen(path: $path)
                            }
                        }
                }
                .environment(session)
                .onChange(of: session?.data) { _, newData in
                    if let newData { session?.record.data = newData }
                }
                
                if showSplash {
                    SplashView {
                        withAnimation(.easeOut(duration: 0.2)) { showSplash = false }
                    }
                    .transition(.opacity)
                    .zIndex(1)
                }
            }
        }
        .modelContainer(for: [SplitRecord.self, Friend.self])
    }
}
