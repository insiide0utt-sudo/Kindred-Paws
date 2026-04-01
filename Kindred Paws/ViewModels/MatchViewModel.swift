//
//  MatchViewModel.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation

@MainActor
class MatchViewModel: ObservableObject {
    @Published var matchedPets: [MatchedPet] = []
    @Published var currentIndex = 0
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var preference: MatchPreference = MatchPreference.defaultPreferences
    @Published var likedPetIds: Set<String> = []
    @Published var dislikedPetIds: Set<String> = []
    
    var currentPet: MatchedPet? {
        guard currentIndex < matchedPets.count else { return nil }
        return matchedPets[currentIndex]
    }
    
    var hasMoreCards: Bool {
        currentIndex < matchedPets.count
    }
    
    init() {
        loadMatches()
    }
    
    // MARK: - 匹配数据
    
    func loadMatches() {
        Task {
            await fetchMatches()
        }
    }
    
    func refreshMatches() {
        currentIndex = 0
        matchedPets.removeAll()
        loadMatches()
    }
    
    private func fetchMatches() async {
        isLoading = true
        errorMessage = nil

        defer { isLoading = false }

        let user = AuthService.shared.currentUser ?? User(
            id: "guest",
            phone: "",
            nickname: "访客",
            avatar: nil,
            bio: "",
            location: "上海",
            createdAt: Date(),
            updatedAt: Date(),
            preferences: UserPreferences(
                species: nil,
                ageMin: nil,
                ageMax: nil,
                gender: nil,
                personalityTraits: [],
                activityLevel: nil,
                livingCondition: nil
            )
        )

        do {
            let matches = try await AIService.shared.getMatchedPets(for: user, preference: preference)

            // 过滤掉已经喜欢的和跳过的
            let filtered = matches.filter { match in
                !likedPetIds.contains(match.pet.id) &&
                !dislikedPetIds.contains(match.pet.id)
            }

            matchedPets = filtered
        } catch {
            errorMessage = "加载匹配失败: \(error.localizedDescription)"
        }
    }
    
    // MARK: - 卡片操作
    
    func likeCurrentPet() {
        guard let pet = currentPet?.pet else { return }
        likedPetIds.insert(pet.id)
        
        // TODO: 记录用户偏好到CloudBase
        currentIndex += 1
    }
    
    func dislikeCurrentPet() {
        guard let pet = currentPet?.pet else { return }
        dislikedPetIds.insert(pet.id)
        
        // TODO: 记录用户偏好到CloudBase
        currentIndex += 1
    }
    
    func reset() {
        currentIndex = 0
        likedPetIds.removeAll()
        dislikedPetIds.removeAll()
    }
    
    // MARK: - 偏好设置
    
    func updatePreference(_ newPreference: MatchPreference) {
        preference = newPreference
        refreshMatches()
    }
    
    func loadUserPreference() {
        if let user = AuthService.shared.currentUser {
            preference.species = user.preferences.species
            preference.ageMin = user.preferences.ageMin
            preference.ageMax = user.preferences.ageMax
            preference.gender = user.preferences.gender
            preference.personalityTraits = user.preferences.personalityTraits
        }
    }
    
    func savePreference() {
        Task {
            guard let userId = AuthService.shared.currentUser?.id else { return }
            
            var user = AuthService.shared.currentUser!
            user.preferences.species = preference.species
            user.preferences.ageMin = preference.ageMin
            user.preferences.ageMax = preference.ageMax
            user.preferences.gender = preference.gender
            user.preferences.personalityTraits = preference.personalityTraits
            
            try? await CloudBaseService.shared.updateUser(user)
        }
    }
}
