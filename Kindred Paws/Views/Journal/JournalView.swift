//
//  JournalView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct JournalView: View {
    @StateObject private var viewModel = JournalViewModel()
    @State private var showAddEntry = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 背景
                AppColors.backgroundPrimary
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 统计卡片
                    HStack(spacing: 12) {
                        StatCard(
                            icon: "book.fill",
                            title: "日志",
                            value: "\(viewModel.stats.totalEntries)"
                        )
                        
                        StatCard(
                            icon: "heart.fill",
                            title: "获赞",
                            value: "\(viewModel.stats.totalLikes)"
                        )
                        
                        StatCard(
                            icon: "person.2.fill",
                            title: "关注",
                            value: "\(viewModel.stats.following)"
                        )
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                    
                    // 日志列表
                    if viewModel.isLoading && viewModel.entries.isEmpty {
                        Spacer()
                        LoadingView(message: "加载中...")
                    } else if viewModel.entries.isEmpty {
                        EmptyStateView(
                            imageSystemName: "book.closed",
                            title: "暂无日志",
                            message: "记录下你和宠物的美好时光吧",
                            action: {
                                showAddEntry = true
                            },
                            actionTitle: "添加日志"
                        )
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 20) {
                                ForEach(viewModel.entries) { entry in
                                    JournalEntryCard(entry: entry, viewModel: viewModel)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 80)
                        }
                        .refreshable {
                            viewModel.refreshEntries()
                        }
                    }
                }
                
                // 添加按钮
                VStack {
                    Spacer()
                    
                    HStack {
                        Spacer()
                        
                        Button(action: {
                            showAddEntry = true
                        }) {
                            Image(systemName: "plus")
                                .font(.title)
                                .foregroundColor(.white)
                                .frame(width: 56, height: 56)
                                .background(AppColors.primary)
                                .clipShape(Circle())
                                .shadow(color: AppColors.primary.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .padding(20)
                    }
                }
            }
            .navigationTitle("爪爪日志")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showAddEntry) {
                AddEntryView()
            }
        }
    }
}

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(AppColors.primary)
            
            VStack(spacing: 2) {
                Text(value)
                    .font(.headline)
                    .foregroundColor(AppColors.textPrimary)
                
                Text(title)
                    .font(AppTypography.caption)
                    .foregroundColor(AppColors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(AppColors.backgroundSecondary)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4)
    }
}

struct JournalEntryCard: View {
    let entry: JournalEntry
    @ObservedObject var viewModel: JournalViewModel
    @State private var showComments = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 用户信息
            HStack(spacing: 12) {
                AsyncImageWithPlaceholder(url: URL(string: entry.petImage ?? ""))
                    .frame(width: 44, height: 44)
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.petName)
                        .font(AppTypography.subheading)
                        .foregroundColor(AppColors.textPrimary)
                    
                    Text(entry.createdAt.formattedDateTime())
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.textTertiary)
                }
                
                Spacer()
                
                if let location = entry.location {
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
            
            // 内容
            Text(entry.content)
                .font(AppTypography.body)
                .foregroundColor(AppColors.textPrimary)
                .lineSpacing(4)
            
            // 图片
            if !entry.images.isEmpty {
                if entry.images.count == 1 {
                    AsyncImageWithPlaceholder(url: URL(string: entry.images[0]))
                        .frame(height: 200)
                        .cornerRadius(12)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(entry.images, id: \.self) { imageURL in
                                AsyncImageWithPlaceholder(url: URL(string: imageURL))
                                    .frame(width: 200, height: 200)
                                    .cornerRadius(12)
                            }
                        }
                    }
                }
            }
            
            // 标签
            if !entry.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(entry.tags, id: \.self) { tag in
                            Text(tag)
                                .font(AppTypography.caption)
                                .foregroundColor(AppColors.primary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(AppColors.primary.opacity(0.1))
                                .cornerRadius(6)
                        }
                    }
                }
            }
            
            // 互动
            HStack(spacing: 24) {
                Button(action: {
                    viewModel.likeEntry(entryId: entry.id)
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "heart.fill")
                            .font(AppTypography.body)
                            .foregroundColor(AppColors.accent)
                        
                        Text("\(entry.likes)")
                            .font(AppTypography.body)
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                
                Button(action: {
                    showComments = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "bubble.right.fill")
                            .font(AppTypography.body)
                            .foregroundColor(AppColors.textTertiary)
                        
                        Text("\(entry.comments.count)")
                            .font(AppTypography.body)
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                
                Spacer()
                
                Button(action: {}) {
                    Image(systemName: "square.and.arrow.up")
                        .font(AppTypography.body)
                        .foregroundColor(AppColors.textTertiary)
                }
            }
        }
        .padding(16)
        .background(AppColors.backgroundSecondary)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        .sheet(isPresented: $showComments) {
            CommentSheet(entry: entry, viewModel: viewModel)
        }
    }
}

#Preview {
    JournalView()
}
