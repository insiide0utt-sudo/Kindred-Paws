//
//  MatchingView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct MatchingView: View {
    @StateObject private var viewModel = MatchViewModel()
    @State private var showPreferences = false
    @State private var dragOffset: CGFloat = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 背景
                AppColors.backgroundPrimary
                    .ignoresSafeArea()
                
                VStack {
                    // 顶部
                    HStack {
                        Text("缘分匹配")
                            .font(AppTypography.heading)
                            .foregroundColor(AppColors.textPrimary)

                        Spacer()

                        Button(action: {
                            showPreferences = true
                        }) {
                            Image(systemName: "slider.horizontal.3")
                                .font(.title3)
                                .foregroundColor(AppColors.textPrimary)
                                .padding(8)
                                .background(AppColors.backgroundSecondary)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 50)
                    
                    // 卡片区域
                    if viewModel.isLoading && viewModel.matchedPets.isEmpty {
                        Spacer()
                        LoadingView(message: "正在为您匹配...")
                    } else if !viewModel.hasMoreCards {
                        VStack(spacing: 20) {
                            Spacer()
                            
                            EmptyStateView(
                                imageSystemName: "heart.slash",
                                title: "今日推荐已看完",
                                message: "稍后再来看看吧,我们会持续为您推荐",
                                action: {
                                    viewModel.reset()
                                    viewModel.refreshMatches()
                                },
                                actionTitle: "重新匹配"
                            )
                            
                            Spacer()
                        }
                    } else if let current = viewModel.currentPet {
                        VStack(spacing: 20) {
                            Spacer()
                            
                            // 匹配卡片
                            MatchCardView(matchedPet: current, offset: dragOffset)
                                .offset(x: dragOffset)
                                .rotationEffect(.degrees(dragOffset / 20))
                                .gesture(
                                    DragGesture()
                                        .onChanged { value in
                                            dragOffset = value.translation.width
                                        }
                                        .onEnded { value in
                                            withAnimation(.spring()) {
                                                if value.translation.width > 100 {
                                                    // 右滑 - 喜欢
                                                    viewModel.likeCurrentPet()
                                                } else if value.translation.width < -100 {
                                                    // 左滑 - 跳过
                                                    viewModel.dislikeCurrentPet()
                                                }
                                                dragOffset = 0
                                            }
                                        }
                                )
                            
                            // 操作按钮
                            HStack(spacing: 40) {
                                ActionButton(
                                    icon: "xmark",
                                    color: AppColors.textTertiary,
                                    action: {
                                        withAnimation(.spring()) {
                                            dragOffset = -200
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                            viewModel.dislikeCurrentPet()
                                            dragOffset = 0
                                        }
                                    }
                                )
                                
                                ActionButton(
                                    icon: "heart.fill",
                                    color: AppColors.accent,
                                    action: {
                                        withAnimation(.spring()) {
                                            dragOffset = 200
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                            viewModel.likeCurrentPet()
                                            dragOffset = 0
                                        }
                                    }
                                )
                            }
                            .padding(.top, 20)
                            
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                    } else {
                        EmptyStateView(
                            imageSystemName: "pawprint.fill",
                            title: "暂无匹配",
                            message: "设置您的偏好,我们会为您推荐合适的宠物",
                            action: {
                                showPreferences = true
                            },
                            actionTitle: "设置偏好"
                        )
                    }
                }
            }
            .sheet(isPresented: $showPreferences) {
                PreferenceView(preference: $viewModel.preference) { preference in
                    viewModel.updatePreference(preference)
                    showPreferences = false
                }
            }
        }
    }
}

struct MatchCardView: View {
    let matchedPet: MatchedPet
    let offset: CGFloat
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 图片
            AsyncImageWithPlaceholder(url: URL(string: matchedPet.pet.images.first ?? ""))
                .frame(height: 400)
                .clipped()
                .overlay(
                    // 匹配度
                    VStack {
                        HStack {
                            Spacer()

                            MatchScoreView(score: matchedPet.matchScore)
                                .padding(16)
                        }

                        Spacer()
                    }
                )

            // 信息
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(matchedPet.pet.name)
                            .font(AppTypography.heading)
                            .foregroundColor(AppColors.textPrimary)

                        Text(matchedPet.pet.breed)
                            .font(AppTypography.subheading)
                            .foregroundColor(AppColors.textSecondary)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("\(matchedPet.pet.age)月")
                            .font(AppTypography.body)
                            .foregroundColor(AppColors.textSecondary)

                        Text(matchedPet.pet.gender.displayName)
                            .font(AppTypography.body)
                            .foregroundColor(AppColors.textSecondary)
                    }
                }

                // 匹配理由
                VStack(alignment: .leading, spacing: 8) {
                    Text("推荐理由")
                        .font(AppTypography.subheading)
                        .foregroundColor(AppColors.textPrimary)

                    ForEach(matchedPet.reasons.prefix(3), id: \.self) { reason in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(AppColors.success)
                                .font(AppTypography.caption)

                            Text(reason)
                                .font(AppTypography.body)
                                .foregroundColor(AppColors.textSecondary)
                                .lineLimit(2)
                        }
                    }
                }

                // 标签
                if !matchedPet.pet.tags.isEmpty {
                    HStack {
                        ForEach(matchedPet.pet.tags.prefix(3), id: \.self) { tag in
                            Text(tag)
                                .font(AppTypography.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(AppColors.primary.opacity(0.1))
                                .foregroundColor(AppColors.primary)
                                .cornerRadius(6)
                        }
                    }
                }

                // 位置
                HStack {
                    Image(systemName: "location.fill")
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.textTertiary)

                    Text(matchedPet.pet.location)
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.textTertiary)
                }
            }
            .padding(20)
            .frame(maxHeight: .infinity)
        }
        .frame(height: 580)
        .frame(maxWidth: .infinity)
        .background(AppColors.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 10)
    }
}

struct MatchScoreView: View {
    let score: Double
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(AppColors.backgroundSecondary.opacity(0.9), lineWidth: 12)
                .frame(width: 80, height: 80)
            
            Circle()
                .trim(from: 0, to: score / 100)
                .stroke(scoreColor, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .frame(width: 80, height: 80)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut, value: score)
            
            Text("\(Int(score))%")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(scoreColor)
        }
        .background(AppColors.backgroundSecondary.opacity(0.9))
        .clipShape(Circle())
    }
    
    var scoreColor: Color {
        if score >= 90 {
            return AppColors.success
        } else if score >= 75 {
            return AppColors.info
        } else if score >= 60 {
            return AppColors.highlight
        } else {
            return AppColors.textTertiary
        }
    }
}

struct ActionButton: View {
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(.white)
                .frame(width: 64, height: 64)
                .background(color)
                .clipShape(Circle())
                .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }
}

#Preview {
    MatchingView()
}
