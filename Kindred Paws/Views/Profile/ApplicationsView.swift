//
//  ApplicationsView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct ApplicationsView: View {
    @StateObject private var viewModel = UserProfileViewModel()
    @State private var selectedTab = 0
    
    var tabs = ["进行中", "已完成"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.backgroundPrimary
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Tab
                    HStack(spacing: 0) {
                        ForEach(0..<tabs.count, id: \.self) { index in
                            Button(action: {
                                selectedTab = index
                            }) {
                                Text(tabs[index])
                                    .font(AppTypography.body)
                                    .foregroundColor(selectedTab == index ? AppColors.primary : AppColors.textSecondary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .overlay(
                                        Rectangle()
                                            .fill(AppColors.primary)
                                            .frame(height: 2)
                                            .opacity(selectedTab == index ? 1 : 0),
                                        alignment: .bottom
                                    )
                            }
                        }
                    }
                    .background(AppColors.backgroundSecondary)
                    
                    // 内容
                    if viewModel.isLoading && viewModel.applications.isEmpty {
                        Spacer()
                        LoadingView(message: "加载中...")
                    } else if filteredApplications.isEmpty {
                        EmptyStateView(
                            imageSystemName: "doc.text.fill",
                            title: "暂无申请",
                            message: selectedTab == 0 ? "您还没有进行中的申请" : "您还没有已完成的申请"
                        )
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(filteredApplications) { application in
                                    ApplicationCard(application: application, viewModel: viewModel)
                                }
                            }
                            .padding(16)
                        }
                    }
                }
            }
            .navigationTitle("我的申请")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                viewModel.loadApplications()
            }
        }
    }
    
    var filteredApplications: [AdoptionApplication] {
        switch selectedTab {
        case 0:
            return viewModel.applications.filter { app in
                app.status == .pending || app.status == .approved
            }
        case 1:
            return viewModel.applications.filter { app in
                app.status == .completed || app.status == .rejected || app.status == .cancelled
            }
        default:
            return viewModel.applications
        }
    }
}

struct ApplicationCard: View {
    let application: AdoptionApplication
    @ObservedObject var viewModel: UserProfileViewModel
    @State private var showDetail = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 头部
            HStack(spacing: 12) {
                Image(systemName: "pawprint.fill")
                    .font(.title3)
                    .foregroundColor(AppColors.primary)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("申请领养 \(application.petName)")
                        .font(AppTypography.subheading)
                        .foregroundColor(AppColors.textPrimary)
                    
                    Text("申请于 \(application.createdAt.formattedDate())")
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.textTertiary)
                }
                
                Spacer()
                
                // 状态标签
                Text(application.status.displayName)
                    .font(AppTypography.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(hex: application.status.color).opacity(0.1))
                    .foregroundColor(Color(hex: application.status.color))
                    .cornerRadius(6)
            }
            
            Divider()
            
            // 申请信息
            VStack(alignment: .leading, spacing: 8) {
                InfoRow(label: "居住环境", value: application.livingCondition)
                InfoRow(label: "养宠经验", value: application.experience)
                InfoRow(label: "领养理由", value: application.reason, isMultiLine: true)
            }
            
            // 审核备注
            if let note = application.reviewerNote {
                VStack(alignment: .leading, spacing: 4) {
                    Text("审核备注")
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.textTertiary)
                    
                    Text(note)
                        .font(AppTypography.body)
                        .foregroundColor(AppColors.textSecondary)
                        .padding(8)
                        .background(AppColors.backgroundTertiary)
                        .cornerRadius(8)
                }
            }
            
            // 操作按钮
            if application.status == .pending {
                HStack(spacing: 12) {
                    Button(action: {
                        viewModel.cancelApplication(application)
                    }) {
                        Text("取消申请")
                            .font(AppTypography.body)
                            .foregroundColor(AppColors.accent)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(AppColors.accent.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
            }
        }
        .padding(16)
        .background(AppColors.backgroundSecondary)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 4)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    var isMultiLine: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(AppTypography.caption)
                .foregroundColor(AppColors.textTertiary)
            
            Text(value)
                .font(AppTypography.body)
                .foregroundColor(AppColors.textSecondary)
                .lineLimit(isMultiLine ? nil : 1)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// 设置页面
struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("enableNotifications") private var enableNotifications = true
    @AppStorage("enableDailyRecommendation") private var enableDailyRecommendation = true
    
    var body: some View {
        NavigationStack {
            Form {
                Section("通知设置") {
                    Toggle("推送通知", isOn: $enableNotifications)
                        .onChange(of: enableNotifications) { newValue in
                            if newValue {
                                NotificationService.shared.requestAuthorization { _ in }
                            }
                        }
                    
                    Toggle("每日推荐", isOn: $enableDailyRecommendation)
                        .onChange(of: enableDailyRecommendation) { newValue in
                            if newValue {
                                NotificationService.shared.scheduleDailyRecommendation(petCount: 5)
                            }
                        }
                }
                
                Section("隐私设置") {
                    NavigationLink(destination: EmptyView()) {
                        Text("隐私政策")
                    }
                    
                    NavigationLink(destination: EmptyView()) {
                        Text("用户协议")
                    }
                }
                
                Section("关于") {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(AppColors.textTertiary)
                    }
                    
                    NavigationLink(destination: EmptyView()) {
                        Text("关于我们")
                    }
                    
                    NavigationLink(destination: EmptyView()) {
                        Text("帮助与反馈")
                    }
                }
                
                Section {
                    Button(action: {
                        clearCache()
                    }) {
                        Text("清除缓存")
                            .foregroundColor(AppColors.textPrimary)
                    }
                }
            }
            .background(AppColors.backgroundPrimary)
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    func clearCache() {
        // TODO: 实现清除缓存功能
        print("清除缓存")
    }
}

#Preview {
    ApplicationsView()
}
