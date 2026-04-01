//
//  StatsSection.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct StatItem: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let value: String
    let color: Color
    let trend: String?
}

struct StatsSection: View {
    let stats: [StatItem] = [
        StatItem(
            icon: "heart.fill",
            title: "已领养",
            value: "1,234",
            color: Color(hex: "#FF6B6B"),
            trend: "+12%"
        ),
        StatItem(
            icon: "house.fill",
            title: "救助站",
            value: "56",
            color: Color(hex: "#00B894"),
            trend: "+3"
        ),
        StatItem(
            icon: "pawprint.fill",
            title: "在线宠物",
            value: "890",
            color: Color(hex: "#FF9F43"),
            trend: "+28"
        )
    ]
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("平台数据")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
                Spacer()
            }
            .padding(.horizontal, 16)
            
            HStack(spacing: 12) {
                ForEach(stats) { stat in
                    StatsCard(stat: stat)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.bottom, 24)
    }
}

struct StatsCard: View {
    let stat: StatItem
    @State private var isPressed = false
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(stat.color.opacity(0.15))
                    .frame(width: 48, height: 48)
                
                Image(systemName: stat.icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(stat.color)
            }
            
            VStack(spacing: 4) {
                Text(stat.value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(AppColors.textPrimary)
                
                Text(stat.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(AppColors.textSecondary)
                
                if let trend = stat.trend {
                    HStack(spacing: 2) {
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 10, weight: .semibold))
                        Text(trend)
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundColor(stat.color)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(AppColors.backgroundSecondary)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.3), value: isPressed)
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isPressed = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isPressed = false
                }
            }
        }
    }
}

#Preview {
    StatsSection()
        .background(AppColors.backgroundPrimary)
}
