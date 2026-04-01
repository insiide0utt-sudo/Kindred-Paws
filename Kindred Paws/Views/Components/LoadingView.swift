//
//  LoadingView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct LoadingView: View {
    var message: String? = nil
    
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(AppColors.primary)
            
            if let message = message {
                Text(message)
                    .font(AppTypography.body)
                    .foregroundColor(AppColors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.backgroundPrimary)
    }
}

#Preview {
    LoadingView(message: "加载中...")
}
