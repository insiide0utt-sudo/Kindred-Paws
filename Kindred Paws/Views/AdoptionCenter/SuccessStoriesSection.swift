//
//  SuccessStoriesSection.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct SuccessStory: Identifiable {
    let id = UUID()
    let petName: String
    let adopterName: String
    let beforeImage: String
    let afterImage: String
    let story: String
    let days: Int
    let rating: Int
}

struct SuccessStoriesSection: View {
    let stories: [SuccessStory] = [
        SuccessStory(
            petName: "小白",
            adopterName: "爱心领养者",
            beforeImage: "https://images.unsplash.com/photo-1573865526739-10659fec78a5?w=400",
            afterImage: "https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?w=400",
            story: "领养小白已经3个月了，从最初的胆小到现在每天早上都会叫我起床，它给我的生活带来了无尽的欢乐！",
            days: 90,
            rating: 5
        ),
        SuccessStory(
            petName: "大黄",
            adopterName: "狗狗爱好者",
            beforeImage: "https://images.unsplash.com/photo-1587300003388-59208cc962cb?w=400",
            afterImage: "https://images.unsplash.com/photo-1583337130417-3346a1be7dee?w=400",
            story: "大黄现在是我们家的一员，每天都会在门口等我回家，忠诚又可爱的伙伴！",
            days: 60,
            rating: 5
        )
    ]
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("领养成功案例")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
                
                Spacer()
                
                Text("查看全部")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AppColors.primary)
            }
            .padding(.horizontal, 16)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(stories) { story in
                        SuccessStoryCard(story: story)
                            .frame(width: 300)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.bottom, 8)
    }
}

struct SuccessStoryCard: View {
    let story: SuccessStory
    @State private var isPressed = false
    
    var body: some View {
        VStack(spacing: 12) {
            // 对比图
            HStack(spacing: 8) {
                ZStack(alignment: .bottomLeading) {
                    AsyncImage(url: URL(string: story.beforeImage)) { phase in
                        switch phase {
                        case .empty, .failure:
                            Color.gray.opacity(0.2)
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(height: 120)
                    .clipped()
                    .cornerRadius(12)
                    
                    Text("领养前")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.6))
                        .cornerRadius(6)
                        .padding(8)
                }
                
                ZStack(alignment: .bottomLeading) {
                    AsyncImage(url: URL(string: story.afterImage)) { phase in
                        switch phase {
                        case .empty, .failure:
                            Color.gray.opacity(0.2)
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .frame(height: 120)
                    .clipped()
                    .cornerRadius(12)
                    
                    Text("领养后")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(hex: "#00B894").opacity(0.9))
                        .cornerRadius(6)
                        .padding(8)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(story.petName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                        
                        Text("\(story.days) 天前被 \(story.adopterName) 领养")
                            .font(.system(size: 12))
                            .foregroundColor(AppColors.textSecondary)
                    }
                    
                    Spacer()
                    
                    // 星级评分
                    HStack(spacing: 2) {
                        ForEach(0..<5) { index in
                            Image(systemName: "star.fill")
                                .font(.system(size: 10))
                                .foregroundColor(index < story.rating ? Color(hex: "#FDCB6E") : Color.gray.opacity(0.3))
                        }
                    }
                }
                
                Text(story.story)
                    .font(.system(size: 13))
                    .foregroundColor(AppColors.textSecondary)
                    .lineLimit(3)
            }
            .padding(12)
        }
        .background(AppColors.backgroundSecondary)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.3), value: isPressed)
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isPressed = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isPressed = false
                }
            }
        }
    }
}

#Preview {
    ScrollView {
        SuccessStoriesSection()
            .padding(.bottom, 20)
    }
    .background(AppColors.backgroundPrimary)
}
