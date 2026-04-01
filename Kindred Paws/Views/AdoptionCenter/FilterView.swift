//
//  FilterView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct FilterView: View {
    @Binding var filter: PetFilter
    let onApply: (PetFilter) -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 物种选择
                    FilterSection(title: "物种") {
                        HStack(spacing: 12) {
                            FilterOptionButton(
                                title: "全部",
                                isSelected: filter.species == nil
                            ) {
                                filter.species = nil
                            }
                            
                            ForEach(Species.allCases, id: \.self) { species in
                                FilterOptionButton(
                                    title: species.displayName,
                                    isSelected: filter.species == species
                                ) {
                                    filter.species = species
                                }
                            }
                        }
                    }
                    
                    // 性别选择
                    FilterSection(title: "性别") {
                        HStack(spacing: 12) {
                            FilterOptionButton(
                                title: "全部",
                                isSelected: filter.gender == nil
                            ) {
                                filter.gender = nil
                            }
                            
                            ForEach(Gender.allCases, id: \.self) { gender in
                                FilterOptionButton(
                                    title: gender.displayName,
                                    isSelected: filter.gender == gender
                                ) {
                                    filter.gender = gender
                                }
                            }
                        }
                    }
                    
                    // 年龄范围
                    FilterSection(title: "年龄(月)") {
                        VStack(spacing: 16) {
                            HStack {
                                Text("最小: \(filter.ageMin ?? 0) 月")
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColors.textSecondary)
                                Spacer()
                            }
                            
                            Slider(value: Binding(
                                get: { Double(filter.ageMin ?? 0) },
                                set: { filter.ageMin = Int($0) }
                            ), in: 0...120, step: 6)
                            
                            HStack {
                                Text("最大: \(filter.ageMax ?? 120) 月")
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColors.textSecondary)
                                Spacer()
                            }
                            
                            Slider(value: Binding(
                                get: { Double(filter.ageMax ?? 120) },
                                set: { filter.ageMax = Int($0) }
                            ), in: 0...120, step: 6)
                        }
                    }
                    
                    // 重置按钮
                    Button(action: {
                        filter = PetFilter()
                    }) {
                        Text("重置筛选")
                            .font(AppTypography.body)
                            .foregroundColor(AppColors.primary)
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
            }
            .background(AppColors.backgroundPrimary)
            .navigationTitle("筛选")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        onApply(filter)
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

struct FilterSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(AppTypography.subheading)
                .foregroundColor(AppColors.textPrimary)
            
            content
        }
    }
}

struct FilterOptionButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppTypography.body)
                .foregroundColor(isSelected ? .white : AppColors.textSecondary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(isSelected ? AppColors.primary : AppColors.backgroundTertiary)
                .cornerRadius(8)
        }
    }
}

// 领养申请表单
struct ApplicationFormView: View {
    let pet: Pet
    @State private var livingCondition = ""
    @State private var experience = ""
    @State private var reason = ""
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = UserProfileViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 宠物信息
                    VStack(spacing: 12) {
                        AsyncImageWithPlaceholder(url: URL(string: pet.images.first ?? ""))
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                        
                        Text("申请领养 \(pet.name)")
                            .font(AppTypography.heading)
                            .foregroundColor(AppColors.textPrimary)
                    }
                    .padding(.top, 20)
                    
                    // 表单
                    VStack(spacing: 20) {
                        FormField(
                            title: "居住环境",
                            placeholder: "请描述您的居住环境(如:两室一厅公寓...)",
                            text: $livingCondition
                        )
                        
                        FormField(
                            title: "养宠经验",
                            placeholder: "请描述您的养宠经验(如:有过养猫经验...)",
                            text: $experience
                        )
                        
                        FormField(
                            title: "领养理由",
                            placeholder: "请说明您想领养\(pet.name)的原因",
                            text: $reason,
                            isMultiLine: true
                        )
                    }
                    .padding(.horizontal, 20)
                    
                    // 提交按钮
                    Button(action: submitApplication) {
                        if isLoading {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("提交申请")
                                .font(AppTypography.body)
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(canSubmit ? AppColors.primary : AppColors.textTertiary)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .padding(.horizontal, 20)
                    .disabled(!canSubmit || isLoading)
                }
                .padding(.bottom, 20)
            }
            .background(AppColors.backgroundPrimary)
            .navigationTitle("领养申请")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
            .alert("提交失败", isPresented: $showError) {
                Button("确定", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    var canSubmit: Bool {
        !livingCondition.isEmptyOrWhitespace &&
        !experience.isEmptyOrWhitespace &&
        !reason.isEmptyOrWhitespace
    }
    
    func submitApplication() {
        viewModel.submitApplication(
            pet: pet,
            livingCondition: livingCondition,
            experience: experience,
            reason: reason
        )
        dismiss()
    }
}

struct FormField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var isMultiLine: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppTypography.subheading)
                .foregroundColor(AppColors.textPrimary)
            
            if isMultiLine {
                TextEditor(text: $text)
                    .font(AppTypography.body)
                    .foregroundColor(AppColors.textPrimary)
                    .padding(12)
                    .frame(minHeight: 100)
                    .background(AppColors.backgroundTertiary)
                    .cornerRadius(12)
                    .overlay(
                        Text(placeholder)
                            .font(AppTypography.body)
                            .foregroundColor(AppColors.textTertiary)
                            .padding(16)
                            .opacity(text.isEmpty ? 1 : 0),
                        alignment: .topLeading
                    )
            } else {
                TextField(placeholder, text: $text)
                    .font(AppTypography.body)
                    .foregroundColor(AppColors.textPrimary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(AppColors.backgroundTertiary)
                    .cornerRadius(12)
            }
        }
    }
}

#Preview {
    FilterView(filter: .constant(PetFilter())) { _ in }
}
