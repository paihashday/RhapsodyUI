//
//  WLEDInfosEditTabView.swift
//  RhapsodyUI for iOS
//
//  Created by Ossi on 11/12/2026.
//

import SwiftUI

struct WLEDInfosEditTabView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State var wled: WLED
    @State var isSaving: Bool = false
    
    let onSave: (WLED) async -> Void
    
    @StateObject private var WLEDVM = WLEDViewModel()
    @StateObject private var relayVM = RelayViewModel()
    
    private var canSave: Bool {
        !wled.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !wled.IPAddress.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !wled.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !isSaving
    }
    
    
    var body: some View {
        Form {
            Section("Nom") {
                TextField("Nom de la carte", text: $wled.name)
            }
            
            Section("Identification et communication") {
                TextField("Adresse IP de la carte", text: $wled.IPAddress)
                Text($wled.id)
                    .foregroundStyle(.gray)
            }
            
            Section(header: Text("Relais"), footer: Text("Indique le relais sur lequel est branchée la cartee WLED")) {
                Picker("Relais", selection: $wled.relayId) {
                    Text("Choisir un relais").tag(Optional<Relay.ID>.none)
                    ForEach(relayVM.relays) { relay in
                        Text("#\(relay.id) \(relay.name)")
                            .tag(Optional(relay.id))
                    }
                }
                .pickerStyle(.automatic)
            }
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                }
            }
            
            
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    Task {
                        await saveWLEDInfos()
                        dismiss()
                    }
                } label: {
                    Text("Enregistrer")
                }
                .buttonStyle(.glassProminent)
                .disabled(!canSave)
            }
        }
        .task {
            await relayVM.fetchRelays()
        }
        
    }
    
    
    func saveWLEDInfos() async {
        wled.name = wled.name.trimmingCharacters(in: .whitespacesAndNewlines)
        wled.IPAddress = wled.IPAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        await onSave(wled)
    }
}

#Preview {
    let sampleWLED = WLED(
        id: "testouille",
        name: "Un nom générique",
        IPAddress: "192.168.1.254",
        relayId: 16,
        currentState: "Ceci est un test"
    )
    
    WLEDInfosEditTabView(wled: sampleWLED) { ihatebenz in
        print("I hate this guy so fucking bad. I wanna burst every time he tries to speak to me like nothing happened. What a dick")
    }
}
