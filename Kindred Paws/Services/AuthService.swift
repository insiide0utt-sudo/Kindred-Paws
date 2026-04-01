//
//  AuthService.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation

@MainActor
class AuthService: ObservableObject {
    static let shared = AuthService()
    
    @Published var isLoggedIn = false
    @Published var currentUser: User?
    @Published var isLoading = false
    
    private init() {
        // 检查本地存储的登录状态
        checkLoginStatus()
    }
    
    // MARK: - 登录
    
    /// 手机号验证码登录
    func loginWithPhone(phone: String, code: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        // TODO: 集成CloudBase认证服务
        // 暂时模拟登录成功
        try await Task.sleep(nanoseconds: 1_000_000_000) // 模拟网络延迟
        
        currentUser = User.mockData
        isLoggedIn = true
        saveLoginStatus()
    }
    
    /// 匿名登录
    func anonymousLogin() async throws {
        isLoading = true
        defer { isLoading = false }
        
        // TODO: 集成CloudBase匿名登录
        try await Task.sleep(nanoseconds: 500_000_000)
        
        currentUser = User.mockData
        isLoggedIn = true
        saveLoginStatus()
    }
    
    // MARK: - 注册
    
    /// 手机号注册
    func registerWithPhone(phone: String, code: String, nickname: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        // TODO: 集成CloudBase注册服务
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        currentUser = User.mockData
        isLoggedIn = true
        saveLoginStatus()
    }
    
    // MARK: - 登出
    
    func logout() {
        currentUser = nil
        isLoggedIn = false
        clearLoginStatus()
        
        // TODO: 调用CloudBase登出API
    }
    
    // MARK: - 用户信息管理
    
    /// 更新用户信息
    func updateUserInfo(_ updates: [String: Any]) async throws {
        guard var user = currentUser else {
            throw NSError(domain: "AuthService", code: 401, userInfo: [NSLocalizedDescriptionKey: "未登录"])
        }
        
        // TODO: 调用CloudBase更新API
        
        if let nickname = updates["nickname"] as? String {
            user.nickname = nickname
        }
        if let bio = updates["bio"] as? String {
            user.bio = bio
        }
        if let location = updates["location"] as? String {
            user.location = location
        }
        if let avatar = updates["avatar"] as? String {
            user.avatar = avatar
        }
        
        user.updatedAt = Date()
        currentUser = user
    }
    
    // MARK: - 持久化
    
    private func saveLoginStatus() {
        UserDefaults.standard.set(isLoggedIn, forKey: "isLoggedIn")
        if let user = currentUser {
            if let data = try? JSONEncoder().encode(user) {
                UserDefaults.standard.set(data, forKey: "currentUser")
            }
        }
    }
    
    private func checkLoginStatus() {
        isLoggedIn = UserDefaults.standard.bool(forKey: "isLoggedIn")
        if let data = UserDefaults.standard.data(forKey: "currentUser"),
           let user = try? JSONDecoder().decode(User.self, from: data) {
            currentUser = user
        }
    }
    
    private func clearLoginStatus() {
        UserDefaults.standard.removeObject(forKey: "isLoggedIn")
        UserDefaults.standard.removeObject(forKey: "currentUser")
    }
}
