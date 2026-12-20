//
//  CreateRelayboardView.swift
//  RhapsodyUI for iOS
//
//  Created by Ossi on 05/12/2026.
//

import SwiftUI

struct CreateRelayboardView: View {
    @Environment(\.dismiss) private var dismiss
    
    let onSave: (Relayboard) async -> Void
    
    @State private var cardID: String = ""
    @State private var cardName: String = ""
    @State private var cardIPAddress: String = ""
    @State private var isSaving: Bool = false
    
    
    private var canSave: Bool {
        !cardID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !cardName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !cardIPAddress.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !isSaving
    }
    
    
    var body: some View {
        NavigationStack {
            Group {
                Form {
                    Section("Informations de la carte") {
                        TextField("Identifiant de la carte", text: $cardID)
                        TextField("Nom de la carte", text: $cardName)
                        TextField("Adresse IP de la carte", text: $cardIPAddress)
                    }
                }
            }
            .navigationTitle("Créer une relayboard")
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
                    Button(isSaving ? "Enregistrement..." : "Enregistrer") {
                        Task {
                            await saveRelayboard()
                        }
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(!canSave)
                }
            }
        }
    }
    
    private func saveRelayboard() async {
        isSaving = true
        defer { isSaving = false }
        
        let trimmedID = cardID.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedName = cardName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedIP = cardIPAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let newRelayboard = Relayboard(
            id: trimmedID,
            IPAddress: trimmedIP,
            name: trimmedName
        )
        
        await onSave(newRelayboard)
        dismiss()
    }
}

#Preview {
    CreateRelayboardView() { newRelayboard in
        print("Hello les abricots")
    }
}
