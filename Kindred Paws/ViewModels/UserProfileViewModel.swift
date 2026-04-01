//
//  UserProfileViewModel.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation

@MainActor
class UserProfileViewModel: ObservableObject {
    @Published var user: User?
    @Published var applications: [AdoptionApplication] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showLogin = false
    
    init() {
        loadUserData()
    }
    
    // MARK: - 用户数据
    
    func loadUserData() {
        Task {
            await fetchUserData()
        }
    }
    
    private func fetchUserData() async {
        guard AuthService.shared.isLoggedIn else {
            user = nil
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        guard let currentUser = AuthService.shared.currentUser else { return }
        
        do {
            let fetchedUser = try await CloudBaseService.shared.fetchUser(id: currentUser.id)
            user = fetchedUser
            
            // 同时加载申请列表
            applications = try await CloudBaseService.shared.fetchUserApplications(userId: currentUser.id)
        } catch {
            errorMessage = "加载失败: \(error.localizedDescription)"
        }
    }
    
    // MARK: - 更新用户信息
    
    func updateNickname(_ nickname: String) {
        Task {
            do {
                try await AuthService.shared.updateUserInfo(["nickname": nickname])
                if var user = user {
                    user.nickname = nickname
                    user.updatedAt = Date()
                    self.user = user
                }
            } catch {
                errorMessage = "更新失败: \(error.localizedDescription)"
            }
        }
    }
    
    func updateBio(_ bio: String) {
        Task {
            do {
                try await AuthService.shared.updateUserInfo(["bio": bio])
                if var user = user {
                    user.bio = bio
                    user.updatedAt = Date()
                    self.user = user
                }
            } catch {
                errorMessage = "更新失败: \(error.localizedDescription)"
            }
        }
    }
    
    func updateLocation(_ location: String) {
        Task {
            do {
                try await AuthService.shared.updateUserInfo(["location": location])
                if var user = user {
                    user.location = location
                    user.updatedAt = Date()
                    self.user = user
                }
            } catch {
                errorMessage = "更新失败: \(error.localizedDescription)"
            }
        }
    }
    
    func updateAvatar(imageURL: String) {
        Task {
            do {
                try await AuthService.shared.updateUserInfo(["avatar": imageURL])
                if var user = user {
                    user.avatar = imageURL
                    user.updatedAt = Date()
                    self.user = user
                }
            } catch {
                errorMessage = "更新失败: \(error.localizedDescription)"
            }
        }
    }
    
    // MARK: - 领养申请
    
    func loadApplications() {
        Task {
            guard let userId = AuthService.shared.currentUser?.id else { return }
            
            isLoading = true
            defer { isLoading = false }
            
            do {
                applications = try await CloudBaseService.shared.fetchUserApplications(userId: userId)
            } catch {
                errorMessage = "加载失败: \(error.localizedDescription)"
            }
        }
    }
    
    func submitApplication(
        pet: Pet,
        livingCondition: String,
        experience: String,
        reason: String
    ) {
        Task {
            isLoading = true
            defer { isLoading = false }
            
            guard let currentUser = AuthService.shared.currentUser else {
                errorMessage = "请先登录"
                return
            }
            
            let application = AdoptionApplication(
                id: UUID().uuidString,
                petId: pet.id,
                userId: currentUser.id,
                userName: currentUser.nickname,
                userPhone: currentUser.phone ?? "未提供",
                livingCondition: livingCondition,
                experience: experience,
                reason: reason,
                status: .pending,
                createdAt: Date(),
                updatedAt: Date(),
                reviewedAt: nil,
                reviewerNote: nil,
                petName: pet.name
            )
            
            do {
                try await CloudBaseService.shared.submitApplication(application)
                applications.insert(application, at: 0)
                
                // 发送通知
                NotificationService.shared.sendApplicationStatusUpdate(
                    applicationId: application.id,
                    status: .pending,
                    petName: pet.name
                )
            } catch {
                errorMessage = "提交失败: \(error.localizedDescription)"
            }
        }
    }
    
    func cancelApplication(_ application: AdoptionApplication) {
        Task {
            isLoading = true
            defer { isLoading = false }
            
            do {
                try await CloudBaseService.shared.updateApplicationStatus(id: application.id, status: .cancelled)
                
                if let index = applications.firstIndex(where: { $0.id == application.id }) {
                    applications[index].status = .cancelled
                    applications[index].updatedAt = Date()
                }
            } catch {
                errorMessage = "操作失败: \(error.localizedDescription)"
            }
        }
    }
    
    // MARK: - 登录/登出
    
    func logout() {
        AuthService.shared.logout()
        user = nil
        applications.removeAll()
    }
}
