//
//  ProjectModel.swift
//  RhapsodyUI
//
//  Created by Ossi on 22/11/2026.
//

import Foundation


struct Project: Codable, Identifiable {
    let id: Int
    var name: String
    var description: String
    var showtime: Bool
    var activated: Bool
    var globalAudioLevel: Int?
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, showtime, activated
        case globalAudioLevel = "global_audio_level"
    }
}
