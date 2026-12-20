//
//  NewWLEDView.swift
//  RhapsodyUI for iOS
//
//  Created by Ossi on 22/11/2026.
//

import SwiftUI

struct CreateWLEDView: View {
    enum Field {
        case ip, wledID
    }
    
    @Environment(\.dismiss) private var dismiss
    
    let onSave: (WLED) async -> Void
    
    @StateObject private var wledVM = WLEDViewModel()
    @StateObject private var relayVM = RelayViewModel()
    
    @State private var wledName: String = ""
    @State private var wledIPAddress: String = ""
    @State private var wledID: String = ""
    @State private var selectedRelayID: Int = 0
    
    @State private var isSaving: Bool = false
    @State private var isFetchingID: Bool = false
    @State private var fetchError: String?
    
    @FocusState private var focusedField: Field?
    
    private var serverURL: String = UserDefaults.standard.string(forKey: "serverURL") ?? ""
    
    private var canSave: Bool {
        !wledName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !wledIPAddress.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        selectedRelayID != nil &&
        !wledID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !isSaving
    }
    
    
    var body: some View {
        NavigationView {
            Form {
                Section("Nom") {
                    TextField("Nom de la carte", text:$wledName)
                }
                
                Section("Identification") {
                    TextField("Adresse IP", text: $wledIPAddress)
                        .focused($focusedField, equals: .ip)
                        .onSubmit {
                            Task { await fetchWLEDIdentifier(overwriteExisting: true) }
                        }
                        .onChange(of: focusedField) { oldValue, newValue in
                            handleFocusChange(from: oldValue, to: newValue)
                        }
                    
                    HStack {
                        TextField("Identifiant WLED", text: $wledID)
                            .focused($focusedField, equals: .wledID)
                        
                        if isFetchingID {
                            ProgressView()
                        } else {
                            Button("Détecter") {
                                Task { await fetchWLEDIdentifier(overwriteExisting: true) }
                            }
                            .disabled(wledIPAddress.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                    
                    if let fetchError {
                        Text(fetchError)
                            .font(.caption)
                            .foregroundStyle(Color.red)
                    }
                }
                
                Section(header: Text("Relais"), footer: Text("Indique le relais sur lequel est branchée la carte WLED")) {
                    if relayVM.isLoading {
                        ProgressView("Chargement des relais...")
                    } else if relayVM.relays.isEmpty {
                        Text("Aucun relais disponible")
                    } else {
                        Picker("Relais", selection: $selectedRelayID) {
                            Text("Choisir un relais").tag(Optional<Relay.ID>.none)
                            ForEach(relayVM.relays) { relay in
                                Text("#\(relay.id) \(relay.name)")
                                    .tag(Optional(relay.id))
                            }
                        }
                        .pickerStyle(.automatic)
                    }
                }
            }
            .navigationTitle("Ajouter une carte WLED")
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
                            await saveWLED()
                        }
                    } label: {
                        Text(isSaving ? "Ajout..." : "Ajouter")
                    }
                    .buttonStyle(.glassProminent)
                    .disabled(!canSave)
                }
            }
            .task {
                await relayVM.fetchRelays()
            }
        }
    }
    
    @MainActor
    private func fetchWLEDIdentifier(overwriteExisting: Bool) async {
        let trimmedIP = wledIPAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedIP.isEmpty, !isFetchingID else { return }
        
        isFetchingID = true
        fetchError = nil
        defer { isFetchingID = false }
        
        do {
            let detectedID = try await requestWLEDID(for: trimmedIP)
            if overwriteExisting || wledID.isEmpty {
                wledID = detectedID
            }
        } catch {
            fetchError = "Récupération impossible : \(error.localizedDescription)"
        }
    }
    
    
    private func requestWLEDID(for ip: String) async throws -> String {
        guard let encodedIP = ip.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string:"\(serverURL)wled/discover?ip=\(encodedIP)") else {
            throw URLError(.badURL)
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        struct DiscoverResponse: Decodable { let id: String }
        return try JSONDecoder().decode(DiscoverResponse.self, from: data).id
    }
    
    
    private func handleFocusChange(from oldValue: Field?, to newValue: Field?) {
        guard oldValue == .ip && newValue != .ip else { return }
        Task {
            await fetchWLEDIdentifier(overwriteExisting: true)
        }
    }
    
    
    public func saveWLED() async {
        isSaving = true
        defer { isSaving = false }
        
        let trimmedName = wledName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedIPAddress = wledIPAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedID = wledID.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let newWLED = WLED(
            id: trimmedID,
            name: trimmedName,
            IPAddress: trimmedIPAddress,
            relayId: selectedRelayID,
            currentState: ""
        )
        
        await onSave(newWLED)
        dismiss()
    }
}

#Preview {
    CreateWLEDView() { _ in
        print("Not implemented yet")
    }
}
