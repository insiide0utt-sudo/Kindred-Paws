//
//  CloudBaseService.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation

class CloudBaseService {
    static let shared = CloudBaseService()
    
    private init() {}
    
    // MARK: - 宠物数据操作
    
    /// 获取宠物列表
    func fetchPets(filter: PetFilter?, limit: Int = AppConstants.defaultPageSize, skip: Int = 0) async throws -> [Pet] {
        // TODO: 集成CloudBase SDK
        // 暂时返回模拟数据
        return Pet.mockData
    }
    
    /// 获取单个宠物详情
    func fetchPet(id: String) async throws -> Pet {
        // TODO: 集成CloudBase SDK
        // 暂时返回模拟数据
        if let pet = Pet.mockData.first(where: { $0.id == id }) {
            return pet
        }
        throw NSError(domain: "CloudBaseError", code: 404, userInfo: [NSLocalizedDescriptionKey: "宠物不存在"])
    }
    
    /// 搜索宠物
    func searchPets(query: String) async throws -> [Pet] {
        // TODO: 集成CloudBase搜索
        let allPets = try await fetchPets(filter: nil)
        return allPets.filter { pet in
            pet.name.localizedCaseInsensitiveContains(query) ||
            pet.breed.localizedCaseInsensitiveContains(query) ||
            pet.tags.contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }
    
    // MARK: - 领养申请操作
    
    /// 提交领养申请
    func submitApplication(_ application: AdoptionApplication) async throws {
        // TODO: 集成CloudBase SDK
        print("提交申请: \(application.id)")
    }
    
    /// 获取用户的领养申请列表
    func fetchUserApplications(userId: String) async throws -> [AdoptionApplication] {
        // TODO: 集成CloudBase SDK
        // 暂时返回模拟数据
        return AdoptionApplication.mockData.filter { $0.userId == userId }
    }
    
    /// 更新申请状态
    func updateApplicationStatus(id: String, status: ApplicationStatus) async throws {
        // TODO: 集成CloudBase SDK
        print("更新申请状态: \(id) -> \(status)")
    }
    
    // MARK: - 用户操作
    
    /// 获取用户信息
    func fetchUser(id: String) async throws -> User {
        // TODO: 集成CloudBase SDK
        return User.mockData
    }
    
    /// 更新用户信息
    func updateUser(_ user: User) async throws {
        // TODO: 集成CloudBase SDK
        print("更新用户: \(user.id)")
    }
    
    // MARK: - 收藏操作
    
    /// 添加收藏
    func addFavorite(petId: String, userId: String) async throws {
        // TODO: 集成CloudBase SDK
        print("添加收藏: \(petId)")
    }
    
    /// 移除收藏
    func removeFavorite(petId: String, userId: String) async throws {
        // TODO: 集成CloudBase SDK
        print("移除收藏: \(petId)")
    }
    
    /// 获取收藏列表
    func fetchFavorites(userId: String) async throws -> [Pet] {
        // TODO: 集成CloudBase SDK
        // 暂时返回空数组
        return []
    }
    
    // MARK: - 日志操作
    
    /// 获取日志列表
    func fetchJournalEntries(limit: Int = 20, skip: Int = 0) async throws -> [JournalEntry] {
        // TODO: 集成CloudBase SDK
        return JournalEntry.mockData
    }
    
    /// 获取用户的日志
    func fetchUserJournalEntries(userId: String) async throws -> [JournalEntry] {
        // TODO: 集成CloudBase SDK
        return JournalEntry.mockData.filter { $0.userId == userId }
    }
    
    /// 添加日志
    func addJournalEntry(_ entry: JournalEntry) async throws {
        // TODO: 集成CloudBase SDK
        print("添加日志: \(entry.id)")
    }
    
    /// 点赞日志
    func likeJournalEntry(entryId: String, userId: String) async throws {
        // TODO: 集成CloudBase SDK
        print("点赞日志: \(entryId)")
    }
    
    /// 添加评论
    func addComment(_ comment: JournalComment, to entryId: String) async throws {
        // TODO: 集成CloudBase SDK
        print("添加评论: \(comment.id)")
    }
    
    // MARK: - 文件上传
    
    /// 上传图片
    func uploadImage(_ imageData: Data, path: String) async throws -> String {
        // TODO: 集成CloudBase云存储SDK
        // 暂时返回模拟URL
        return "https://example.com/images/\(UUID().uuidString).jpg"
    }
    
    /// 删除文件
    func deleteFile(url: String) async throws {
        // TODO: 集成CloudBase云存储SDK
        print("删除文件: \(url)")
    }
}

// MARK: - Mock数据扩展

extension Pet {
    static let mockData: [Pet] = [
        // 猫咪
        Pet(
            id: "cat_001",
            name: "小雪",
            species: "cat",
            breed: "英国短毛猫",
            age: 6,
            gender: .female,
            location: "上海市浦东新区",
            description: "活泼可爱的英短妹妹，性格温顺，喜欢与人互动。已完成疫苗接种，身体健康。",
            images: ["https://cdn2.thecatapi.com/images/MJA9kx2_6.jpg", "https://cdn2.thecatapi.com/images/MTk5MjI0Mg.jpg"],
            healthStatus: "已完成疫苗接种，绝育",
            adoptionRequirements: ["有固定住所", "同意定期回访"],
            isAvailable: true,
            createdAt: Date().addingTimeInterval(-86400 * 30),
            tags: ["温顺", "活泼", "可爱"],
            shelterId: "shelter_001"
        ),
        Pet(
            id: "cat_002",
            name: "布丁",
            species: "cat",
            breed: "布偶猫",
            age: 12,
            gender: .male,
            location: "上海市静安区",
            description: "性格粘人的布偶弟弟，喜欢被抱抱，适合新手饲养。毛发柔顺，性格温和。",
            images: ["https://cdn2.thecatapi.com/images/MTgzOTU0OA.jpg", "https://cdn2.thecatapi.com/images/MTc2MTM1Mg.jpg"],
            healthStatus: "已完成疫苗接种",
            adoptionRequirements: ["有养猫经验优先", "能提供温暖环境"],
            isAvailable: true,
            createdAt: Date().addingTimeInterval(-86400 * 15),
            tags: ["粘人", "温顺", "聪明"],
            shelterId: "shelter_001"
        ),
        Pet(
            id: "cat_003",
            name: "咖啡",
            species: "cat",
            breed: "美短虎斑",
            age: 4,
            gender: .female,
            location: "北京市朝阳区",
            description: "活泼好动的小猫咪，精力充沛，喜欢玩耍。性格独立，不黏人。",
            images: ["https://cdn2.thecatapi.com/images/MzU2NzI4Mg.jpg", "https://cdn2.thecatapi.com/images/MTgwOTQ1MA.jpg"],
            healthStatus: "已完成疫苗接种，绝育",
            adoptionRequirements: ["有固定住所", "喜欢运动"],
            isAvailable: true,
            createdAt: Date().addingTimeInterval(-86400 * 7),
            tags: ["活泼", "独立", "可爱"],
            shelterId: "shelter_002"
        ),
        Pet(
            id: "cat_004",
            name: "橘子",
            species: "cat",
            breed: "中华田园猫",
            age: 18,
            gender: .male,
            location: "北京市海淀区",
            description: "阳光开朗的橘猫弟弟，食欲好，身体壮实。性格开朗，适应力强。",
            images: ["https://cdn2.thecatapi.com/images/MjE0MzUyNg.jpg", "https://cdn2.thecatapi.com/images/MTMzODU0Nw.jpg"],
            healthStatus: "已完成疫苗接种，绝育",
            adoptionRequirements: ["能接受田园猫", "有耐心"],
            isAvailable: true,
            createdAt: Date().addingTimeInterval(-86400 * 25),
            tags: ["活泼", "可爱", "独立"],
            shelterId: "shelter_002"
        ),
        Pet(
            id: "cat_005",
            name: "汤圆",
            species: "cat",
            breed: "暹罗猫",
            age: 9,
            gender: .female,
            location: "广州市天河区",
            description: "性格聪明的暹罗妹妹，好奇心强，喜欢探索。声音甜美，互动性好。",
            images: ["https://cdn2.thecatapi.com/images/MTgxODI2OA.jpg", "https://cdn2.thecatapi.com/images/MTc5MTU5OQ.jpg"],
            healthStatus: "已完成疫苗接种",
            adoptionRequirements: ["有固定住所", "喜欢互动"],
            isAvailable: true,
            createdAt: Date().addingTimeInterval(-86400 * 18),
            tags: ["聪明", "活泼", "粘人"],
            shelterId: "shelter_003"
        ),
        Pet(
            id: "cat_006",
            name: "豆豆",
            species: "cat",
            breed: "波斯猫",
            age: 36,
            gender: .male,
            location: "深圳市福田区",
            description: "温稳的波斯猫弟弟，性格安静，不吵闹。毛发需要定期护理，适合有耐心的人。",
            images: ["https://cdn2.thecatapi.com/images/MTg0MzE0OA.jpg", "https://cdn2.thecatapi.com/images/MTUxMjY5Mg.jpg"],
            healthStatus: "已完成疫苗接种，绝育",
            adoptionRequirements: ["有养猫经验", "有耐心"],
            isAvailable: true,
            createdAt: Date().addingTimeInterval(-86400 * 20),
            tags: ["温顺", "安静", "可爱"],
            shelterId: "shelter_003"
        ),

        // 狗狗
        Pet(
            id: "dog_001",
            name: "旺财",
            species: "dog",
            breed: "柴犬",
            age: 8,
            gender: .male,
            location: "上海市徐汇区",
            description: "阳光开朗的柴犬弟弟，性格活泼，忠诚可爱。适合新手饲养，性格稳定。",
            images: ["https://images.dog.ceo/breeds/shiba/n02088238_100.jpg", "https://images.dog.ceo/breeds/shiba/n02088466_100.jpg"],
            healthStatus: "已完成疫苗接种，绝育",
            adoptionRequirements: ["有固定住所", "喜欢户外活动"],
            isAvailable: true,
            createdAt: Date().addingTimeInterval(-86400 * 10),
            tags: ["活泼", "忠诚", "可爱"],
            shelterId: "shelter_004"
        ),
        Pet(
            id: "dog_002",
            name: "小短腿",
            species: "dog",
            breed: "柯基",
            age: 10,
            gender: .female,
            location: "上海市长宁区",
            description: "性格开朗的柯基妹妹，走路萌态十足。精力充沛，喜欢玩耍和散步。",
            images: ["https://images.dog.ceo/breeds/corgi-cardigan/n02113186_100.jpg", "https://images.dog.ceo/breeds/corgi-cardigan/n02112708_100.jpg"],
            healthStatus: "已完成疫苗接种，绝育",
            adoptionRequirements: ["有固定住所", "喜欢户外活动"],
            isAvailable: true,
            createdAt: Date().addingTimeInterval(-86400 * 12),
            tags: ["活泼", "可爱", "聪明"],
            shelterId: "shelter_004"
        ),
        Pet(
            id: "dog_003",
            name: "金毛",
            species: "dog",
            breed: "金毛寻回犬",
            age: 18,
            gender: .male,
            location: "北京市西城区",
            description: "温顺乖巧的金毛弟弟，性格温和，喜欢与人互动。适合家庭饲养，孩子友好。",
            images: ["https://images.dog.ceo/breeds/retriever-golden/n02099601_100.jpg", "https://images.dog.ceo/breeds/retriever-golden/n02099712_100.jpg"],
            healthStatus: "已完成疫苗接种，绝育",
            adoptionRequirements: ["有固定住所", "喜欢户外活动"],
            isAvailable: true,
            createdAt: Date().addingTimeInterval(-86400 * 22),
            tags: ["温顺", "忠诚", "聪明"],
            shelterId: "shelter_005"
        ),
        Pet(
            id: "dog_004",
            name: "小白",
            species: "dog",
            breed: "萨摩耶",
            age: 12,
            gender: .female,
            location: "北京市东城区",
            description: "笑容甜美的萨摩耶妹妹，性格友好，喜欢与人亲近。毛发洁白，需要定期护理。",
            images: ["https://images.dog.ceo/breeds/samoyed/n02111889_100.jpg", "https://images.dog.ceo/breeds/samoyed/n02112018_100.jpg"],
            healthStatus: "已完成疫苗接种，绝育",
            adoptionRequirements: ["有固定住所", "喜欢户外活动"],
            isAvailable: true,
            createdAt: Date().addingTimeInterval(-86400 * 8),
            tags: ["温顺", "活泼", "可爱"],
            shelterId: "shelter_005"
        ),
        Pet(
            id: "dog_005",
            name: "泰迪",
            species: "dog",
            breed: "泰迪犬",
            age: 6,
            gender: .male,
            location: "广州市越秀区",
            description: "活泼可爱的泰迪弟弟，精力充沛，喜欢玩耍。聪明好学，容易训练。",
            images: ["https://images.dog.ceo/breeds/toy-poodle/n02113624_100.jpg", "https://images.dog.ceo/breeds/toy-poodle/n02113712_100.jpg"],
            healthStatus: "已完成疫苗接种，绝育",
            adoptionRequirements: ["有固定住所", "喜欢互动"],
            isAvailable: true,
            createdAt: Date().addingTimeInterval(-86400 * 3),
            tags: ["聪明", "活泼", "可爱"],
            shelterId: "shelter_006"
        ),
        Pet(
            id: "dog_006",
            name: "哈士奇",
            species: "dog",
            breed: "哈士奇",
            age: 24,
            gender: .male,
            location: "深圳市南山区",
            description: "活泼好动的哈士奇弟弟，精力充沛，喜欢运动。性格开朗，需要足够的活动空间。",
            images: ["https://images.dog.ceo/breeds/husky/n02110185_100.jpg", "https://images.dog.ceo/breeds/husky/n02109961_100.jpg"],
            healthStatus: "已完成疫苗接种，绝育",
            adoptionRequirements: ["有固定住所", "喜欢户外活动", "有经验优先"],
            isAvailable: true,
            createdAt: Date().addingTimeInterval(-86400 * 6),
            tags: ["活泼", "独立", "聪明"],
            shelterId: "shelter_006"
        )
    ]
}

extension User {
    static let mockData = User(
        id: "user-001",
        phone: "138****8888",
        nickname: "爱心领养者",
        avatar: nil,
        bio: "喜欢小动物,希望给它们一个温暖的家",
        location: "上海",
        createdAt: Date().addingTimeInterval(-86400 * 100),
        updatedAt: Date(),
        preferences: UserPreferences(
            species: nil,
            ageMin: nil,
            ageMax: nil,
            gender: nil,
            personalityTraits: [],
            activityLevel: nil,
            livingCondition: nil
        )
    )
}

extension AdoptionApplication {
    static let mockData: [AdoptionApplication] = [
        AdoptionApplication(
            id: "app-001",
            petId: "pet-001",
            userId: "user-001",
            userName: "爱心领养者",
            userPhone: "138****8888",
            livingCondition: "两室一厅公寓",
            experience: "有过养猫经验",
            reason: "希望给小白一个温暖的家",
            status: .pending,
            createdAt: Date().addingTimeInterval(-86400 * 5),
            updatedAt: Date(),
            reviewedAt: nil,
            reviewerNote: nil,
            petName: "小白"
        )
    ]
}

extension JournalEntry {
    static let mockData: [JournalEntry] = [
        JournalEntry(
            id: "journal-001",
            userId: "user-001",
            petId: "pet-001",
            petName: "小白",
            petImage: "https://images.unsplash.com/photo-1573865526739-10659fec78a5?w=200",
            content: "今天小白第一次在家里探索,对新环境很好奇!😺",
            images: ["https://images.unsplash.com/photo-1573865526739-10659fec78a5?w=400"],
            location: "上海",
            createdAt: Date().addingTimeInterval(-86400),
            likes: 42,
            comments: [
                JournalComment(
                    id: "comment-001",
                    userId: "user-002",
                    userName: "小猫咪爱好者",
                    userAvatar: nil,
                    content: "太可爱了!",
                    createdAt: Date().addingTimeInterval(-43200)
                )
            ],
            tags: ["首次探索", "新家"]
        ),
        JournalEntry(
            id: "journal-002",
            userId: "user-001",
            petId: "pet-001",
            petName: "小白",
            petImage: "https://images.unsplash.com/photo-1573865526739-10659fec78a5?w=200",
            content: "小白已经完全适应新家了,每天都会在窗台上晒太阳☀️",
            images: ["https://images.unsplash.com/photo-1573865526739-10659fec78a5?w=400"],
            location: "上海",
            createdAt: Date().addingTimeInterval(-86400 * 7),
            likes: 128,
            comments: [],
            tags: ["适应", "晒太阳"]
        )
    ]
}
