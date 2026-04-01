//
//  JournalEntry.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation

struct JournalEntry: Identifiable, Codable {
    var id: String
    var userId: String
    var petId: String
    var petName: String
    var petImage: String?
    var content: String
    var images: [String]  // 云存储URL
    var location: String?
    var createdAt: Date
    var likes: Int
    var comments: [JournalComment]
    var tags: [String]
}

struct JournalComment: Identifiable, Codable {
    var id: String
    var userId: String
    var userName: String
    var userAvatar: String?
    var content: String
    var createdAt: Date
}

struct JournalStats {
    var totalEntries: Int
    var totalLikes: Int
    var totalComments: Int
    var following: Int
}
