//
//  Kindred_PawsApp.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

@main
struct Kindred_PawsApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var authService = AuthService.shared
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(authService)
                .preferredColorScheme(.light)
        }
    }
}
