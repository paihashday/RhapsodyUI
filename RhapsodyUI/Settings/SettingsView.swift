//
//  SettingsView.swift
//  RhapsodyUI for iOS
//
//  Created by Ossi on 05/12/2026.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("serverURL") private var serverURL: String = ""
    
    
    var body: some View {
        NavigationStack {
            Group {
                Form {
                    Section(header: Text("Adresse du serveur"), footer: Text("Exemple de requête \(serverURL)relays/list")) {
                        TextField("http://adresse-du-serveur.net", text: $serverURL)
                    }
                }
            }
            .navigationTitle("Paramètres")
        }
    }
}

#Preview {
    SettingsView()
}
