//
//  MatchPreference.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation

struct MatchPreference: Codable {
    var species: Species?
    var ageMin: Int?
    var ageMax: Int?
    var gender: Gender?
    var personalityTraits: [String]  // 性格标签: 温顺、活泼、粘人、独立等
    var size: PetSize?
    var colorPreference: [String]
    
    static let defaultPreferences = MatchPreference(
        species: nil,
        ageMin: nil,
        ageMax: nil,
        gender: nil,
        personalityTraits: [],
        size: nil,
        colorPreference: []
    )
}

enum PetSize: String, Codable, CaseIterable {
    case small = "small"
    case medium = "medium"
    case large = "large"
    
    var displayName: String {
        switch self {
        case .small: return "小型"
        case .medium: return "中型"
        case .large: return "大型"
        }
    }
    
    var weightRange: String {
        switch self {
        case .small: return "0-10kg"
        case .medium: return "10-25kg"
        case .large: return "25kg+"
        }
    }
}
