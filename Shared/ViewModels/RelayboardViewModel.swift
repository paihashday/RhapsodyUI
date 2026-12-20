//
//  RelayboardViewModel.swift
//  RhapsodyUI
//
//  Created by Ossi on 18/11/2026.
//

import Foundation
import Combine


@MainActor
class RelayboardViewModel: ObservableObject {
    @Published var relayboards: [Relayboard] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    
    func fetchRelayboards() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchRelayboards: [Relayboard] = try await APIClient.shared.request(
                endpoint: "relayboards/list/",
                method: .get
            )
            self.relayboards = fetchRelayboards
        } catch {
            if let urlError = error as? URLError, urlError.code == .cancelled {
                return
            }
            
            if let decodingError = error as? DecodingError {
                self.errorMessage = "Erreur de décodage : \(decodingError.localizedDescription)"
                print("Decoding details : \(decodingError)")
                return
            }
            
            if let urlError = error as? URLError {
                self.errorMessage = "Problème de connexion réseau. Vérifiez l'accès au serveur"
                return
            }
            
            self.errorMessage = "Erreur : \(error.localizedDescription)"
        }
        
        self.isLoading = false
        
    }
    
    
    func updateRelayboard(relayboard: Relayboard) async {
        do {
            let updatedRelayboard: Relayboard = try await APIClient.shared.request(
                endpoint: "relayboards/\(relayboard.id)",
                method: .put,
                body: relayboard
            )
            
            if let index = relayboards.firstIndex(where: { $0.id == relayboard.id }) {
                relayboards[index] = updatedRelayboard
            }
        } catch {
            print("Erreur lors de la mise à jour de la carte de relais : \(error)")
        }
    }
    
    
    func createRelayboard(relayboard: Relayboard) async {
        do {
            let createdRelayboard: Relayboard = try await APIClient.shared.request(
                endpoint: "relayboards",
                method: .post,
                body: relayboard
            )
            
            if let index = relayboards.firstIndex(where: { $0.id == relayboard.id }) {
                relayboards[index] = createdRelayboard
            }
        } catch {
            print("Erreur lors de la création de la carte relais : \(error)")
        }
    }
}
