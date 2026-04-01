//
//  PreferenceView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct PreferenceView: View {
    @Binding var preference: MatchPreference
    let onSave: (MatchPreference) -> Void
    @Environment(\.dismiss) var dismiss
    
    let personalityTraits = ["温顺", "活泼", "粘人", "独立", "聪明", "可爱", "忠诚", "护主"]
    let sizeOptions = PetSize.allCases
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 物种
                    FilterSection(title: "物种偏好") {
                        HStack(spacing: 12) {
                            FilterOptionButton(
                                title: "不限",
                                isSelected: preference.species == nil
                            ) {
                                preference.species = nil
                            }
                            
                            ForEach(Species.allCases, id: \.self) { species in
                                FilterOptionButton(
                                    title: species.displayName,
                                    isSelected: preference.species == species
                                ) {
                                    preference.species = species
                                }
                            }
                        }
                    }
                    
                    // 性别
                    FilterSection(title: "性别偏好") {
                        HStack(spacing: 12) {
                            FilterOptionButton(
                                title: "不限",
                                isSelected: preference.gender == nil
                            ) {
                                preference.gender = nil
                            }
                            
                            ForEach(Gender.allCases, id: \.self) { gender in
                                FilterOptionButton(
                                    title: gender.displayName,
                                    isSelected: preference.gender == gender
                                ) {
                                    preference.gender = gender
                                }
                            }
                        }
                    }
                    
                    // 年龄范围
                    FilterSection(title: "年龄范围(月)") {
                        VStack(spacing: 16) {
                            HStack {
                                Text("\(preference.ageMin ?? 0) - \(preference.ageMax ?? 120) 月")
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColors.textPrimary)
                                Spacer()
                            }
                            
                            HStack {
                                Slider(value: Binding(
                                    get: { Double(preference.ageMin ?? 0) },
                                    set: { preference.ageMin = Int($0) }
                                ), in: 0...120, step: 6)
                                
                                Slider(value: Binding(
                                    get: { Double(preference.ageMax ?? 120) },
                                    set: { preference.ageMax = Int($0) }
                                ), in: 0...120, step: 6)
                            }
                        }
                    }
                    
                    // 体型
                    FilterSection(title: "体型偏好") {
                        HStack(spacing: 12) {
                            FilterOptionButton(
                                title: "不限",
                                isSelected: preference.size == nil
                            ) {
                                preference.size = nil
                            }
                            
                            ForEach(sizeOptions, id: \.self) { size in
                                FilterOptionButton(
                                    title: size.displayName,
                                    isSelected: preference.size == size
                                ) {
                                    preference.size = size
                                }
                            }
                        }
                    }
                    
                    // 性格特征
                    FilterSection(title: "性格特征(可多选)") {
                        FlowLayout(spacing: 8) {
                            ForEach(personalityTraits, id: \.self) { trait in
                                TraitChip(
                                    title: trait,
                                    isSelected: preference.personalityTraits.contains(trait)
                                ) {
                                    if preference.personalityTraits.contains(trait) {
                                        preference.personalityTraits.removeAll { $0 == trait }
                                    } else {
                                        preference.personalityTraits.append(trait)
                                    }
                                }
                            }
                        }
                    }
                    
                    // 颜色偏好
                    FilterSection(title: "颜色偏好") {
                        FlowLayout(spacing: 8) {
                            ColorChip(
                                colorName: "白色",
                                color: Color.white,
                                isSelected: preference.colorPreference.contains("白色")
                            ) {
                                toggleColor("白色")
                            }
                            
                            ColorChip(
                                colorName: "黑色",
                                color: Color.black,
                                isSelected: preference.colorPreference.contains("黑色")
                            ) {
                                toggleColor("黑色")
                            }
                            
                            ColorChip(
                                colorName: "灰色",
                                color: Color.gray,
                                isSelected: preference.colorPreference.contains("灰色")
                            ) {
                                toggleColor("灰色")
                            }
                            
                            ColorChip(
                                colorName: "橘色",
                                color: Color.orange,
                                isSelected: preference.colorPreference.contains("橘色")
                            ) {
                                toggleColor("橘色")
                            }
                            
                            ColorChip(
                                colorName: "棕色",
                                color: Color.brown,
                                isSelected: preference.colorPreference.contains("棕色")
                            ) {
                                toggleColor("棕色")
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
            }
            .background(AppColors.backgroundPrimary)
            .navigationTitle("匹配偏好")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        onSave(preference)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    func toggleColor(_ color: String) {
        if preference.colorPreference.contains(color) {
            preference.colorPreference.removeAll { $0 == color }
        } else {
            preference.colorPreference.append(color)
        }
    }
}

struct TraitChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppTypography.body)
                .foregroundColor(isSelected ? .white : AppColors.textSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? AppColors.primary : AppColors.backgroundTertiary)
                .cornerRadius(20)
        }
    }
}

struct ColorChip: View {
    let colorName: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Circle()
                    .fill(color)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Circle()
                            .stroke(AppColors.primary, lineWidth: isSelected ? 3 : 0)
                    )
                
                Text(colorName)
                    .font(AppTypography.caption)
                    .foregroundColor(isSelected ? AppColors.primary : AppColors.textSecondary)
            }
        }
    }
}

#Preview {
    PreferenceView(preference: .constant(MatchPreference.defaultPreferences)) { _ in }
}
