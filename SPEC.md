# MindDock 规格说明书

## 1. 项目概述

### 项目名称
MindDock

### 项目类型
跨平台移动应用 (iOS / macOS / Android / Web)

### 核心功能
MindDock 是一款个人收藏管理应用，帮助用户收集、整理和回顾来自不同来源（网页、Bilibili、小红书）的内容，支持标签分类、数据统计和导出功能。

### 目标用户
- 需要整理大量网络收藏的用户
- 喜欢从小红书、Bilibili 等平台保存内容的用户
- 需要对收藏进行分类和统计的用户

---

## 2. 技术规格

### 框架与语言
- **Framework**: Flutter 3.x
- **Language**: Dart 3.x
- **Min iOS Version**: 12.0
- **Min macOS Version**: 10.14

### 状态管理
- **Pattern**: BLoC (Business Logic Component)
- **Library**: flutter_bloc ^8.x

### 数据持久化
- **Database**: SQLite (sqflite)
- **File Storage**: 本地文件系统 (path_provider)

### 依赖管理
- **Manager**: Pub (pubspec.yaml)
- **Key Dependencies**:
  - flutter_bloc: 状态管理
  - sqflite: SQLite 数据库
  - path_provider: 文件路径
  - share_plus: 分享功能
  - file_picker: 文件选择
  - url_launcher: URL 打开
  - intl: 日期格式化
  - equatable: 值相等比较
  - shared_preferences: 主题偏好

---

## 3. 数据模型

### Collection (收藏)
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int? | 主键 (自增) |
| sourceType | SourceType | 来源类型 (web/bilibili/xiaohongshu) |
| url | String? | 来源 URL |
| title | String | 标题 |
| content | String | 内容/笔记 |
| htmlContent | String? | 原始 HTML |
| screenshotPath | String? | 截图文件路径 |
| imagePaths | List<String> | 图片路径列表 |
| contentType | ContentType | 内容类型 (text/screenshot/html) |
| isFavorite | bool | 是否收藏 |
| tagIds | List<int> | 标签 ID 列表 |
| createdAt | DateTime | 创建时间 |
| updatedAt | DateTime | 更新时间 |

### Tag (标签)
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int? | 主键 (自增) |
| name | String | 标签名称 |
| color | int | 颜色值 |

### 数据库表
- `collections`: 收藏主表
- `tags`: 标签表
- `collection_tags`: 收藏-标签关联表 (多对多)

---

## 4. 功能模块

### 4.1 收藏管理
- [x] 创建收藏 (手动输入 / URL 解析)
- [x] 查看收藏列表 (支持分页)
- [x] 查看收藏详情
- [x] 编辑收藏
- [x] 删除收藏 (同时清理关联文件)
- [x] 收藏/取消收藏

### 4.2 筛选与排序
- [x] 按来源筛选 (Web / Bilibili / 小红书)
- [x] 按标签筛选
- [x] 按时间排序 (最新/最旧)
- [x] 按标题排序 (A-Z / Z-A)
- [x] 搜索收藏

### 4.3 标签系统
- [x] 创建标签 (自定义名称和颜色)
- [x] 为收藏添加/移除标签
- [x] 删除标签 (同时清理关联)
- [x] 按标签筛选收藏

### 4.4 导出功能
- [x] 导出为 JSON
- [x] 导出为 Markdown
- [x] 导出为纯文本
- [x] 分享导出文件

### 4.5 导入功能
- [x] 从 JSON 文件导入
- [x] URL 重复检查
- [x] 导入结果反馈

### 4.6 数据统计
- [x] 总收藏数
- [x] 收藏数
- [x] 来源分布统计
- [x] 内容类型分布
- [x] 趋势统计 (今日/本周/本月)

### 4.7 主题
- [x] 浅色主题
- [x] 深色主题
- [x] 主题切换

### 4.8 用户界面
- [x] 底部导航 (全部/收藏/设置)
- [x] 空状态展示
- [x] 加载状态
- [x] 错误处理与重试
- [x] 截图预览与缩放
- [x] 图片预览与缩放

---

## 5. 架构设计

### 分层结构
```
lib/
├── main.dart                 # 应用入口
├── app.dart                  # 应用配置
├── config/
│   └── theme.dart           # 主题配置
├── models/                   # 数据模型
│   ├── collection.dart
│   ├── tag.dart
│   ├── sort_type.dart
│   └── collection_stats.dart
├── services/                 # 服务层
│   ├── database_service.dart
│   └── export_service.dart
├── repositories/              # 数据仓库
│   └── collection_repository.dart
├── blocs/                     # 业务逻辑
│   ├── collection/
│   │   ├── collection_bloc.dart
│   │   ├── collection_event.dart
│   │   └── collection_state.dart
│   ├── statistics/
│   │   ├── statistics_bloc.dart
│   │   ├── statistics_event.dart
│   │   └── statistics_state.dart
│   └── theme/
│       ├── theme_bloc.dart
│       ├── theme_event.dart
│       └── theme_state.dart
├── screens/                   # 页面
│   ├── home_screen.dart
│   ├── favorites_screen.dart
│   ├── settings_screen.dart
│   ├── statistics_screen.dart
│   ├── collection_detail_screen.dart
│   └── edit_collection_screen.dart
└── widgets/                    # 组件
    ├── add_collection_sheet.dart
    ├── collection_card.dart
    ├── collection_list_view.dart
    ├── empty_state.dart
    ├── source_badge.dart
    ├── tag_widgets.dart
    └── error_boundary.dart
```

### 数据流
```
UI → Event → BLoC → Repository → Service (Database/Export)
                     ↓
              State (emit)
                     ↓
                   UI
```

---

## 6. 已知限制与待优化项

### 已识别问题
1. 批量删除功能未实现
2. 收藏访问历史未记录
3. 无多语言支持
4. 无密码锁定功能
5. 无备份/恢复功能

### 性能考虑
1. 大量收藏时建议添加分页
2. 图片懒加载可优化内存使用
3. 数据库索引已优化

---

## 7. 版本历史

| 版本 | 日期 | 更新内容 |
|------|------|---------|
| 1.0.0 | - | 初始版本，支持基础收藏管理 |
| 1.1.0 | - | 添加标签系统、深色模式、导入导出 |
| 1.2.0 | - | 添加数据统计、编辑功能、文件清理 |
