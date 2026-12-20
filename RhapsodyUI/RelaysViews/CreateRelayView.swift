//
//  CreateRelayView.swift
//  RhapsodyUI for iOS
//
//  Created by Ossi on 04/12/2026.
//

import SwiftUI

struct CreateRelayView: View {
    @Environment(\.dismiss) private var dismiss
    
    let onSave: (RelayCreate) async -> Void
    
    @StateObject private var relayboardVM = RelayboardViewModel()
    @StateObject private var relayVM = RelayViewModel()
    
    @State private var name: String = ""
    @State private var selectedRelayboardID: String? = nil
    @State private var position: Int = 1
    @State private var isLocked: Bool = false
    @State private var isHidden: Bool = false
    
    @State private var isSaving: Bool = false
    
    private var canSave: Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let boardID = selectedRelayboardID ?? ""
        return !trimmedName.isEmpty &&
        !boardID.isEmpty &&
        !isSaving &&
        (1...8).contains(position)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Infos relais") {
                    TextField("Nom du relay", text: $name)
                    
                    if relayboardVM.isLoading {
                        ProgressView("Chargement des relayboards...")
                    } else if relayboardVM.relayboards.isEmpty {
                        Text("Aucune carte disponible")
                            .foregroundStyle(Color.secondary)
                    } else {
                        Picker("Carte", selection: $selectedRelayboardID) {
                            Text("Choisir une carte").tag(Optional<Relayboard.ID>.none)
                            ForEach(relayboardVM.relayboards) { board in
                                Text(board.name)
                                    .tag(Optional(board.id))
                            }
                        }
                    }
                    
                    Stepper("Position \(position)", value: $position, in: 1...8)
                }
                    
                Section("Permissions") {
                    Toggle("Verrouiller", isOn: $isLocked)
                    Toggle("Cacher", isOn: $isHidden)
                }
                
                
                
            }
            .navigationTitle("Créer un relais")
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
                            await saveRelay()
                        }
                    }
                    .buttonStyle(.glassProminent)
                }
            }
            .task {
                await relayboardVM.fetchRelayboards()
            }
        }
    }
    
    private func saveRelay() async {
        guard let boardID = selectedRelayboardID, !boardID.isEmpty else { return }
        
        isSaving = true
        defer { isSaving = false }
        
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let newRelay = RelayCreate(
            name: trimmedName,
            position: position,
            state: true,
            locked: isLocked,
            hidden: isHidden,
            relayboardID: boardID
        )
        
        await onSave(newRelay)
        dismiss()
    }
}

#Preview {
    CreateRelayView() { newRelay in
        print("Hello les abricots")
    }
}
