//
//  AIService.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation

class AIService {
    static let shared = AIService()
    
    private init() {}
    
    // MARK: - 智能匹配
    
    /// 获取AI推荐的宠物列表
    func getMatchedPets(for user: User, preference: MatchPreference) async throws -> [MatchedPet] {
        // TODO: 集成腾讯云AI服务
        // 暂时使用本地匹配算法
        let allPets = try await CloudBaseService.shared.fetchPets(filter: nil)
        
        let matchedPets = allPets.compactMap { pet -> MatchedPet? in
            guard pet.isAvailable else { return nil }
            
            let score = calculateMatchScore(pet: pet, preference: preference)
            let reasons = generateMatchReasons(pet: pet, preference: preference, score: score)
            
            return MatchedPet(pet: pet, matchScore: score, reasons: reasons)
        }
        
        // 按匹配度排序,筛选分数大于等于60的
        let filtered = matchedPets
            .filter { $0.matchScore >= AppConstants.minMatchScore }
            .sorted { $0.matchScore > $1.matchScore }
            .prefix(AppConstants.dailyRecommendCount)
        
        return Array(filtered)
    }
    
    /// 本地匹配算法
    private func calculateMatchScore(pet: Pet, preference: MatchPreference) -> Double {
        var score = 50.0  // 基础分
        
        // 物种匹配
        if let prefSpecies = preference.species,
           prefSpecies.rawValue == pet.species {
            score += 15
        }
        
        // 性别匹配
        if let prefGender = preference.gender,
           prefGender == pet.gender {
            score += 5
        }
        
        // 年龄匹配
        if let ageMin = preference.ageMin, pet.age >= ageMin {
            score += 10
        }
        if let ageMax = preference.ageMax, pet.age <= ageMax {
            score += 10
        }
        
        // 性格标签匹配
        let tagMatches = pet.tags.filter { preference.personalityTraits.contains($0) }
        score += Double(tagMatches.count) * 5
        
        return min(score, 100.0)
    }
    
    /// 生成匹配理由
    private func generateMatchReasons(pet: Pet, preference: MatchPreference, score: Double) -> [String] {
        var reasons: [String] = []
        
        // 基础匹配度评价
        if score >= 90 {
            reasons.append("完美匹配，各项条件都符合您的偏好")
        } else if score >= 80 {
            reasons.append("高度推荐，与您的偏好很契合")
        } else if score >= 70 {
            reasons.append("不错的选择，值得考虑")
        } else if score >= 60 {
            reasons.append("可以了解一下，可能成为好伙伴")
        }
        
        // 物种匹配
        if let prefSpecies = preference.species,
           prefSpecies.rawValue == pet.species {
            reasons.append("正是您偏爱的\(prefSpecies.displayName)")
        }
        
        // 性别偏好
        if let prefGender = preference.gender,
           prefGender == pet.gender {
            reasons.append("性别符合您的期待")
        }
        
        // 年龄偏好
        if let ageMin = preference.ageMin, pet.age >= ageMin,
           let ageMax = preference.ageMax, pet.age <= ageMax {
            if pet.age < 12 {
                reasons.append("年龄在理想范围内，年幼好培养")
            } else if pet.age >= 24 {
                reasons.append("年龄在理想范围内，性格已经稳定")
            } else {
                reasons.append("年龄在理想范围内，正是好时机")
            }
        }
        
        // 性格标签匹配
        let tagMatches = pet.tags.filter { preference.personalityTraits.contains($0) }
        if !tagMatches.isEmpty {
            reasons.append("性格特征很搭：\(tagMatches.joined(separator: "、"))")
        }
        
        return reasons
    }
    
    // MARK: - 自然语言处理
    
    /// 分析宠物描述文本,提取特征标签
    func analyzePetDescription(_ text: String) async throws -> [String] {
        // TODO: 集成腾讯云AI文本分析服务
        // 暂时使用简单的关键词匹配
        var tags: [String] = []
        
        let keywords: [String: [String]] = [
            "温顺": ["温顺", "乖巧", "安静"],
            "活泼": ["活泼", "好动", "活跃"],
            "粘人": ["粘人", "亲人", "喜欢互动"],
            "独立": ["独立", "自己玩"],
            "聪明": ["聪明", "机灵"],
            "可爱": ["可爱", "萌", "漂亮"]
        ]
        
        for (tag, keywords) in keywords {
            if keywords.contains(where: { text.localizedCaseInsensitiveContains($0) }) {
                tags.append(tag)
            }
        }
        
        return tags
    }
    
    /// 根据用户描述推荐宠物偏好
    func recommendPreferences(from description: String) async throws -> MatchPreference {
        // TODO: 集成腾讯云AI服务
        // 暂时返回默认偏好
        return MatchPreference.defaultPreferences
    }
    
    // MARK: - 智能推荐
    
    /// 每日推荐
    func getDailyRecommendations(for userId: String) async throws -> [Pet] {
        let user = try await CloudBaseService.shared.fetchUser(id: userId)
        
        var preference = MatchPreference.defaultPreferences
        preference.species = user.preferences.species
        preference.ageMin = user.preferences.ageMin
        preference.ageMax = user.preferences.ageMax
        preference.gender = user.preferences.gender
        preference.personalityTraits = user.preferences.personalityTraits
        
        let matched = try await getMatchedPets(for: user, preference: preference)
        return matched.map { $0.pet }
    }
}
