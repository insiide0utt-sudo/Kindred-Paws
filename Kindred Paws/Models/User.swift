//
//  User.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation

struct User: Identifiable, Codable {
    var id: String
    var phone: String?
    var nickname: String
    var avatar: String?  // 云存储URL
    var bio: String?
    var location: String?
    var createdAt: Date
    var updatedAt: Date
    var preferences: UserPreferences
    var isEmailVerified: Bool = false
}

struct UserPreferences: Codable {
    var species: Species?
    var ageMin: Int?
    var ageMax: Int?
    var gender: Gender?
    var personalityTraits: [String] = []  // 性格标签
    var activityLevel: ActivityLevel?
    var livingCondition: LivingCondition?
}

enum ActivityLevel: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    
    var displayName: String {
        switch self {
        case .low: return "安静型"
        case .medium: return "平衡型"
        case .high: return "活跃型"
        }
    }
}

enum LivingCondition: String, Codable, CaseIterable {
    case apartment = "apartment"
    case house = "house"
    case yard = "yard"
    
    var displayName: String {
        switch self {
        case .apartment: return "公寓"
        case .house: return "房子"
        case .yard: return "带院子"
        }
    }
}
