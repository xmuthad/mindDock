# MindDock - 智能收藏应用

## 项目概述

MindDock 是一款优雅的个人收藏管理应用，支持保存和整理来自不同平台的内容：
- 📄 网页文章和内容
- 🎬 Bilibili（哔哩哔哩）文章
- 📕 小红书笔记

应用支持标签分类、数据统计、导入导出，为你打造完整的离线收藏体验。

## ✨ 核心特性

### 内容收藏
- **多平台支持**：支持网页、B站、小红书等多种内容源
- **截图保存**：长文章一键截图，完整保留页面内容
- **图片下载**：自动保存文章图片到本地
- **标签分类**：为收藏添加自定义颜色标签

### 内容管理
- **筛选排序**：按来源、标签筛选，支持多种排序方式
- **搜索功能**：快速搜索收藏标题和内容
- **收藏标记**：标记重要收藏，方便查阅
- **编辑功能**：随时编辑已保存的收藏

### 导入导出
- **JSON 导出**：完整导出收藏数据
- **Markdown 导出**：适合文档整理
- **纯文本导出**：简单分享
- **JSON 导入**：支持从备份恢复

### 数据统计
- **总览统计**：收藏总数、收藏数
- **趋势分析**：今日/本周/本月新增
- **分布图表**：来源分布、内容类型分布

### 用户体验
- 🌙 **深色模式**：支持浅色/深色主题切换
- 📱 **离线访问**：所有内容本地存储，无网也能看
- 🔍 **图片缩放**：截图和图片支持缩放查看
- ⚡ **流畅动画**：精心设计的过渡动画

## 🛠 技术栈

| 分类 | 技术 |
|------|------|
| **框架** | Flutter 3.x |
| **语言** | Dart 3.x |
| **状态管理** | flutter_bloc (BLoC 模式) |
| **本地存储** | sqflite (SQLite) |
| **文件存储** | path_provider |
| **分享** | share_plus |
| **文件选择** | file_picker |
| **链接跳转** | url_launcher |
| **日期格式化** | intl |

## 📁 项目结构

```
lib/
├── main.dart                           # 应用入口
├── app.dart                            # 主应用组件和导航
├── config/
│   └── theme.dart                     # Material 3 主题配置（浅色/深色）
├── models/
│   ├── collection.dart                 # 收藏数据模型
│   ├── tag.dart                       # 标签模型
│   ├── sort_type.dart                 # 排序类型
│   └── collection_stats.dart           # 统计数据模型
├── repositories/
│   └── collection_repository.dart      # 数据仓库层
├── services/
│   ├── database_service.dart           # SQLite 数据库服务
│   └── export_service.dart            # 导入导出服务
├── blocs/
│   ├── collection/
│   │   ├── collection_bloc.dart       # 收藏业务逻辑
│   │   ├── collection_event.dart       # BLoC 事件定义
│   │   └── collection_state.dart       # BLoC 状态定义
│   ├── statistics/
│   │   ├── statistics_bloc.dart       # 统计业务逻辑
│   │   ├── statistics_event.dart
│   │   └── statistics_state.dart
│   └── theme/
│       ├── theme_bloc.dart            # 主题切换
│       ├── theme_event.dart
│       └── theme_state.dart
├── screens/
│   ├── home_screen.dart               # 首页（全部收藏）
│   ├── favorites_screen.dart            # 收藏夹页面
│   ├── settings_screen.dart            # 设置页面
│   ├── statistics_screen.dart           # 统计页面
│   ├── collection_detail_screen.dart    # 收藏详情页面
│   └── edit_collection_screen.dart     # 编辑收藏页面
└── widgets/
    ├── collection_card.dart            # 收藏卡片组件
    ├── collection_list_view.dart        # 收藏列表组件
    ├── source_badge.dart               # 来源标签组件
    ├── add_collection_sheet.dart       # 添加收藏底部表单
    ├── tag_widgets.dart                # 标签组件
    ├── empty_state.dart                # 空状态组件
    └── error_boundary.dart             # 全局错误边界
```

## 🚀 快速开始

### 环境要求

- Flutter SDK 3.x+
- Dart SDK 3.x+
- Xcode 14.0+ (iOS/macOS 开发)
- iOS 12.0+ / macOS 10.14+

### 安装依赖

```bash
cd mindDock
flutter pub get
```

### 运行应用

```bash
# macOS
flutter run -d macos

# iOS 模拟器
flutter run -d "iPhone 17 Pro"

# Chrome Web
flutter run -d chrome
```

### 构建发布

```bash
# macOS 发布版
flutter build macos --release

# iOS 发布版
flutter build ios --release --no-codesign

# iOS 模拟器版
flutter build ios --simulator --no-codesign
```

## 🎨 功能预览

### 收藏管理
- 添加来自 Web、Bilibili、小红书的收藏
- 编辑收藏标题、内容、URL
- 删除收藏（自动清理关联文件）

### 标签系统
- 创建自定义颜色标签
- 为收藏添加/移除标签
- 按标签筛选收藏

### 数据统计
- 查看总收藏数和收藏数
- 了解收藏趋势（今日/本周/本月）
- 来源分布和内容类型分布

### 深色模式
- 设置 → Appearance → Dark Mode 切换

## 🔧 开发指南

### 添加新的内容源

1. 在 `models/collection.dart` 的 `SourceType` 枚举中添加新来源
2. 在 `config/theme.dart` 中添加新来源的颜色配置
3. 更新 `widgets/source_badge.dart` 添加新来源的图标和标签

### 添加新的 BLoC

1. 在 `blocs/` 目录下创建新的 BLoC 文件夹
2. 创建 event、state、bloc 三个文件
3. 在 `app.dart` 中注册 BlocProvider

## 📝 更新日志

### v1.2.0
- ✨ 新增编辑收藏功能
- ✨ 新增数据统计页面
- ✨ 新增深色模式支持
- ✨ 新增导入 URL 重复检查
- ✨ 新增删除收藏时自动清理文件
- ⚡ 优化截图预览支持缩放

### v1.1.0
- ✨ 新增标签系统
- ✨ 新增导入导出功能（JSON/Markdown/文本）
- ✨ 新增截图预览功能
- 🐛 修复多项 bug

### v1.0.0
- ✨ 初始版本发布
- ✨ 支持网页、B站、小红书内容收藏
- ✨ SQLite 本地存储
- ✨ BLoC 状态管理

## 📄 许可证

MIT License

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！
