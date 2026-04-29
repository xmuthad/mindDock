# MindDock - 智能收藏应用

## 项目概述

MindDock 是一款优雅的收藏类应用，支持保存和整理来自不同平台的内容：
- 📄 网页文章和内容
- 🎬 Bilibili（哔哩哔哩）文章
- 📕 小红书笔记

应用会自动抓取原文内容、截图和图片，为你打造完整的离线阅读体验。

## ✨ 核心特性

### 内容收藏
- **智能提取**：自动识别并提取网页正文内容
- **截图保存**：长文章一键截图，完整保留页面内容
- **图片下载**：自动下载文章中的图片到本地
- **多平台支持**：支持网页、B站、小红书等多种内容源

### 内容管理
- **来源筛选**：按内容来源快速筛选
- **收藏夹**：标记重要收藏，方便查阅
- **搜索**：快速找到需要的收藏
- **分享**：一键分享到其他应用

### 用户体验
- **流畅动画**：精心设计的过渡动画
- **下拉刷新**：轻松更新收藏列表
- **滑动操作**：左滑快速删除
- **离线访问**：所有内容本地存储，无网也能看

## 🛠 技术栈

| 分类 | 技术 |
|------|------|
| **框架** | Flutter 3.0+ |
| **状态管理** | flutter_bloc (BLoC 模式) |
| **本地存储** | sqflite (SQLite) |
| **网络爬取** | http + html |
| **网页截图** | flutter_inappwebview |
| **分享** | share_plus |
| **链接跳转** | url_launcher |
| **日期格式化** | intl |

## 📁 项目结构

```
lib/
├── main.dart                        # 应用入口，初始化数据库和 BLoC
├── app.dart                         # 主应用组件和导航
├── config/
│   └── theme.dart                  # Material 3 主题配置
├── models/
│   └── collection.dart             # 收藏数据模型
├── repositories/
│   └── collection_repository.dart  # 数据仓库层
├── services/
│   ├── database_service.dart        # SQLite 数据库服务
│   ├── article_fetcher_service.dart # 文章内容抓取服务
│   └── web_screenshot_service.dart  # 网页截图服务
├── blocs/
│   └── collection/
│       ├── collection_bloc.dart    # 收藏业务逻辑
│       ├── collection_event.dart    # BLoC 事件定义
│       └── collection_state.dart    # BLoC 状态定义
├── screens/
│   ├── home_screen.dart            # 首页（全部收藏）
│   ├── favorites_screen.dart        # 收藏夹页面
│   ├── settings_screen.dart         # 设置页面
│   └── collection_detail_screen.dart # 收藏详情页面
└── widgets/
    ├── collection_card.dart         # 收藏卡片组件
    ├── source_badge.dart           # 来源标签组件
    ├── add_collection_sheet.dart    # 添加收藏底部表单
    ├── empty_state.dart            # 空状态组件
    └── error_boundary.dart         # 全局错误边界
```

## 🚀 快速开始

### 环境要求

- Flutter SDK 3.0+
- Dart SDK 3.0+
- Xcode 14.0+ (iOS/macOS 开发)
- iOS 12.0+ / macOS 10.15+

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

## 🎨 截图预览

### 添加收藏
支持多种内容源，自动提取标题、作者和正文内容。

### 截图功能
智能识别页面高度，完整截取长文章内容。

### 收藏管理
来源筛选、收藏标记、下拉刷新、滑动删除。

## 🔧 开发指南

### 添加新的内容源

1. 在 `models/collection.dart` 的 `SourceType` 枚举中添加新来源
2. 在 `services/article_fetcher_service.dart` 中添加对应的抓取逻辑
3. 在 `config/theme.dart` 中添加新来源的颜色配置
4. 更新 `widgets/source_badge.dart` 添加新来源的图标和标签

### 添加新的服务

1. 在 `services/` 目录下创建新的服务类
2. 在 `repositories/collection_repository.dart` 中添加调用接口
3. 在对应的 BLoC 中添加新的事件和状态处理

## 📝 更新日志

### v1.1.0
- ✨ 新增智能截图功能，自动识别页面高度
- ✨ 新增移动端网站 UA 支持，兼容微信、微博等
- ✨ 新增全局错误边界，提升稳定性
- 🐛 修复收藏夹加载逻辑
- 🐛 修复 URL 验证问题
- 🐛 修复空安全问题
- ⚡ 优化截图重试机制
- ⚡ 优化下拉刷新体验

### v1.0.0
- ✨ 初始版本发布
- ✨ 支持网页、B站、小红书内容收藏
- ✨ SQLite 本地存储
- ✨ BLoC 状态管理

## 📄 许可证

MIT License

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！
