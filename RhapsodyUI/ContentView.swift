//
//  ContentView.swift
//  RhapsodyUI for iOS
//
//  Created by Ossi on 18/11/2026.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            RelayListView()
                .tabItem {
                    Label("Relays", systemImage: "switch.programmable.square")
                }
            WLEDListView()
                .tabItem {
                    Label("WLED", systemImage: "lightbulb.fill")
                }
            SettingsView()
                .tabItem {
                    Label("Paramètres", systemImage: "gear")
                }
        }
    }
}

#Preview {
    ContentView()
}
