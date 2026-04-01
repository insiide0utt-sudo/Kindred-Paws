//
//  JournalViewModel.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation
import UIKit

@MainActor
class JournalViewModel: ObservableObject {
    @Published var entries: [JournalEntry] = []
    @Published var userEntries: [JournalEntry] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showAddEntry = false
    
    var stats: JournalStats {
        JournalStats(
            totalEntries: userEntries.count,
            totalLikes: userEntries.reduce(0) { $0 + $1.likes },
            totalComments: userEntries.reduce(0) { $0 + $1.comments.count },
            following: 0 // TODO: 实现关注功能
        )
    }
    
    init() {
        loadEntries()
    }
    
    // MARK: - 数据加载
    
    func loadEntries() {
        Task {
            await fetchEntries()
        }
    }
    
    func refreshEntries() {
        entries.removeAll()
        loadEntries()
    }
    
    private func fetchEntries() async {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        do {
            entries = try await CloudBaseService.shared.fetchJournalEntries()
            
            if let userId = AuthService.shared.currentUser?.id {
                userEntries = entries.filter { $0.userId == userId }
            }
        } catch {
            errorMessage = "加载失败: \(error.localizedDescription)"
        }
    }
    
    func loadUserEntries() {
        Task {
            guard let userId = AuthService.shared.currentUser?.id else { return }
            
            isLoading = true
            defer { isLoading = false }
            
            do {
                userEntries = try await CloudBaseService.shared.fetchUserJournalEntries(userId: userId)
            } catch {
                errorMessage = "加载失败: \(error.localizedDescription)"
            }
        }
    }
    
    // MARK: - 添加日志
    
    func addEntry(content: String, images: [URL?], location: String?, petId: String, petName: String) {
        Task {
            isLoading = true
            defer { isLoading = false }
            
            guard let userId = AuthService.shared.currentUser?.id else {
                errorMessage = "请先登录"
                return
            }
            
            do {
                // 上传图片
                var imageURLs: [String] = []
                for url in images.compactMap({ $0 }) {
                    if let image = UIImage(contentsOfFile: url.path) {
                        let uploadedURL = try await StorageService.shared.uploadJournalImages([image], userId: userId, entryId: UUID().uuidString)
                        imageURLs.append(contentsOf: uploadedURL)
                    }
                }
                
                let entry = JournalEntry(
                    id: UUID().uuidString,
                    userId: userId,
                    petId: petId,
                    petName: petName,
                    petImage: nil,
                    content: content,
                    images: imageURLs,
                    location: location,
                    createdAt: Date(),
                    likes: 0,
                    comments: [],
                    tags: [] // TODO: 从内容提取标签
                )
                
                try await CloudBaseService.shared.addJournalEntry(entry)
                entries.insert(entry, at: 0)
                userEntries.insert(entry, at: 0)
            } catch {
                errorMessage = "发布失败: \(error.localizedDescription)"
            }
        }
    }
    
    // MARK: - 互动
    
    func likeEntry(entryId: String) {
        Task {
            guard let userId = AuthService.shared.currentUser?.id else { return }
            
            do {
                try await CloudBaseService.shared.likeJournalEntry(entryId: entryId, userId: userId)
                
                if let index = entries.firstIndex(where: { $0.id == entryId }) {
                    entries[index].likes += 1
                }
                if let index = userEntries.firstIndex(where: { $0.id == entryId }) {
                    userEntries[index].likes += 1
                }
            } catch {
                errorMessage = "操作失败: \(error.localizedDescription)"
            }
        }
    }
    
    func addComment(content: String, to entryId: String) {
        Task {
            guard let userId = AuthService.shared.currentUser?.id,
                  let user = AuthService.shared.currentUser else { return }
            
            let comment = JournalComment(
                id: UUID().uuidString,
                userId: userId,
                userName: user.nickname,
                userAvatar: user.avatar,
                content: content,
                createdAt: Date()
            )
            
            do {
                try await CloudBaseService.shared.addComment(comment, to: entryId)
                
                if let index = entries.firstIndex(where: { $0.id == entryId }) {
                    entries[index].comments.append(comment)
                }
                if let index = userEntries.firstIndex(where: { $0.id == entryId }) {
                    userEntries[index].comments.append(comment)
                }
            } catch {
                errorMessage = "评论失败: \(error.localizedDescription)"
            }
        }
    }
}
