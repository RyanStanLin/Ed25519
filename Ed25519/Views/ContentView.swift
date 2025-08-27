//
//  ContentView.swift
//  Ed25519
//
//  Created by Ryan on 8/27/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            SignView()
                .tabItem {
                    Label("Sign", systemImage: "signature")
                }

            VerifyView()
                .tabItem {
                    Label("Verify", systemImage: "checkmark.circle.fill")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle.fill")
                }
        }
    }
}

#Preview {
    ContentView()
}
