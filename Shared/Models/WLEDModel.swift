//
//  WLEDModel.swift
//  RhapsodyUI
//
//  Created by Ossi on 20/11/2026.
//

import Foundation


struct WLED: Codable, Identifiable {
    let id: String
    var name: String
    var IPAddress: String
    var relayId: Int
    var currentState: String
    
    enum CodingKeys: String, CodingKey {
        case id, name
        case IPAddress = "ip_address"
        case relayId = "relay_id"
        case currentState = "current_state"
    }
}

struct EffectProfile: Identifiable, Hashable {
    let id: Int
    let name: String
    let supportsSpeed: Bool
    let supportsIntensity: Bool
    let colorCount: Int
    let supportsPalette: Bool
}


