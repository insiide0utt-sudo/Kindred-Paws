//
//  EmptyView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct EmptyStateView: View {
    let imageSystemName: String
    let title: String
    let message: String
    var action: (() -> Void)? = nil
    var actionTitle: String? = nil
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: imageSystemName)
                .font(.system(size: 60))
                .foregroundColor(AppColors.textTertiary)
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(AppColors.textPrimary)
                
                Text(message)
                    .font(AppTypography.body)
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            if let action = action, let actionTitle = actionTitle {
                Button(action: action) {
                    Text(actionTitle)
                        .font(AppTypography.body)
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(AppColors.primary)
                        .cornerRadius(25)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.backgroundPrimary)
    }
}

#Preview {
    EmptyStateView(
        imageSystemName: "pawprint.fill",
        title: "暂无内容",
        message: "暂时还没有宠物信息,稍后再来看看吧"
    )
}
