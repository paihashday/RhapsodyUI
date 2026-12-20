//
//  RelayViewModel.swift
//  RhapsodyUI
//
//  Created by Ossi on 13/11/2026.
//

import Foundation
import Combine


@MainActor
class RelayViewModel: ObservableObject {
    @Published var relays: [Relay] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    
    var unlockedRelays: [Relay] {
        relays.filter { !$0.locked }
    }
    
    
    func fetchRelays() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchRelays: [Relay] = try await APIClient.shared.request(
                endpoint: "relays/list",
                method: .get
            )
            self.relays = fetchRelays
        } catch {
            if let urlError = error as? URLError, urlError.code == .cancelled {
                isLoading = false
                return
            }
            
            self.errorMessage = "Erreur de chargement : \(error.localizedDescription)"
        }
        
        isLoading = false

    }
    
    
    func refreshRelays() async {
        do {
            let fetchedRelays: [Relay] = try await APIClient.shared.request(
                endpoint: "relays/list",
                method: .get
            )
            self.relays = fetchedRelays
        } catch {
            if let urlError = error as? URLError, urlError.code == .cancelled {
                return
            }
            
            print("Erreur lors du rafraîchissement : \(error.localizedDescription)")
        }
    }
    
    
    func createRelay(relay: RelayCreate) async {
        do {
            let createdRelay: Relay = try await APIClient.shared.request(
                endpoint: "relays",
                method: .post,
                body: relay
            )
        } catch {
            print("Erreur lors de la création du relay : \(error)")
        }
    }
    
    
    func updateRelay(relay: Relay) async {
        do {
            let updatedRelay: Relay = try await APIClient.shared.request(
                endpoint: "relays/\(relay.id)",
                method: .put,
                body: relay
            )
            
            if let index = relays.firstIndex(where: { $0.id == relay.id }) {
                relays[index] = updatedRelay
            }
        } catch {
            print("Erreur lors de la mise à jour du relay : \(error)")
        }
    }
    
    
    
    func toggleRelay(id: Int, newState: Bool) async {
        do {
            let payload = [
                "relays": [
                    String(id): newState
                ]
            ]
            
            let _: [String: String] = try await APIClient.shared.request(
                endpoint: "relays/toggle/",
                method: .post,
                body: payload
            )
            
            if let index = relays.firstIndex(where: { $0.id == id }) {
                relays[index].state = newState
            }
        } catch {
            print("Erreur lors de la modification : \(error)")
        }
    }
}
