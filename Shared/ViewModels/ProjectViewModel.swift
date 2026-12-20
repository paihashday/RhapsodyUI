//
//  ProjectViewModel.swift
//  RhapsodyUI
//
//  Created by Ossi on 22/11/2026.
//

import Foundation
import Combine

@MainActor
class ProjectViewModel: ObservableObject {
    @Published var projects: [Project] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    func fetchProjects() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedProjects: [Project] = try await APIClient.shared.request(
                endpoint: "projects/list",
                method: .get
            )
            self.projects = fetchedProjects
        } catch {
            if let urlError = error as? URLError, urlError.code == .cancelled {
                return
            }
            
            if let decodingError = error as? DecodingError {
                self.errorMessage = "Erreur de décodage : \(error.localizedDescription)"
                print("Decoding details : \(decodingError)")
            }
            
            if let urlError = error as? URLError {
                self.errorMessage = "Problème de connexion réseau. Vérifiez l'accès au serveur"
                return
            }
            
            self.errorMessage = "Erreur : \(error.localizedDescription)"
        }
    }
}
