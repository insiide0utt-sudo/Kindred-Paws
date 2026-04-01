//
//  LocationHeaderView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct LocationHeaderView: View {
    @ObservedObject private var locationService = LocationService.shared
    @ObservedObject private var authService = AuthService.shared
    @State private var showProfile = false
    
    var body: some View {
        HStack(spacing: 16) {
            // 左侧位置信息
            Button(action: {
                // TODO: 点击位置可以查看附近宠物
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "location.fill")
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.primary)
                    
                    Text(locationService.isLoading ? "定位中..." : locationService.getCityName())
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(AppColors.textPrimary)
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(AppColors.textTertiary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(AppColors.backgroundSecondary)
                .cornerRadius(20)
                .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 1)
            }
            
            Spacer()
            
            // 右侧用户头像
            Button(action: {
                showProfile = true
            }) {
                ZStack(alignment: .bottomTrailing) {
                    // 头像
                    AsyncImage(url: URL(string: authService.currentUser?.avatar ?? "")) { phase in
                        switch phase {
                        case .empty, .failure:
                            Circle()
                                .fill(AppColors.backgroundTertiary)
                                .frame(width: 44, height: 44)
                                .overlay(
                                    Image(systemName: "person.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(AppColors.textSecondary)
                                )
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 44, height: 44)
                                .clipShape(Circle())
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2.5)
                    )
                    
                    // 在线状态指示点
                    Circle()
                        .fill(Color(hex: "#00B894"))
                        .frame(width: 14, height: 14)
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: 2)
                        )
                        .offset(x: 2, y: 2)
                }
                .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
            }
            .sheet(isPresented: $showProfile) {
                ProfileView()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 16)
        .background(AppColors.backgroundPrimary)
        .onAppear {
            if locationService.currentLocation == nil {
                locationService.requestLocation()
            }
        }
    }
}

#Preview {
    LocationHeaderView()
        .background(AppColors.backgroundPrimary)
        .frame(height: 100)
}
