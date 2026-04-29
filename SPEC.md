# MindDock - Specification Document

## 1. Project Overview

- **Project Name**: MindDock
- **Bundle Identifier**: com.minddock.app
- **Core Functionality**: A collection app that allows users to save web page text content, Bilibili articles, and Xiaohongshu (Little Red Book) content for later reading.
- **Target Users**: Users who want to organize and save online content from multiple platforms
- **iOS Version Support**: iOS 12.0+
- **macOS Version Support**: macOS 10.15+

---

## 2. UI/UX Specification

### Screen Structure

1. **Home Screen** - Main screen with tabbed navigation
2. **Add Collection Screen** - Modal bottom sheet for adding new content
3. **Collection Detail Screen** - View full content of a saved item
4. **Settings Screen** - App settings (placeholder for future)

### Navigation Structure
- Bottom Navigation Bar with 3 tabs:
  - All Collections (home icon)
  - Favorites (heart icon)
  - Settings (gear icon)
- Modal bottom sheet for adding new content (FAB button)

### Screen Hierarchy
```
App
├── Home Screen (Tab 1 - All)
│   ├── Collection List (filterable by source)
│   └── Collection Detail Screen (push)
├── Favorites Screen (Tab 2 - Favorites)
│   └── Collection Detail Screen (push)
├── Settings Screen (Tab 3 - Settings)
└── Add Collection (Modal Bottom Sheet)
```

### Visual Design

#### Color Palette
- **Primary**: #6366F1 (Indigo)
- **Primary Variant**: #4F46E5 (Darker Indigo)
- **Secondary**: #F59E0B (Amber)
- **Background**: #F9FAFB (Light Gray)
- **Surface**: #FFFFFF (White)
- **Error**: #EF4444 (Red)
- **On Primary**: #FFFFFF (White)
- **On Background**: #111827 (Near Black)
- **On Surface**: #374151 (Dark Gray)
- **Text Secondary**: #6B7280 (Gray)

#### Platform Colors
- **Bilibili**: #00A1D6 (Pink/Blue)
- **Xiaohongshu**: #FF2442 (Red)

#### Typography
- **Font Family**: SF Pro (system default)
- **Heading 1**: 24px, Bold, #111827
- **Heading 2**: 20px, SemiBold, #111827
- **Body**: 16px, Regular, #374151
- **Body Small**: 14px, Regular, #6B7280
- **Caption**: 12px, Regular, #9CA3AF

#### Spacing System (8pt grid)
- **xs**: 4px
- **sm**: 8px
- **md**: 16px
- **lg**: 24px
- **xl**: 32px
- **xxl**: 48px

### Widget Specifications

#### Collection Card
- Height: Auto (content-based)
- Padding: 16px
- Border Radius: 12px
- Background: White
- Shadow: 0px 1px 3px rgba(0,0,0,0.1)
- Contains:
  - Source badge (platform icon + name, 8px padding, rounded)
  - Title (Heading 2, max 2 lines, ellipsis)
  - Content preview (Body, max 3 lines, ellipsis)
  - Timestamp (Caption, bottom-right)
  - Favorite icon (top-right, 24x24)

#### Source Badge
- Padding: 4px horizontal, 2px vertical
- Border Radius: 6px
- Font: Caption, Bold
- Colors by platform:
  - Web: #6B7280 background, #FFFFFF text
  - Bilibili: #00A1D6 background, #FFFFFF text
  - Xiaohongshu: #FF2442 background, #FFFFFF text

#### Floating Action Button
- Size: 56x56px
- Background: Primary (#6366F1)
- Icon: Plus, 24px, White
- Shadow: 0px 4px 12px rgba(99, 102, 241, 0.4)

#### Bottom Sheet (Add Collection)
- Border Radius: 24px (top corners)
- Background: White
- Handle: 40px width, 4px height, #D1D5DB, centered
- Content padding: 24px
- Options:
  - Web Page (icon: language, label: "Web Page")
  - Bilibili Article (icon: video, label: "Bilibili Article")
  - Xiaohongshu (icon: book, label: "Xiaohongshu")

#### Empty State
- Icon: 80x80px, #D1D5DB
- Title: Heading 2, #374151
- Subtitle: Body, #6B7280
- Centered vertically

---

## 3. Functionality Specification

### Core Features

#### F1: Add Web Page Collection (Priority: High)
- User taps FAB → selects "Web Page"
- Input fields:
  - URL (required, validated)
  - Title (optional, auto-fetched if empty)
  - Content (required, multi-line text area)
- Save action stores to local database

#### F2: Add Bilibili Article Collection (Priority: High)
- User taps FAB → selects "Bilibili Article"
- Input fields:
  - Article URL (required)
  - Title (optional)
  - Notes (optional, multi-line)
- Extract article ID from URL

#### F3: Add Xiaohongshu Collection (Priority: High)
- User taps FAB → selects "Xiaohongshu"
- Input fields:
  - Note URL (required)
  - Title (optional)
  - Notes (optional)
- Extract note ID from URL

#### F4: View All Collections (Priority: High)
- Display all collections sorted by creation date (newest first)
- Pull-to-refresh functionality
- Filter by source type (All, Web, Bilibili, Xiaohongshu)

#### F5: Favorite/Unfavorite Collection (Priority: Medium)
- Tap heart icon to toggle favorite status
- Heart icon fills when favorited
- Favorites tab shows only favorited items

#### F6: Delete Collection (Priority: Medium)
- Swipe left on card to reveal delete action
- Confirmation dialog before deletion
- Soft delete (mark as deleted, not physically removed)

#### F7: View Collection Detail (Priority: High)
- Tap card to open detail screen
- Full content displayed
- Share button in app bar
- Delete button in app bar

### User Interactions
- Tap: Select/open items
- Long press: Show context menu (future)
- Swipe left: Delete action
- Pull down: Refresh list
- FAB tap: Open add collection sheet

### Data Handling

#### Local Storage (SQLite)
- Database name: minddock.db
- Table: collections
  - id (INTEGER PRIMARY KEY AUTOINCREMENT)
  - source_type (TEXT: 'web', 'bilibili', 'xiaohongshu')
  - url (TEXT)
  - title (TEXT)
  - content (TEXT)
  - is_favorite (INTEGER: 0 or 1)
  - created_at (TEXT: ISO8601)
  - updated_at (TEXT: ISO8601)

### State Management
- **Approach**: BLoC (Business Logic Component) pattern
- **Packages**:
  - flutter_bloc: ^8.1.3
  - equatable: ^2.0.5

### Error Handling
- Network errors: Show snackbar with retry option
- Database errors: Show error dialog, log to console
- Validation errors: Inline error messages below fields
- Empty states: Friendly illustration with action button

---

## 4. Technical Specification

### Required Packages
```yaml
dependencies:
  flutter_bloc: ^8.1.3
  equatable: ^2.0.5
  sqflite: ^2.3.0
  path: ^1.8.3
  intl: ^0.19.0
  share_plus: ^7.2.1
  url_launcher: ^6.2.1

dev_dependencies:
  flutter_lints: ^3.0.1
```

### Project Structure
```
lib/
├── main.dart
├── app.dart
├── config/
│   └── theme.dart
├── models/
│   └── collection.dart
├── repositories/
│   └── collection_repository.dart
├── services/
│   └── database_service.dart
├── blocs/
│   ├── collection/
│   │   ├── collection_bloc.dart
│   │   ├── collection_event.dart
│   │   └── collection_state.dart
│   └── tab/
│       └── tab_bloc.dart
├── screens/
│   ├── home_screen.dart
│   ├── favorites_screen.dart
│   ├── settings_screen.dart
│   └── collection_detail_screen.dart
└── widgets/
    ├── collection_card.dart
    ├── source_badge.dart
    ├── add_collection_sheet.dart
    └── empty_state.dart
```

### Platform Channels
- None required for initial version

### Navigation
- Standard Navigator 1.0 with named routes
- Modal bottom sheet for add collection

### Asset Requirements
- App icon: 1024x1024px (generate all sizes)
- Platform icons: Built-in Material/Cupertino icons
- Empty state illustration: Built with Flutter widgets

---

## 5. Implementation Notes

### Database Schema
```sql
CREATE TABLE collections (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  source_type TEXT NOT NULL,
  url TEXT,
  title TEXT,
  content TEXT,
  is_favorite INTEGER DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE INDEX idx_source_type ON collections(source_type);
CREATE INDEX idx_is_favorite ON collections(is_favorite);
CREATE INDEX idx_created_at ON collections(created_at);
```

### Sample Data (for testing)
```dart
final sampleCollections = [
  Collection(
    sourceType: 'web',
    title: 'Flutter Best Practices',
    content: 'Important tips for Flutter development...',
    url: 'https://flutter.dev',
    createdAt: DateTime.now(),
  ),
  Collection(
    sourceType: 'bilibili',
    title: '2024 Tech Trends',
    content: 'Video article about technology trends...',
    url: 'https://bilibili.com/article/123',
    createdAt: DateTime.now().subtract(Duration(days: 1)),
  ),
  Collection(
    sourceType: 'xiaohongshu',
    title: 'Travel Guide to Japan',
    content: 'Amazing places to visit in Japan...',
    url: 'https://xiaohongshu.com/note/456',
    createdAt: DateTime.now().subtract(Duration(days: 2)),
  ),
];
```
