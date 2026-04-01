//
//  BannerSection.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct BannerItem: Identifiable {
    let id = UUID()
    let imageURL: String
    let title: String
    let description: String
    let backgroundColor: Color
}

struct BannerSection: View {
    @State private var currentIndex = 0
    @State private var timer: Timer?
    
    let banners: [BannerItem] = [
        BannerItem(
            imageURL: "https://images.unsplash.com/photo-1548199973-03cce0bbc87b?w=800",
            title: "给它们一个温暖的家",
            description: "超过 1000 只流浪宠物等待领养",
            backgroundColor: Color(hex: "#FF9F43")
        ),
        BannerItem(
            imageURL: "https://images.unsplash.com/photo-1450778869180-41d0601e046e?w=800",
            title: "本月领养活动",
            description: "领养宠物免费赠送宠物用品大礼包",
            backgroundColor: Color(hex: "#00B894")
        ),
        BannerItem(
            imageURL: "https://images.unsplash.com/photo-1583511655857-d19b40a7a54e?w=800",
            title: "新成员入驻",
            description: "本周新增 20 只可爱的小动物",
            backgroundColor: Color(hex: "#74B9FF")
        )
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // 轮播图
            TabView(selection: $currentIndex) {
                ForEach(Array(banners.enumerated()), id: \.element.id) { index, banner in
                    BannerCard(banner: banner)
                        .tag(index)
                }
            }
            .frame(height: 200)
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .onAppear {
                startAutoScroll()
            }
            .onDisappear {
                stopAutoScroll()
            }
        }
    }
    
    private func startAutoScroll() {
        timer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.5)) {
                currentIndex = (currentIndex + 1) % banners.count
            }
        }
    }
    
    private func stopAutoScroll() {
        timer?.invalidate()
        timer = nil
    }
}

struct BannerCard: View {
    let banner: BannerItem
    @State private var isPressed = false

    var body: some View {
        ZStack {
            // 背景图
            AsyncImage(url: URL(string: banner.imageURL)) { phase in
                switch phase {
                case .empty:
                    banner.backgroundColor
                        .opacity(0.3)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                case .failure:
                    banner.backgroundColor
                        .opacity(0.3)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                @unknown default:
                    EmptyView()
                }
            }

            // 渐变遮罩 - 更柔和的透明度
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.black.opacity(0.5),
                    Color.black.opacity(0.2),
                    Color.black.opacity(0.4)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))

            // 内容
            VStack(alignment: .leading, spacing: 4) {
                Text(banner.title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Text(banner.description)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.white.opacity(0.95))
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            .padding(.horizontal, 16)
            .padding(.bottom, 50)
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(
            color: Color.black.opacity(0.08),
            radius: 8,
            x: 0,
            y: 4
        )
        .shadow(
            color: Color.black.opacity(0.04),
            radius: 16,
            x: 0,
            y: 8
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPressed)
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
    VStack {
        BannerSection()
            .padding(16)
        Spacer()
    }
    .background(AppColors.backgroundPrimary)
}
