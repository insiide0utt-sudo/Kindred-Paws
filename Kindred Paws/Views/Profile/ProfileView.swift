//
//  ProfileView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel = UserProfileViewModel()
    @State private var showEditProfile = false
    @State private var showApplications = false
    @State private var showSettings = false
    @State private var showLogin = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 背景
                AppColors.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // 用户信息卡片
                        VStack(spacing: 16) {
                            // 头像
                            ZStack(alignment: .bottomTrailing) {
                                AsyncImageWithPlaceholder(url: URL(string: viewModel.user?.avatar ?? ""))
                                    .frame(width: 80, height: 80)
                                    .clipShape(Circle())
                                
                                Button(action: {
                                    // TODO: 添加头像上传功能
                                }) {
                                    Image(systemName: "camera.fill")
                                        .font(AppTypography.caption)
                                        .foregroundColor(.white)
                                        .padding(8)
                                        .background(AppColors.primary)
                                        .clipShape(Circle())
                                }
                            }
                            .padding(.top, 20)
                            
                            // 用户名和简介
                            VStack(spacing: 4) {
                                Text(viewModel.user?.nickname ?? "未登录")
                                    .font(AppTypography.heading)
                                    .foregroundColor(AppColors.textPrimary)
                                
                                if let bio = viewModel.user?.bio, !bio.isEmpty {
                                    Text(bio)
                                        .font(AppTypography.body)
                                        .foregroundColor(AppColors.textSecondary)
                                        .lineLimit(2)
                                }
                                
                                if let location = viewModel.user?.location {
                                    HStack(spacing: 4) {
                                        Image(systemName: "location.fill")
                                            .font(AppTypography.caption)
                                            .foregroundColor(AppColors.textTertiary)
                                        
                                        Text(location)
                                            .font(AppTypography.caption)
                                            .foregroundColor(AppColors.textTertiary)
                                    }
                                }
                            }
                            
                            // 操作按钮
                            if AuthService.shared.isLoggedIn {
                                HStack(spacing: 12) {
                                    Button(action: {
                                        showEditProfile = true
                                    }) {
                                        Text("编辑资料")
                                            .font(AppTypography.body)
                                            .foregroundColor(AppColors.textPrimary)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(AppColors.backgroundTertiary)
                                            .cornerRadius(12)
                                    }
                                    
                                    Button(action: {
                                        viewModel.logout()
                                    }) {
                                        Text("退出登录")
                                            .font(AppTypography.body)
                                            .foregroundColor(AppColors.accent)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(AppColors.accent.opacity(0.1))
                                            .cornerRadius(12)
                                    }
                                }
                            } else {
                                Button(action: {
                                    showLogin = true
                                }) {
                                    Text("立即登录")
                                        .font(AppTypography.body)
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(AppColors.primary)
                                        .cornerRadius(12)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // 功能入口
                        VStack(spacing: 0) {
                            MenuRow(
                                icon: "heart.fill",
                                title: "我的收藏",
                                badge: "0"
                            ) {
                                // TODO: 跳转到收藏页面
                            }
                            
                            Divider()
                                .padding(.leading, 52)
                            
                            MenuRow(
                                icon: "doc.text.fill",
                                title: "领养申请",
                                badge: "\(viewModel.applications.count)"
                            ) {
                                showApplications = true
                            }
                            
                            Divider()
                                .padding(.leading, 52)
                            
                            MenuRow(
                                icon: "bell.fill",
                                title: "消息通知",
                                badge: "0"
                            ) {
                                // TODO: 跳转到通知页面
                            }
                            
                            Divider()
                                .padding(.leading, 52)
                            
                            MenuRow(
                                icon: "gearshape.fill",
                                title: "设置",
                                badge: nil
                            ) {
                                showSettings = true
                            }
                        }
                        .background(AppColors.backgroundSecondary)
                        .cornerRadius(16)
                        .padding(.horizontal, 20)
                        
                        // 关于
                        VStack(spacing: 0) {
                            MenuRow(
                                icon: "info.circle.fill",
                                title: "关于我们",
                                badge: nil
                            ) {
                                // TODO: 显示关于信息
                            }
                            
                            Divider()
                                .padding(.leading, 52)
                            
                            MenuRow(
                                icon: "questionmark.circle.fill",
                                title: "帮助与反馈",
                                badge: nil
                            ) {
                                // TODO: 跳转到帮助页面
                            }
                        }
                        .background(AppColors.backgroundSecondary)
                        .cornerRadius(16)
                        .padding(.horizontal, 20)
                        
                        // 版本信息
                        Text("Kindred Paws v1.0.0")
                            .font(AppTypography.caption)
                            .foregroundColor(AppColors.textTertiary)
                            .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("个人中心")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showEditProfile) {
                if let user = viewModel.user {
                    EditProfileView(user: user, viewModel: viewModel)
                }
            }
            .sheet(isPresented: $showApplications) {
                ApplicationsView()
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showLogin) {
                LoginView()
            }
            .onAppear {
                viewModel.loadUserData()
            }
        }
    }
}

struct MenuRow: View {
    let icon: String
    let title: String
    let badge: String?
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(AppColors.primary)
                    .frame(width: 32)
                
                Text(title)
                    .font(AppTypography.body)
                    .foregroundColor(AppColors.textPrimary)
                
                Spacer()
                
                if let badge = badge, badge != "0" {
                    Text(badge)
                        .font(AppTypography.caption)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppColors.accent)
                        .clipShape(Capsule())
                }
                
                Image(systemName: "chevron.right")
                    .font(AppTypography.caption)
                    .foregroundColor(AppColors.textTertiary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
    }
}

#Preview {
    ProfileView()
}
