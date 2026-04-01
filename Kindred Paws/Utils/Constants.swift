//
//  Constants.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct AppConstants {
    // CloudBase 配置
    static let cloudBaseEnvId = "your-env-id"  // 需要替换为实际环境ID
    static let cloudBaseRegion = "ap-shanghai"
    
    // 集合名称
    struct Collections {
        static let pets = "pets"
        static let users = "users"
        static let applications = "applications"
        static let journal = "journal"
        static let favorites = "favorites"
    }
    
    // 存储路径
    struct StoragePaths {
        static let petImages = "pets/images"
        static let userAvatars = "users/avatars"
        static let journalImages = "journal/images"
    }
    
    // 分页配置
    static let defaultPageSize = 20
    
    // AI匹配配置
    static let minMatchScore = 50.0
    static let dailyRecommendCount = 5
}

// 颜色主题
struct AppColors {
    static let primary = Color(hex: "#FF9F43")
    static let primaryDark = Color(hex: "#FF8C42")
    static let accent = Color(hex: "#FF6B6B")
    
    static let backgroundPrimary = Color(hex: "#FFF9F5")
    static let backgroundSecondary = Color(hex: "#FFFFFF")
    static let backgroundTertiary = Color(hex: "#F5F5F7")
    
    static let textPrimary = Color(hex: "#2D3436")
    static let textSecondary = Color(hex: "#636E72")
    static let textTertiary = Color(hex: "#B2BEC3")
    
    static let success = Color(hex: "#00B894")
    static let warning = Color(hex: "#FF7675")
    static let info = Color(hex: "#FDCB6E")
    static let highlight = Color(hex: "#74B9FF")
}

// 字体样式
struct AppTypography {
    static let heading = Font.system(size: 28, weight: .semibold)
    static let subheading = Font.system(size: 20, weight: .medium)
    static let body = Font.system(size: 16, weight: .regular)
    static let caption = Font.system(size: 14, weight: .regular)
    static let small = Font.system(size: 12, weight: .regular)
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
