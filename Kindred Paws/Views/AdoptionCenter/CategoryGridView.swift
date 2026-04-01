//
//  CategoryGridView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct Category: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let species: Species?
}

struct CategoryGridView: View {
    let categories: [Category] = [
        Category(name: "全部", icon: "pawprint.fill", color: Color(hex: "#FF9F43"), species: nil),
        Category(name: "猫咪", icon: "cat.fill", color: Color(hex: "#74B9FF"), species: .cat),
        Category(name: "狗狗", icon: "dog.fill", color: Color(hex: "#FF6B6B"), species: .dog),
        Category(name: "幼年", icon: "star.fill", color: Color(hex: "#FDCB6E"), species: nil),
        Category(name: "成年", icon: "heart.fill", color: Color(hex: "#00B894"), species: nil),
        Category(name: "其他", icon: "pawprint", color: Color(hex: "#A29BFE"), species: .other)
    ]
    
    let onCategorySelect: (Category) -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("快速筛选")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
                Spacer()
            }
            .padding(.horizontal, 16)
            
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ], spacing: 16) {
                ForEach(categories) { category in
                    CategoryCard(category: category)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                onCategorySelect(category)
                            }
                        }
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.bottom, 24)
    }
}

struct CategoryCard: View {
    let category: Category
    @State private var isPressed = false
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(category.color.opacity(0.15))
                    .frame(width: 60, height: 60)
                
                Image(systemName: category.icon)
                    .font(.system(size: 28))
                    .foregroundColor(category.color)
            }
            
            Text(category.name)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(AppColors.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(AppColors.backgroundSecondary)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.3), value: isPressed)
        .onLongPressGesture(minimumDuration: 0) { pressing in
            withAnimation(.easeInOut(duration: 0.15)) {
                isPressed = pressing
            }
        } perform: {
            // 点击后的动作在父组件处理
        }
    }
}

#Preview {
    CategoryGridView { category in
        print("Selected: \(category.name)")
    }
    .background(AppColors.backgroundPrimary)
}
