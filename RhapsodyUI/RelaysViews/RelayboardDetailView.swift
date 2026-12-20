//
//  RelayboardDetailView.swift
//  RhapsodyUI for iOS
//
//  Created by Ossi on 05/12/2026.
//

import SwiftUI

struct RelayboardDetailView: View {
    @State private var relayboard: Relayboard
    @FocusState private var isNameFocused: Bool
    @FocusState private var isIPAddressFocused: Bool
    let onSave: (Relayboard) async -> Void
    
    @State private var lastSavedName: String
    @State private var lastSavedIPAddress: String
    
    
    public init(relayboard: Relayboard, onSave: @escaping (Relayboard) async -> Void) {
        self._relayboard = State(initialValue: relayboard)
        self._lastSavedName = State(initialValue: relayboard.name)
        self._lastSavedIPAddress = State(initialValue: relayboard.IPAddress)
        self.onSave = onSave
    }
    
    var body: some View {
        Form {
            Section("Nom de la carte") {
                TextField("Nom de la carte", text: $relayboard.name)
                    .focused($isNameFocused)
                    .submitLabel(.done)
                    .onSubmit {
                        Task {
                            await saveIfChanged()
                        }
                    }
            }
                
            Section("Adresse IP") {
                TextField("Adresse IP de la carte", text: $relayboard.IPAddress)
                    .focused($isIPAddressFocused)
                    .submitLabel(.done)
                    .onSubmit {
                        Task {
                            await saveIfChanged()
                        }
                    }
            }
            
            Section("Identifiant") {
                Text(relayboard.id)
                    .foregroundStyle(Color.gray)
            }
        }
        .navigationTitle(relayboard.name)
        .onChange(of: isNameFocused) {_,focused in
            if !focused {
                Task {
                    await saveIfChanged()
                }
            }
        }
        .onChange(of: isIPAddressFocused) {_, focused in
            if !focused {
                Task {
                    await saveIfChanged()
                }
            }
        }
        .onDisappear {
            isNameFocused = false
            isIPAddressFocused = false
            
            Task {
                await saveIfChanged()
            }
        }
    }
    
    private func saveIfChanged() async {
        let trimmedName = relayboard.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedIP = relayboard.IPAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedName.isEmpty, !trimmedIP.isEmpty else {
            relayboard.name = lastSavedName
            relayboard.IPAddress = lastSavedIPAddress
            return
        }
        
        guard trimmedName != lastSavedName || trimmedIP != lastSavedIPAddress else {
            return
        }
        
        relayboard.name = trimmedName
        relayboard.IPAddress = trimmedIP
        lastSavedName = trimmedName
        lastSavedIPAddress = trimmedIP
        
        print(relayboard.name)
        print(relayboard.IPAddress)
        
        await onSave(relayboard)
    }
}

#Preview {
    let sampleRelayboard = Relayboard(
        id: "AEREZ",
        IPAddress: "192.168.1.55",
        name: "ceciestuntest"
    )
    
    
    RelayboardDetailView(relayboard: sampleRelayboard) {_ in 
        print("Nothing to do here")
    }
}
