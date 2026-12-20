//
//  ContentView.swift
//  RhapsodyUI for mac
//
//  Created by Ossi on 17/11/2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = RelayViewModel()
    
    
    var body: some View {
        List(viewModel.relays) { relay in
            Text("Bonjour")
        }
        
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
