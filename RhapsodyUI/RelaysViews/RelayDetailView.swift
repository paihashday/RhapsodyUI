//
//  RelayDetailView.swift
//  RhapsodyUI
//
//  Created by Ossi on 16/11/2026.
//

import SwiftUI

struct RelayDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var relay: Relay
    let onSave: (Relay) async -> Void
    
    public init(relay: Relay, onSave: @escaping (Relay) async -> Void) {
        _relay = State(initialValue: relay)
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Informations du relais")) {
                    TextField("Nom du relais :", text: $relay.name)
                    
                    HStack {
                        Text("Position")
                        Spacer()
                        Text("\(relay.position)")
                            .foregroundStyle(.gray)
                    }
                    
                    HStack {
                        Text("ID")
                        Spacer()
                        Text("\(relay.id)")
                            .foregroundStyle(.gray)
                    }
                    
                    HStack {
                        Text("Relayboard")
                        Spacer()
                        Text("\(relay.relayboardID)")
                            .foregroundStyle(.gray)
                    }
                }
                
                Section(header: Text("Sécurité")) {
                    Toggle("Verrouillé", isOn: $relay.locked)
                }
            }
            .navigationTitle("Modifier le relais \(relay.name)")
            .navigationBarTitleDisplayMode(.inline)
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
                            await onSave(relay)
                        }
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
    }
}


#Preview {
    let sampleRelay = Relay(
        id: 1,
        name: "Salon",
        position: 1,
        state: true,
        locked: false,
        hidden: false,
        relayboardID: "b59405"
    )
    
    RelayDetailView(
        relay: sampleRelay,
        onSave: { updatedRelay in
            print("Saving...")
        }
    )
}
