//
//  RelayboardModel.swift
//  RhapsodyUI
//
//  Created by Ossi on 17/11/2026.
//


import Foundation


struct Relayboard: Codable, Identifiable {
    let id: String
    var IPAddress: String
    var name: String
    
    enum CodingKeys: String, CodingKey {
        case id, name
        case IPAddress = "ip_address"
    }
}
