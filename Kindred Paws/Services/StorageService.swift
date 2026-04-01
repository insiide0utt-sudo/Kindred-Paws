//
//  StorageService.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation
import UIKit

class StorageService {
    static let shared = StorageService()
    
    private init() {}
    
    // MARK: - 图片上传
    
    /// 上传宠物图片
    func uploadPetImage(_ image: UIImage, petId: String) async throws -> String {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw NSError(domain: "StorageError", code: 0, userInfo: [NSLocalizedDescriptionKey: "图片压缩失败"])
        }
        
        let filename = "\(petId)/\(UUID().uuidString).jpg"
        let path = "\(AppConstants.StoragePaths.petImages)/\(filename)"
        
        return try await CloudBaseService.shared.uploadImage(imageData, path: path)
    }
    
    /// 上传用户头像
    func uploadUserAvatar(_ image: UIImage, userId: String) async throws -> String {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw NSError(domain: "StorageError", code: 0, userInfo: [NSLocalizedDescriptionKey: "图片压缩失败"])
        }
        
        let filename = "\(userId)/avatar.jpg"
        let path = "\(AppConstants.StoragePaths.userAvatars)/\(filename)"
        
        return try await CloudBaseService.shared.uploadImage(imageData, path: path)
    }
    
    /// 上传日志图片
    func uploadJournalImages(_ images: [UIImage], userId: String, entryId: String) async throws -> [String] {
        var urls: [String] = []
        
        for (index, image) in images.enumerated() {
            guard let imageData = image.jpegData(compressionQuality: 0.8) else {
                throw NSError(domain: "StorageError", code: 0, userInfo: [NSLocalizedDescriptionKey: "图片压缩失败"])
            }
            
            let filename = "\(userId)/\(entryId)/\(index).jpg"
            let path = "\(AppConstants.StoragePaths.journalImages)/\(filename)"
            
            let url = try await CloudBaseService.shared.uploadImage(imageData, path: path)
            urls.append(url)
        }
        
        return urls
    }
    
    // MARK: - 图片处理
    
    /// 压缩图片到指定大小
    func compressImage(_ image: UIImage, maxSizeKB: Int) -> Data? {
        var compression: CGFloat = 1.0
        var imageData = image.jpegData(compressionQuality: compression)
        
        while let data = imageData, data.count > maxSizeKB * 1024 && compression > 0.1 {
            compression -= 0.1
            imageData = image.jpegData(compressionQuality: compression)
        }
        
        return imageData
    }
    
    /// 裁剪图片为正方形
    func cropToSquare(_ image: UIImage) -> UIImage? {
        let refWidth = image.size.width
        let refHeight = image.size.height
        let minSize = min(refWidth, refHeight)
        
        let x = (refWidth - minSize) / 2.0
        let y = (refHeight - minSize) / 2.0
        
        let cropRect = CGRect(x: x, y: y, width: minSize, height: minSize)
        
        guard let cgImage = image.cgImage?.cropping(to: cropRect) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
}
