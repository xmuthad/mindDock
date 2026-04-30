import 'package:flutter_test/flutter_test.dart';
import 'package:mind_dock/models/collection.dart';
import 'package:mind_dock/models/tag.dart';
import 'package:mind_dock/services/export_service.dart';

void main() {
  group('ExportService', () {
    late ExportService exportService;
    late Collection testCollection;
    late Tag testTag;

    setUp(() {
      exportService = ExportService();
      testCollection = Collection(
        id: 1,
        sourceType: SourceType.web,
        url: 'https://example.com/article',
        title: 'Test Article',
        content: 'This is test content for the article.',
        contentType: ContentType.text,
        isFavorite: true,
        createdAt: DateTime(2024, 1, 15, 10, 30),
        updatedAt: DateTime(2024, 1, 15, 10, 30),
      );
      testTag = const Tag(
        id: 1,
        name: 'Work',
        colorValue: 0xFFFF0000,
      );
    });

    group('importFromJson', () {
      test('should successfully import valid JSON', () async {
        const validJson = '''
        {
          "title": "Test Title",
          "content": "Test Content",
          "url": "https://example.com",
          "sourceType": "web",
          "contentType": "text",
          "isFavorite": false
        }
        ''';

        final result = await exportService.importFromJson(validJson);

        expect(result.success, true);
        expect(result.collection, isNotNull);
        expect(result.collection!.title, 'Test Title');
        expect(result.collection!.content, 'Test Content');
        expect(result.collection!.url, 'https://example.com');
        expect(result.collection!.sourceType, SourceType.web);
        expect(result.isDuplicate, false);
      });

      test('should return failure for missing title', () async {
        const invalidJson = '''
        {
          "content": "Test Content"
        }
        ''';

        final result = await exportService.importFromJson(invalidJson);

        expect(result.success, false);
        expect(result.errorMessage, contains('title'));
        expect(result.isDuplicate, false);
      });

      test('should return failure for missing content', () async {
        const invalidJson = '''
        {
          "title": "Test Title"
        }
        ''';

        final result = await exportService.importFromJson(invalidJson);

        expect(result.success, false);
        expect(result.errorMessage, contains('content'));
      });

      test('should return failure for invalid JSON format', () async {
        const invalidJson = 'not valid json {';

        final result = await exportService.importFromJson(invalidJson);

        expect(result.success, false);
        expect(result.errorMessage, contains('Invalid JSON'));
      });

      test('should return duplicate when URL exists', () async {
        const validJson = '''
        {
          "title": "Test Title",
          "content": "Test Content",
          "url": "https://existing.com"
        }
        ''';

        final result = await exportService.importFromJson(
          validJson,
          checkUrlExists: (url) async => true,
        );

        expect(result.success, false);
        expect(result.isDuplicate, true);
        expect(result.errorMessage, contains('already exists'));
      });

      test('should import without URL check when checkUrlExists is null', () async {
        const validJson = '''
        {
          "title": "Test Title",
          "content": "Test Content"
        }
        ''';

        final result = await exportService.importFromJson(validJson);

        expect(result.success, true);
        expect(result.collection, isNotNull);
      });

      test('should default sourceType to web for unknown type', () async {
        const validJson = '''
        {
          "title": "Test Title",
          "content": "Test Content",
          "sourceType": "unknown_type"
        }
        ''';

        final result = await exportService.importFromJson(validJson);

        expect(result.success, true);
        expect(result.collection!.sourceType, SourceType.web);
      });

      test('should default contentType to text for unknown type', () async {
        const validJson = '''
        {
          "title": "Test Title",
          "content": "Test Content",
          "contentType": "unknown_type"
        }
        ''';

        final result = await exportService.importFromJson(validJson);

        expect(result.success, true);
        expect(result.collection!.contentType, ContentType.text);
      });

      test('should parse bilibili source type correctly', () async {
        const validJson = '''
        {
          "title": "Test Title",
          "content": "Test Content",
          "sourceType": "bilibili"
        }
        ''';

        final result = await exportService.importFromJson(validJson);

        expect(result.success, true);
        expect(result.collection!.sourceType, SourceType.bilibili);
      });

      test('should parse xiaohongshu source type correctly', () async {
        const validJson = '''
        {
          "title": "Test Title",
          "content": "Test Content",
          "sourceType": "xiaohongshu"
        }
        ''';

        final result = await exportService.importFromJson(validJson);

        expect(result.success, true);
        expect(result.collection!.sourceType, SourceType.xiaohongshu);
      });
    });

    group('ExportFormat', () {
      test('should have json, markdown, and text values', () {
        expect(ExportFormat.values.length, 3);
        expect(ExportFormat.json.name, 'json');
        expect(ExportFormat.markdown.name, 'markdown');
        expect(ExportFormat.text.name, 'text');
      });
    });

    group('ImportResult', () {
      test('success result should have correct properties', () {
        final result = ImportResult.success(testCollection);

        expect(result.success, true);
        expect(result.collection, testCollection);
        expect(result.errorMessage, isNull);
        expect(result.isDuplicate, false);
      });

      test('duplicate result should have correct properties', () {
        const result = ImportResult.duplicate();

        expect(result.success, false);
        expect(result.collection, isNull);
        expect(result.errorMessage, contains('already exists'));
        expect(result.isDuplicate, true);
      });

      test('failure result should have correct properties', () {
        const result = ImportResult.failure('Test error');

        expect(result.success, false);
        expect(result.collection, isNull);
        expect(result.errorMessage, 'Test error');
        expect(result.isDuplicate, false);
      });
    });
  });
}
