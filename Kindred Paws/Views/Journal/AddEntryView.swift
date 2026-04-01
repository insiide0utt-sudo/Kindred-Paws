//
//  AddEntryView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct AddEntryView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = JournalViewModel()
    
    @State private var content = ""
    @State private var selectedImages: [URL?] = []
    @State private var location = ""
    @State private var showImagePicker = false
    @State private var selectedPet: Pet?
    @State private var showPetSelector = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 宠物选择
                    VStack(alignment: .leading, spacing: 8) {
                        Text("选择宠物")
                            .font(AppTypography.subheading)
                            .foregroundColor(AppColors.textPrimary)
                        
                        Button(action: {
                            showPetSelector = true
                        }) {
                            HStack {
                                if let pet = selectedPet {
                                    Text(pet.name)
                                        .font(AppTypography.body)
                                        .foregroundColor(AppColors.textPrimary)
                                    
                                    Spacer()
                                } else {
                                    Text("选择要记录的宠物")
                                        .font(AppTypography.body)
                                        .foregroundColor(AppColors.textTertiary)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .font(AppTypography.caption)
                                        .foregroundColor(AppColors.textTertiary)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(AppColors.backgroundTertiary)
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // 内容输入
                    VStack(alignment: .leading, spacing: 8) {
                        Text("记录时光")
                            .font(AppTypography.subheading)
                            .foregroundColor(AppColors.textPrimary)
                        
                        TextEditor(text: $content)
                            .font(AppTypography.body)
                            .foregroundColor(AppColors.textPrimary)
                            .padding(12)
                            .frame(minHeight: 150)
                            .background(AppColors.backgroundTertiary)
                            .cornerRadius(12)
                            .overlay(
                                Text("分享你和宠物的美好时光...")
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColors.textTertiary)
                                    .padding(16)
                                    .opacity(content.isEmpty ? 1 : 0),
                                alignment: .topLeading
                            )
                    }
                    .padding(.horizontal, 20)
                    
                    // 图片上传
                    VStack(alignment: .leading, spacing: 8) {
                        Text("添加照片")
                            .font(AppTypography.subheading)
                            .foregroundColor(AppColors.textPrimary)
                        
                        if selectedImages.isEmpty {
                            Button(action: {
                                showImagePicker = true
                            }) {
                                VStack(spacing: 8) {
                                    Image(systemName: "photo.badge.plus")
                                        .font(.system(size: 40))
                                        .foregroundColor(AppColors.textTertiary)
                                    
                                    Text("点击添加照片")
                                        .font(AppTypography.body)
                                        .foregroundColor(AppColors.textTertiary)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 150)
                                .background(AppColors.backgroundTertiary)
                                .cornerRadius(12)
                            }
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(Array(selectedImages.enumerated()), id: \.offset) { index, imageURL in
                                        ZStack(alignment: .topTrailing) {
                                            if let url = imageURL {
                                                AsyncImage(url: url) { image in
                                                    image.resizable()
                                                        .aspectRatio(contentMode: .fill)
                                                } placeholder: {
                                                    ProgressView()
                                                }
                                                .frame(width: 150, height: 150)
                                                .clipped()
                                                .cornerRadius(12)
                                            }
                                            
                                            Button(action: {
                                                selectedImages.remove(at: index)
                                            }) {
                                                Image(systemName: "xmark.circle.fill")
                                                    .font(.title3)
                                                    .foregroundColor(.white)
                                                    .shadow(color: .black.opacity(0.3), radius: 2)
                                            }
                                            .padding(8)
                                        }
                                    }
                                    
                                    // 添加按钮
                                    Button(action: {
                                        showImagePicker = true
                                    }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 50))
                                            .foregroundColor(AppColors.primary)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // 位置
                    VStack(alignment: .leading, spacing: 8) {
                        Text("位置(可选)")
                            .font(AppTypography.subheading)
                            .foregroundColor(AppColors.textPrimary)
                        
                        HStack {
                            Image(systemName: "location.fill")
                                .foregroundColor(AppColors.textTertiary)
                            
                            TextField("添加位置", text: $location)
                                .font(AppTypography.body)
                                .foregroundColor(AppColors.textPrimary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(AppColors.backgroundTertiary)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.vertical, 20)
            }
            .background(AppColors.backgroundPrimary)
            .navigationTitle("添加日志")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("发布") {
                        publishEntry()
                    }
                    .disabled(!canPublish)
                    .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(selectedImages: $selectedImages)
            }
            .sheet(isPresented: $showPetSelector) {
                PetSelectorView(selectedPet: $selectedPet)
            }
        }
    }
    
    var canPublish: Bool {
        !content.isEmptyOrWhitespace && selectedPet != nil
    }
    
    func publishEntry() {
        guard let pet = selectedPet else { return }
        
        viewModel.addEntry(
            content: content,
            images: selectedImages,
            location: location.isEmpty ? nil : location,
            petId: pet.id,
            petName: pet.name
        )
        
        dismiss()
    }
}

// 简单的宠物选择器
struct PetSelectorView: View {
    @Binding var selectedPet: Pet?
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(Pet.mockData) { pet in
                    Button(action: {
                        selectedPet = pet
                        dismiss()
                    }) {
                        HStack(spacing: 12) {
                            AsyncImageWithPlaceholder(url: URL(string: pet.images.first ?? ""))
                                .frame(width: 50, height: 50)
                                .clipShape(Circle())
                            
                            VStack(alignment: .leading) {
                                Text(pet.name)
                                    .font(AppTypography.body)
                                    .foregroundColor(AppColors.textPrimary)
                                
                                Text(pet.breed)
                                    .font(AppTypography.caption)
                                    .foregroundColor(AppColors.textSecondary)
                            }
                            
                            Spacer()
                            
                            if selectedPet?.id == pet.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(AppColors.primary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("选择宠物")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// 简化的图片选择器
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImages: [URL?]
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.selectionLimit = 5
        configuration.filter = .images
        
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.dismiss()
            
            if !results.isEmpty {
                parent.selectedImages.removeAll()
                
                for result in results {
                    result.itemProvider.loadFileRepresentation(forTypeIdentifier: UTType.image.identifier) { [self] url, _ in
                        if let url = url {
                            DispatchQueue.main.async { [self] in
                                self.parent.selectedImages.append(url)
                            }
                        }
                    }
                }
            }
        }
    }
}

import PhotosUI

// 评论区
struct CommentSheet: View {
    let entry: JournalEntry
    @ObservedObject var viewModel: JournalViewModel
    @Environment(\.dismiss) var dismiss
    @State private var commentText = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 评论列表
                ScrollView {
                    LazyVStack(spacing: 16) {
                        if entry.comments.isEmpty {
                            Text("暂无评论,来抢沙发吧~")
                                .font(AppTypography.body)
                                .foregroundColor(AppColors.textTertiary)
                                .padding(.top, 40)
                        } else {
                            ForEach(entry.comments) { comment in
                                CommentRow(comment: comment)
                            }
                        }
                    }
                    .padding()
                }
                
                // 输入框
                VStack(spacing: 12) {
                    Divider()
                    
                    HStack(spacing: 12) {
                        TextField("写下你的评论...", text: $commentText)
                            .font(AppTypography.body)
                            .textFieldStyle(.roundedBorder)
                        
                        Button(action: {
                            if !commentText.isEmptyOrWhitespace {
                                viewModel.addComment(content: commentText, to: entry.id)
                                commentText = ""
                            }
                        }) {
                            Text("发送")
                                .font(AppTypography.body)
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(AppColors.primary)
                                .cornerRadius(8)
                        }
                        .disabled(commentText.isEmptyOrWhitespace)
                    }
                    .padding()
                }
                .background(AppColors.backgroundSecondary)
            }
            .navigationTitle("评论")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct CommentRow: View {
    let comment: JournalComment
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AsyncImageWithPlaceholder(url: URL(string: comment.userAvatar ?? ""))
                .frame(width: 40, height: 40)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(comment.userName)
                        .font(AppTypography.subheading)
                        .foregroundColor(AppColors.textPrimary)
                    
                    Text(comment.createdAt.formattedRelative())
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.textTertiary)
                }
                
                Text(comment.content)
                    .font(AppTypography.body)
                    .foregroundColor(AppColors.textSecondary)
                    .lineSpacing(2)
            }
            
            Spacer()
        }
    }
}

#Preview {
    AddEntryView()
}
