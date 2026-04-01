//
//  AdoptionApplication.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation

struct AdoptionApplication: Identifiable, Codable {
    var id: String
    var petId: String
    var userId: String
    var userName: String
    var userPhone: String
    var livingCondition: String
    var experience: String
    var reason: String
    var status: ApplicationStatus
    var createdAt: Date
    var updatedAt: Date
    var reviewedAt: Date?
    var reviewerNote: String?
    var petName: String  // 冗余字段,方便展示
}

enum ApplicationStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case approved = "approved"
    case rejected = "rejected"
    case completed = "completed"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending: return "待审核"
        case .approved: return "审核通过"
        case .rejected: return "审核拒绝"
        case .completed: return "已领养"
        case .cancelled: return "已取消"
        }
    }
    
    var color: String {
        switch self {
        case .pending: return "#FDCB6E"
        case .approved: return "#00B894"
        case .rejected: return "#FF7675"
        case .completed: return "#74B9FF"
        case .cancelled: return "#B2BEC3"
        }
    }
}
