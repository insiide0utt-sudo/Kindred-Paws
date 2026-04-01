//
//  Pet.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation

struct Pet: Identifiable, Codable {
    var id: String
    var name: String
    var species: String  // 猫/狗/其他
    var breed: String
    var age: Int  // 月龄
    var gender: Gender
    var location: String
    var description: String
    var images: [String]  // 云存储URL
    var healthStatus: String
    var adoptionRequirements: [String]
    var isAvailable: Bool
    var createdAt: Date
    var tags: [String]  // 用于AI匹配的特征标签
    var shelterId: String  // 救助站ID
}

enum Gender: String, Codable, CaseIterable {
    case male = "male"
    case female = "female"
    
    var displayName: String {
        switch self {
        case .male: return "公"
        case .female: return "母"
        }
    }
}

enum Species: String, Codable, CaseIterable {
    case cat = "cat"
    case dog = "dog"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .cat: return "猫"
        case .dog: return "狗"
        case .other: return "其他"
        }
    }
}

struct PetFilter {
    var species: Species?
    var ageMin: Int?
    var ageMax: Int?
    var gender: Gender?
    var location: String?
    var tags: [String] = []
}

struct MatchedPet {
    let pet: Pet
    let matchScore: Double  // 0-100
    let reasons: [String]
}
