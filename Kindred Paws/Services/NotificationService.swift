//
//  NotificationService.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation
import UserNotifications

class NotificationService {
    static let shared = NotificationService()
    
    private init() {}
    
    // MARK: - 本地通知
    
    /// 请求通知权限
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            completion(granted)
        }
    }
    
    /// 发送领养申请状态更新通知
    func sendApplicationStatusUpdate(applicationId: String, status: ApplicationStatus, petName: String) {
        let content = UNMutableNotificationContent()
        content.title = "申请状态更新"
        content.body = "您的领养申请(\(petName))状态已更新为:\(status.displayName)"
        content.sound = .default
        content.badge = 1
        
        let request = UNNotificationRequest(
            identifier: "application-\(applicationId)",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    /// 发送每日推荐通知
    func scheduleDailyRecommendation(petCount: Int) {
        let content = UNMutableNotificationContent()
        content.title = "今日推荐"
        content.body = "为您找到了\(petCount)只匹配的宠物,快来看看吧!"
        content.sound = .default
        content.badge = 1
        
        // 设置每天早上9点推送
        var dateComponents = DateComponents()
        dateComponents.hour = 9
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dateComponents,
            repeats: true
        )
        
        let request = UNNotificationRequest(
            identifier: "daily-recommendation",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    /// 发送新宠物上架通知
    func sendNewPetNotification(pet: Pet) {
        let content = UNMutableNotificationContent()
        content.title = "新宠物上架"
        content.body = "\(pet.name)正在等待爱心领养,快来看看吧!"
        content.sound = .default
        
        let request = UNNotificationRequest(
            identifier: "new-pet-\(pet.id)",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    /// 发送日志互动通知
    func sendJournalInteractionNotification(type: InteractionType, userName: String) {
        let content = UNMutableNotificationContent()
        
        switch type {
        case .like:
            content.title = "收到新点赞"
            content.body = "\(userName)赞了你的日志"
        case .comment:
            content.title = "收到新评论"
            content.body = "\(userName)评论了你的日志"
        }
        
        content.sound = .default
        content.badge = 1
        
        let request = UNNotificationRequest(
            identifier: "journal-\(UUID().uuidString)",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request)
    }
    
    /// 清除所有通知
    func clearAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }
    
    /// 清除指定通知
    func clearNotification(withIdentifier identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}

enum InteractionType {
    case like
    case comment
}
