# Kindred Paws 🐾

一款基于iOS的宠物领养应用,通过AI智能匹配帮助用户找到理想的宠物伙伴。

## 功能特色

### 🏠 领养中心
- 浏览可领养宠物列表,支持多维度筛选
- 查看宠物详细信息(照片、描述、健康状况、领养要求)
- 实时搜索功能
- 收藏/关注心仪宠物

### 💕 缘分匹配
- AI智能匹配推荐,基于用户偏好和历史行为
- 匹配度评分展示,解释推荐理由
- 滑动卡片交互,直观选择喜欢/跳过
- 偏好设置(品种、年龄、性格特征等)

### 📖 爪爪日志
- 记录领养后的宠物成长历程
- 上传宠物照片和日常动态
- 互动功能(点赞、评论)
- 成长时间线展示

### 👤 个人中心
- 用户注册/登录(手机号验证码/匿名登录)
- 个人资料管理(头像、昵称、简介)
- 领养申请管理(提交、进度跟踪、历史记录)
- 消息通知和设置

## 技术栈

- **开发语言**: Swift 5.9+
- **UI框架**: SwiftUI
- **最低版本**: iOS 16.0+
- **架构模式**: MVVM
- **后端服务**: 腾讯云CloudBase(开发中)
- **AI服务**: 腾讯云AI服务(开发中)

## 项目结构

```
Kindred Paws/
├── Kindred Paws/
│   ├── App/
│   │   ├── Kindred_PawsApp.swift          # 应用入口
│   │   └── AppDelegate.swift               # 通知和生命周期管理
│   ├── Models/
│   │   ├── Pet.swift                       # 宠物数据模型
│   │   ├── User.swift                      # 用户数据模型
│   │   ├── AdoptionApplication.swift       # 领养申请模型
│   │   ├── JournalEntry.swift              # 日志条目模型
│   │   └── MatchPreference.swift           # 匹配偏好模型
│   ├── ViewModels/
│   │   ├── PetListViewModel.swift          # 宠物列表状态管理
│   │   ├── MatchViewModel.swift            # AI匹配逻辑
│   │   ├── JournalViewModel.swift          # 日志管理
│   │   └── UserProfileViewModel.swift      # 用户信息管理
│   ├── Views/
│   │   ├── Tab/
│   │   │   └── MainTabView.swift           # 主Tab导航
│   │   ├── AdoptionCenter/                 # 领养中心页面
│   │   ├── Matching/                       # 缘分匹配页面
│   │   ├── Journal/                        # 爪爪日志页面
│   │   ├── Profile/                        # 个人中心页面
│   │   └── Components/                     # 通用组件
│   ├── Services/
│   │   ├── CloudBaseService.swift          # CloudBase SDK封装
│   │   ├── AIService.swift                 # AI服务调用
│   │   ├── AuthService.swift              # 用户认证
│   │   ├── StorageService.swift            # 文件存储
│   │   └── NotificationService.swift       # 推送通知
│   └── Utils/
│       ├── Constants.swift                 # 常量定义
│       └── Extensions.swift                 # 扩展方法
└── Kindred Paws.xcodeproj/
```

## 设计风格

- **主色调**: 温暖的橙色系 (#FF9F43, #FF8C42, #FF6B6B)
- **背景色**: 柔和的米白色和灰色调
- **字体**: 系统默认PingFang SC
- **设计语言**: 圆润、温暖、亲和

## 开发状态

当前应用已完成基础框架和所有核心UI开发:

- ✅ 数据模型定义
- ✅ 服务层架构
- ✅ ViewModel状态管理
- ✅ 领养中心页面
- ✅ 缘分匹配页面
- ✅ 爪爪日志页面
- ✅ 个人中心页面
- ✅ Tab导航集成
- ✅ 模拟数据展示

### 待集成功能

- ⏳ 腾讯云CloudBase SDK集成
- ⏳ 腾讯云AI服务集成
- ⏳ 实际数据库连接
- ⏳ 图片上传功能
- ⏳ 推送通知配置
- ⏳ 微信登录集成
- ⏳ 云函数部署

## 运行项目

### 前置要求
- Xcode 15.0+
- iOS 16.0+ 模拟器或真机
- macOS 14.0+

### 安装步骤
1. 克隆或下载项目代码
2. 使用Xcode打开 `Kindred Paws.xcodeproj`
3. 选择目标设备(iPhone模拟器)
4. 点击运行按钮(⌘R)

### 配置CloudBase
1. 在腾讯云创建CloudBase环境
2. 获取环境ID和区域
3. 在 `Utils/Constants.swift` 中配置:
   ```swift
   static let cloudBaseEnvId = "your-env-id"
   static let cloudBaseRegion = "ap-shanghai"
   ```
4. 集成CloudBase SDK(开发中)

## 主要特性

### MVVM架构
采用Model-View-ViewModel架构模式,实现清晰的关注点分离和高效的数据流管理。

### 响应式UI
使用SwiftUI的声明式UI和响应式数据流,实现流畅的用户体验。

### 异步处理
全面采用Swift的`async/await`处理异步操作,代码简洁易读。

### 本地匹配算法
实现了基于用户偏好和宠物特征的本地匹配算法,支持实时推荐。

## 贡献指南

欢迎贡献代码、报告问题或提出建议!

## 许可证

本项目仅供学习和交流使用。

## 联系方式

如有问题或建议,请通过以下方式联系:
- 创建Issue
- 发送Pull Request

---

用爱连接每一个生命 ❤️
