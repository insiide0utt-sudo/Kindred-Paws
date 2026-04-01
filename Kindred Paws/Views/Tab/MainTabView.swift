//
//  MainTabView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                AdoptionCenterView()
            }
            .tabItem {
                Label("领养中心", systemImage: "pawprint.fill")
            }
            .tag(0)
            
            NavigationStack {
                MatchingView()
            }
            .tabItem {
                Label("缘分匹配", systemImage: "heart.fill")
            }
            .tag(1)
            
            NavigationStack {
                JournalView()
            }
            .tabItem {
                Label("爪爪日志", systemImage: "book.fill")
            }
            .tag(2)
            
            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label("个人中心", systemImage: "person.fill")
            }
            .tag(3)
        }
        .accentColor(AppColors.primary)
    }
}

#Preview {
    MainTabView()
}
