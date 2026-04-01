//
//  LoginView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct LoginView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var authService = AuthService.shared
    
    @State private var phone = ""
    @State private var code = ""
    @State private var isLogin = true
    @State private var nickname = ""
    @State private var showSendCode = false
    @State private var countdown = 0
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 背景
                LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 32) {
                    Spacer()
                        .frame(height: 40)
                    
                    // Logo
                    VStack(spacing: 12) {
                        Image(systemName: "pawprint.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.white)
                        
                        Text("Kindred Paws")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("用爱连接每一个生命")
                            .font(AppTypography.body)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    // 表单
                    VStack(spacing: 20) {
                        // 手机号
                        VStack(alignment: .leading, spacing: 8) {
                            Text("手机号")
                                .font(AppTypography.body)
                                .foregroundColor(.white.opacity(0.9))
                            
                            TextField("请输入手机号", text: $phone)
                                .font(AppTypography.body)
                                .foregroundColor(AppColors.textPrimary)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(.white.opacity(0.9))
                                .cornerRadius(12)
                                .keyboardType(.phonePad)
                        }
                        
                        // 验证码
                        VStack(alignment: .leading, spacing: 8) {
                            Text("验证码")
                                .font(AppTypography.body)
                                .foregroundColor(.white.opacity(0.9))
                            
                            HStack(spacing: 12) {
                                TextField("请输入验证码", text: $code)
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColors.textPrimary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(.white.opacity(0.9))
                                    .cornerRadius(12)
                                    .keyboardType(.numberPad)
                                
                                Button(action: {
                                    sendCode()
                                }) {
                                    Text(countdown > 0 ? "\(countdown)s" : "获取验证码")
                                        .font(AppTypography.body)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 14)
                                        .background(AppColors.primaryDark)
                                        .cornerRadius(12)
                                }
                                .disabled(countdown > 0 || phone.isEmpty)
                            }
                        }
                        
                        // 昵称(仅注册时显示)
                        if !isLogin {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("昵称")
                                    .font(AppTypography.body)
                                    .foregroundColor(.white.opacity(0.9))
                                
                                TextField("请输入昵称", text: $nickname)
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColors.textPrimary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(.white.opacity(0.9))
                                    .cornerRadius(12)
                            }
                        }
                        
                        // 登录/注册按钮
                        Button(action: {
                            if isLogin {
                                login()
                            } else {
                                register()
                            }
                        }) {
                            if authService.isLoading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text(isLogin ? "登录" : "注册")
                                    .font(AppTypography.body)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                            }
                        }
                        .background(AppColors.textPrimary)
                        .cornerRadius(12)
                        .disabled(phone.isEmptyOrWhitespace || code.isEmptyOrWhitespace || (!isLogin && nickname.isEmptyOrWhitespace) || authService.isLoading)
                        
                        // 切换
                        HStack(spacing: 8) {
                            Text(isLogin ? "还没有账号?" : "已有账号?")
                                .font(AppTypography.body)
                                .foregroundColor(.white.opacity(0.8))
                            
                            Button(action: {
                                isLogin.toggle()
                            }) {
                                Text(isLogin ? "立即注册" : "立即登录")
                                    .font(AppTypography.body)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .padding(.horizontal, 32)
                    
                    // 匿名登录
                    Button(action: {
                        anonymousLogin()
                    }) {
                        Text("先逛逛")
                            .font(AppTypography.body)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }
    
    func sendCode() {
        // TODO: 发送验证码
        countdown = 60
        startCountdown()
    }
    
    func startCountdown() {
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            if countdown > 0 {
                countdown -= 1
            } else {
                timer.invalidate()
            }
        }
    }
    
    func login() {
        Task {
            try? await authService.loginWithPhone(phone: phone, code: code)
            dismiss()
        }
    }
    
    func register() {
        Task {
            try? await authService.registerWithPhone(phone: phone, code: code, nickname: nickname)
            dismiss()
        }
    }
    
    func anonymousLogin() {
        Task {
            try? await authService.anonymousLogin()
            dismiss()
        }
    }
}

// 编辑资料
struct EditProfileView: View {
    let user: User
    @ObservedObject var viewModel: UserProfileViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var nickname: String
    @State private var bio: String
    @State private var location: String
    
    init(user: User, viewModel: UserProfileViewModel) {
        self.user = user
        self.viewModel = viewModel
        _nickname = State(initialValue: user.nickname)
        _bio = State(initialValue: user.bio ?? "")
        _location = State(initialValue: user.location ?? "")
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("昵称")
                            .foregroundColor(AppColors.textPrimary)
                        
                        Spacer()
                        
                        TextField("输入昵称", text: $nickname)
                            .textFieldStyle(.plain)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(AppColors.textSecondary)
                    }
                    
                    HStack {
                        Text("简介")
                            .foregroundColor(AppColors.textPrimary)
                        
                        Spacer()
                        
                        TextField("介绍一下自己", text: $bio)
                            .textFieldStyle(.plain)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(AppColors.textSecondary)
                    }
                    
                    HStack {
                        Text("位置")
                            .foregroundColor(AppColors.textPrimary)
                        
                        Spacer()
                        
                        TextField("所在城市", text: $location)
                            .textFieldStyle(.plain)
                            .multilineTextAlignment(.trailing)
                            .foregroundColor(AppColors.textSecondary)
                    }
                } header: {
                    Text("基本信息")
                }
            }
            .background(AppColors.backgroundPrimary)
            .navigationTitle("编辑资料")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        viewModel.updateNickname(nickname)
                        if !bio.isEmpty {
                            viewModel.updateBio(bio)
                        }
                        if !location.isEmpty {
                            viewModel.updateLocation(location)
                        }
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    LoginView()
}
