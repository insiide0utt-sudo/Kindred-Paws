//
//  PetDetailView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct PetDetailView: View {
    let pet: Pet
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = UserProfileViewModel()
    @State private var showApplicationForm = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // 图片轮播
                    TabView {
                        ForEach(Array(pet.images.enumerated()), id: \.offset) { _, imageURL in
                            AsyncImageWithPlaceholder(url: URL(string: imageURL))
                                .scaledToFill()
                                .frame(height: 300)
                                .clipped()
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .always))
                    .frame(height: 300)
                    .indexViewStyle(.page(backgroundDisplayMode: .always))
                    
                    VStack(alignment: .leading, spacing: 20) {
                        // 基本信息
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(pet.name)
                                        .font(AppTypography.heading)
                                        .foregroundColor(AppColors.textPrimary)
                                    
                                    Text(pet.breed)
                                        .font(AppTypography.subheading)
                                        .foregroundColor(AppColors.textSecondary)
                                }
                                
                                Spacer()
                                
                                HStack(spacing: 8) {
                                    TagChip(text: "\(pet.age)月")
                                    TagChip(text: pet.gender.displayName)
                                }
                            }
                            
                            HStack(spacing: 16) {
                                HStack(spacing: 6) {
                                    Image(systemName: "location.fill")
                                        .foregroundColor(AppColors.textTertiary)
                                    Text(pet.location)
                                        .font(AppTypography.body)
                                        .foregroundColor(AppColors.textSecondary)
                                }
                                
                                Spacer()
                                
                                HStack(spacing: 6) {
                                    Image(systemName: "calendar")
                                        .foregroundColor(AppColors.textTertiary)
                                    Text("发布于\(pet.createdAt.formattedDate())")
                                        .font(AppTypography.caption)
                                        .foregroundColor(AppColors.textTertiary)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        // 特征标签
                        if !pet.tags.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("性格特征")
                                    .font(AppTypography.subheading)
                                    .foregroundColor(AppColors.textPrimary)
                                
                                FlowLayout(spacing: 8) {
                                    ForEach(pet.tags, id: \.self) { tag in
                                        Text(tag)
                                            .font(AppTypography.body)
                                            .foregroundColor(AppColors.primary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(AppColors.primary.opacity(0.1))
                                            .cornerRadius(8)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // 描述
                        VStack(alignment: .leading, spacing: 8) {
                            Text("关于\(pet.name)")
                                .font(AppTypography.subheading)
                                .foregroundColor(AppColors.textPrimary)
                            
                            Text(pet.description)
                                .font(AppTypography.body)
                                .foregroundColor(AppColors.textSecondary)
                                .lineSpacing(4)
                        }
                        .padding(.horizontal, 20)
                        
                        // 健康状况
                        VStack(alignment: .leading, spacing: 8) {
                            Text("健康状况")
                                .font(AppTypography.subheading)
                                .foregroundColor(AppColors.textPrimary)
                            
                            Text(pet.healthStatus)
                                .font(AppTypography.body)
                                .foregroundColor(AppColors.textSecondary)
                        }
                        .padding(.horizontal, 20)
                        
                        // 领养要求
                        if !pet.adoptionRequirements.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("领养要求")
                                    .font(AppTypography.subheading)
                                    .foregroundColor(AppColors.textPrimary)
                                
                                ForEach(Array(pet.adoptionRequirements.enumerated()), id: \.offset) { _, requirement in
                                    HStack(alignment: .top, spacing: 8) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(AppColors.success)
                                            .font(AppTypography.body)
                                        
                                        Text(requirement)
                                            .font(AppTypography.body)
                                            .foregroundColor(AppColors.textSecondary)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // 底部间距
                        Color.clear.frame(height: 100)
                    }
                }
            }
            .background(AppColors.backgroundPrimary)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(AppColors.textPrimary)
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    Text("宠物详情")
                        .font(.headline)
                        .foregroundColor(AppColors.textPrimary)
                }
            }
            .overlay(alignment: .bottom) {
                if pet.isAvailable {
                    Button(action: {
                        if AuthService.shared.isLoggedIn {
                            showApplicationForm = true
                        } else {
                            viewModel.showLogin = true
                        }
                    }) {
                        Text("申请领养")
                            .font(AppTypography.body)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(AppColors.primary)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                    .background(AppColors.backgroundPrimary)
                } else {
                    Text("已被领养")
                        .font(AppTypography.body)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(AppColors.textTertiary)
                }
            }
            .sheet(isPresented: $showApplicationForm) {
                ApplicationFormView(pet: pet)
            }
            .sheet(isPresented: $viewModel.showLogin) {
                LoginView()
            }
        }
    }
}

struct TagChip: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(AppTypography.caption)
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(AppColors.primaryDark)
            .cornerRadius(6)
    }
}

// 流式布局
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        let height = rows.reduce(0) { $0 + $1.height + spacing } - spacing
        return CGSize(width: proposal.width ?? 0, height: height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            for item in row.items {
                item.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
                x += item.dimensions(in: .unspecified).width + spacing
            }
            y += row.height + spacing
        }
    }
    
    struct Row {
        var items: [LayoutSubview]
        var height: CGFloat
    }
    
    func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var currentRowItems: [LayoutSubview] = []
        var currentX: CGFloat = 0
        var currentRowHeight: CGFloat = 0
        let maxWidth = proposal.width ?? 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            
            if currentX + size.width > maxWidth && !currentRowItems.isEmpty {
                rows.append(Row(items: currentRowItems, height: currentRowHeight))
                currentRowItems = []
                currentX = 0
                currentRowHeight = 0
            }
            
            currentRowItems.append(subview)
            currentX += size.width + spacing
            currentRowHeight = max(currentRowHeight, size.height)
        }
        
        if !currentRowItems.isEmpty {
            rows.append(Row(items: currentRowItems, height: currentRowHeight))
        }
        
        return rows
    }
}

#Preview {
    PetDetailView(pet: Pet.mockData[0])
}
