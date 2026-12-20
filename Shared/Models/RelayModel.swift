//
//  RelayModel.swift
//  RhapsodyUI
//
//  Created by Ossi on 13/11/2026.
//

import Foundation


struct Relay: Codable,Identifiable {
    let id: Int
    var name: String
    let position: Int
    var state: Bool
    var locked: Bool
    var hidden: Bool
    let relayboardID: String
    
    enum CodingKeys: String, CodingKey {
        case id, name, position, state, locked, hidden
        case relayboardID = "relayboard_id"
    }
}

struct RelayCreate: Encodable {
    let name: String
    let position: Int
    let state: Bool
    let locked: Bool
    let hidden: Bool
    let relayboardID: String
    
    enum CodingKeys: String, CodingKey {
        case name, position, state, locked, hidden
        case relayboardID = "relayboard_id"
    }
}
