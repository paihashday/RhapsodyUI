//
//  WLEDViewModel.swift
//  RhapsodyUI
//
//  Created by Ossi on 20/11/2026
//

import Foundation
import Combine


enum ReachabilityStatus {
    case unknown
    case online
    case offline
}


@MainActor
class WLEDViewModel: ObservableObject {
    @Published var WLEDs: [WLED] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var statusByID: [String: ReachabilityStatus] = [:]
    
    func fetchWLEDs() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchWLEDs: [WLED] = try await APIClient.shared.request(
                endpoint: "wled/list",
                method: .get
            )
            self.WLEDs = fetchWLEDs
        } catch {
            if let urlError = error as? URLError, urlError.code == .cancelled {
                isLoading = false
                return
            }
            self.errorMessage = "Erreur de chargement : \(error.localizedDescription)"
         }
        
        isLoading = false
    }
    
    
    func refreshWLEDs() async {
        do {
            let fetchedWLEDs: [WLED] = try await APIClient.shared.request(
                endpoint: "wled/list",
                method: .get
            )
            self.WLEDs = fetchedWLEDs
        } catch {
            if let urlError = error as? URLError, urlError.code == .cancelled {
                return
            }
            print("Erreur lors du rafraîchissement : \(error.localizedDescription)")
        }
    }
    
    
    func createWLED(wled: WLED) async {
        do {
            let newWLED: WLED = try await APIClient.shared.request(
                endpoint: "wled/",
                method: .post,
                body: wled
            )
            
            if let index = WLEDs.firstIndex(where: { $0.id == wled.id }) {
                WLEDs[index] = newWLED
            }
        } catch {
            print("Erreur lors de la création de la carte WLED \(error.localizedDescription)")
        }
    }
    
    
    func updateWLED(wled: WLED) async {
        do {
            let updatedWLED: WLED = try await APIClient.shared.request(
                endpoint: "wled/\(wled.id)",
                method: .put,
                body: wled
            )
            
            if let index = WLEDs.firstIndex(where: { $0.id == wled.id }) {
                WLEDs[index] = updatedWLED
            }
        } catch {
            print("Erreur lors de la mise à jour de la carte WLED \(error.localizedDescription)")
        }
    }
    
    
    func checkStatus(for wled: WLED) async {
        let key: String = wled.id
        guard let url = URL(string: "http://\(wled.IPAddress)/json/info") else {
            statusByID[key] = .offline
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 1.5
        
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse,
               (200...299).contains(httpResponse.statusCode) {
                statusByID[key] = .online
            } else {
                statusByID[key] = .offline
            }
        } catch {
            statusByID[key] = .offline
        }
    }
    
    
    func checkAllStatuses() async {
        await withTaskGroup(of: Void.self) { group in
            for wled in WLEDs {
                group.addTask {
                    await self.checkStatus(for: wled)
                }
            }
        }
    }
}
