//
//  PetCardView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct PetCardView: View {
    let pet: Pet
    var isFavorite: Bool = false
    var onTap: () -> Void = {}
    var onFavoriteToggle: () -> Void = {}
    
    @State private var isPressed = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 图片
            ZStack(alignment: .topTrailing) {
                AsyncImageWithPlaceholder(url: URL(string: pet.images.first ?? ""))
                    .frame(height: 180)
                    .clipped()
                
                // 收藏按钮
                Button(action: onFavoriteToggle) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.title3)
                        .foregroundColor(isFavorite ? .red : .white)
                        .shadow(color: .black.opacity(0.3), radius: 2)
                }
                .padding(12)
            }
            
            // 信息
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(pet.name)
                        .font(.headline)
                        .foregroundColor(AppColors.textPrimary)
                    
                    Spacer()
                    
                    Text("\(pet.age)月")
                        .font(AppTypography.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppColors.backgroundTertiary)
                        .foregroundColor(AppColors.textSecondary)
                        .cornerRadius(8)
                }
                
                HStack {
                    Text(pet.breed)
                        .font(.subheadline)
                        .foregroundColor(AppColors.textSecondary)
                    
                    Spacer()
                    
                    Text(pet.gender.displayName)
                        .font(AppTypography.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(pet.gender == .male ? Color.blue.opacity(0.1) : Color.pink.opacity(0.1))
                        .foregroundColor(pet.gender == .male ? .blue : .pink)
                        .cornerRadius(8)
                }
                
                // 标签
                if !pet.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(pet.tags.prefix(3), id: \.self) { tag in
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
                }
                
                // 位置
                HStack {
                    Image(systemName: "location.fill")
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.textTertiary)
                    
                    Text(pet.location)
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.textTertiary)
                }
            }
            .padding(12)
        }
        .background(AppColors.backgroundSecondary)
        .cornerRadius(16)
        .shadow(
            color: isPressed ? Color.black.opacity(0.15) : Color.black.opacity(0.05),
            radius: isPressed ? 12 : 8,
            x: 0,
            y: isPressed ? 6 : 4
        )
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isPressed)
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isPressed = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isPressed = false
                }
                onTap()
            }
        }
    }
}

#Preview {
    PetCardView(pet: Pet.mockData[0])
        .padding()
        .background(AppColors.backgroundPrimary)
}
