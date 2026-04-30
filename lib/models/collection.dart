import 'package:equatable/equatable.dart';

enum SourceType { web, bilibili, xiaohongshu }

enum ContentType { text, screenshot, html }

class Collection extends Equatable {
  final int? id;
  final SourceType sourceType;
  final String? url;
  final String title;
  final String content;
  final String? htmlContent;
  final String? screenshotPath;
  final List<String> imagePaths;
  final ContentType contentType;
  final bool isFavorite;
  final List<int> tagIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Collection({
    this.id,
    required this.sourceType,
    this.url,
    required this.title,
    required this.content,
    this.htmlContent,
    this.screenshotPath,
    this.imagePaths = const [],
    this.contentType = ContentType.text,
    this.isFavorite = false,
    this.tagIds = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Collection copyWith({
    int? id,
    SourceType? sourceType,
    String? url,
    String? title,
    String? content,
    String? htmlContent,
    String? screenshotPath,
    List<String>? imagePaths,
    ContentType? contentType,
    bool? isFavorite,
    List<int>? tagIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Collection(
      id: id ?? this.id,
      sourceType: sourceType ?? this.sourceType,
      url: url ?? this.url,
      title: title ?? this.title,
      content: content ?? this.content,
      htmlContent: htmlContent ?? this.htmlContent,
      screenshotPath: screenshotPath ?? this.screenshotPath,
      imagePaths: imagePaths ?? this.imagePaths,
      contentType: contentType ?? this.contentType,
      isFavorite: isFavorite ?? this.isFavorite,
      tagIds: tagIds ?? this.tagIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'source_type': sourceType.name,
      'url': url,
      'title': title,
      'content': content,
      'html_content': htmlContent,
      'screenshot_path': screenshotPath,
      'image_paths': imagePaths.join('|'),
      'content_type': contentType.name,
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Collection.fromMap(Map<String, dynamic> map) {
    final imagePathsStr = map['image_paths'] as String?;
    return Collection(
      id: map['id'] as int?,
      sourceType: SourceType.values.firstWhere(
        (e) => e.name == map['source_type'],
        orElse: () => SourceType.web,
      ),
      url: map['url'] as String?,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      htmlContent: map['html_content'] as String?,
      screenshotPath: map['screenshot_path'] as String?,
      imagePaths: imagePathsStr?.isNotEmpty == true
          ? imagePathsStr!.split('|')
          : [],
      contentType: ContentType.values.firstWhere(
        (e) => e.name == map['content_type'],
        orElse: () => ContentType.text,
      ),
      isFavorite: (map['is_favorite'] as int?) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  String get sourceDisplayName {
    switch (sourceType) {
      case SourceType.web:
        return 'Web';
      case SourceType.bilibili:
        return 'Bilibili';
      case SourceType.xiaohongshu:
        return 'Xiaohongshu';
    }
  }

  bool get hasScreenshot => screenshotPath != null && screenshotPath!.isNotEmpty;

  bool get hasImages => imagePaths.isNotEmpty;

  bool get hasHtmlContent => htmlContent != null && htmlContent!.isNotEmpty;

  @override
  List<Object?> get props => [
        id,
        sourceType,
        url,
        title,
        content,
        htmlContent,
        screenshotPath,
        imagePaths,
        contentType,
        isFavorite,
        tagIds,
        createdAt,
        updatedAt,
      ];
}
