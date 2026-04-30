import 'package:flutter_test/flutter_test.dart';
import 'package:mind_dock/models/collection.dart';

void main() {
  group('Collection Model', () {
    test('should create Collection with required fields', () {
      final now = DateTime.now();
      final collection = Collection(
        sourceType: SourceType.web,
        title: 'Test Title',
        content: 'Test Content',
        createdAt: now,
        updatedAt: now,
      );

      expect(collection.title, 'Test Title');
      expect(collection.content, 'Test Content');
      expect(collection.sourceType, SourceType.web);
      expect(collection.isFavorite, false);
      expect(collection.tagIds, isEmpty);
      expect(collection.imagePaths, isEmpty);
    });

    test('should create Collection with all fields', () {
      final now = DateTime.now();
      final collection = Collection(
        id: 1,
        sourceType: SourceType.bilibili,
        url: 'https://bilibili.com/video/123',
        title: 'Test Title',
        content: 'Test Content',
        htmlContent: '<html>Test</html>',
        screenshotPath: '/path/to/screenshot.png',
        imagePaths: ['/path/to/image1.png', '/path/to/image2.png'],
        contentType: ContentType.screenshot,
        isFavorite: true,
        tagIds: [1, 2, 3],
        createdAt: now,
        updatedAt: now,
      );

      expect(collection.id, 1);
      expect(collection.url, 'https://bilibili.com/video/123');
      expect(collection.htmlContent, '<html>Test</html>');
      expect(collection.screenshotPath, '/path/to/screenshot.png');
      expect(collection.imagePaths.length, 2);
      expect(collection.contentType, ContentType.screenshot);
      expect(collection.isFavorite, true);
      expect(collection.tagIds.length, 3);
    });

    test('should support equality', () {
      final now = DateTime.now();
      final collection1 = Collection(
        id: 1,
        sourceType: SourceType.web,
        title: 'Test',
        content: 'Content',
        createdAt: now,
        updatedAt: now,
      );
      final collection2 = Collection(
        id: 1,
        sourceType: SourceType.web,
        title: 'Test',
        content: 'Content',
        createdAt: now,
        updatedAt: now,
      );

      expect(collection1, equals(collection2));
    });

    test('copyWith should create new instance with updated fields', () {
      final now = DateTime.now();
      final original = Collection(
        id: 1,
        sourceType: SourceType.web,
        title: 'Original Title',
        content: 'Original Content',
        createdAt: now,
        updatedAt: now,
      );

      final copied = original.copyWith(
        title: 'New Title',
        isFavorite: true,
      );

      expect(copied.id, 1);
      expect(copied.title, 'New Title');
      expect(copied.content, 'Original Content');
      expect(copied.isFavorite, true);
      expect(original.title, 'Original Title');
      expect(original.isFavorite, false);
    });

    test('toMap should convert to map correctly', () {
      final now = DateTime.now();
      final collection = Collection(
        id: 1,
        sourceType: SourceType.web,
        url: 'https://example.com',
        title: 'Test',
        content: 'Content',
        contentType: ContentType.text,
        isFavorite: true,
        createdAt: now,
        updatedAt: now,
      );

      final map = collection.toMap();

      expect(map['id'], 1);
      expect(map['source_type'], 'web');
      expect(map['url'], 'https://example.com');
      expect(map['title'], 'Test');
      expect(map['content'], 'Content');
      expect(map['content_type'], 'text');
      expect(map['is_favorite'], 1);
    });

    test('fromMap should create from map correctly', () {
      final now = DateTime.now();
      final map = {
        'id': 1,
        'source_type': 'bilibili',
        'url': 'https://bilibili.com/video/123',
        'title': 'Test Title',
        'content': 'Test Content',
        'html_content': null,
        'screenshot_path': null,
        'image_paths': null,
        'content_type': 'text',
        'is_favorite': 1,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      final collection = Collection.fromMap(map);

      expect(collection.id, 1);
      expect(collection.sourceType, SourceType.bilibili);
      expect(collection.url, 'https://bilibili.com/video/123');
      expect(collection.title, 'Test Title');
      expect(collection.isFavorite, true);
    });

    test('hasScreenshot should return true when screenshotPath exists', () {
      final now = DateTime.now();
      final collection = Collection(
        sourceType: SourceType.web,
        title: 'Test',
        content: 'Content',
        screenshotPath: '/path/to/screenshot.png',
        createdAt: now,
        updatedAt: now,
      );

      expect(collection.hasScreenshot, true);
    });

    test('hasScreenshot should return false when screenshotPath is null', () {
      final now = DateTime.now();
      final collection = Collection(
        sourceType: SourceType.web,
        title: 'Test',
        content: 'Content',
        createdAt: now,
        updatedAt: now,
      );

      expect(collection.hasScreenshot, false);
    });

    test('hasImages should return true when imagePaths is not empty', () {
      final now = DateTime.now();
      final collection = Collection(
        sourceType: SourceType.web,
        title: 'Test',
        content: 'Content',
        imagePaths: ['/path/to/image.png'],
        createdAt: now,
        updatedAt: now,
      );

      expect(collection.hasImages, true);
    });
  });

  group('SourceType', () {
    test('should have correct values', () {
      expect(SourceType.values.length, 3);
      expect(SourceType.web.name, 'web');
      expect(SourceType.bilibili.name, 'bilibili');
      expect(SourceType.xiaohongshu.name, 'xiaohongshu');
    });
  });

  group('ContentType', () {
    test('should have correct values', () {
      expect(ContentType.values.length, 3);
      expect(ContentType.text.name, 'text');
      expect(ContentType.screenshot.name, 'screenshot');
      expect(ContentType.html.name, 'html');
    });
  });
}
