//
//  Ed25519App.swift
//  Ed25519
//
//  Created by Ryan on 8/27/25.
//

import SwiftUI
import SwiftData

@main
struct Ed25519App: App {
    var body: some Scene {
            WindowGroup {
                ContentView()
            }
            .modelContainer(for: Profile.self)
        }
}
