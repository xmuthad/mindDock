import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../models/collection.dart';
import '../models/tag.dart';

enum ExportFormat { json, markdown, text }

class ImportResult {
  final bool success;
  final Collection? collection;
  final String? errorMessage;
  final bool isDuplicate;

  const ImportResult.success(this.collection)
      : success = true,
        errorMessage = null,
        isDuplicate = false;

  const ImportResult.duplicate()
      : success = false,
        collection = null,
        errorMessage = 'Collection with this URL already exists',
        isDuplicate = true;

  const ImportResult.failure(this.errorMessage)
      : success = false,
        collection = null,
        isDuplicate = false;
}

class ExportService {
  Future<void> shareCollection(Collection collection, ExportFormat format, {List<Tag>? tags}) async {
    final content = _generateContent(collection, format, tags: tags);
    final fileName = _getFileName(collection, format);

    if (kIsWeb) {
      await _shareText(content, fileName);
    } else {
      await _shareFile(content, fileName);
    }
  }

  Future<ImportResult> importFromJson(
    String jsonContent, {
    Future<bool> Function(String url)? checkUrlExists,
  }) async {
    try {
      final data = json.decode(jsonContent) as Map<String, dynamic>;

      final title = data['title'] as String?;
      final content = data['content'] as String?;

      if (title == null || title.isEmpty) {
        return const ImportResult.failure('Invalid JSON: missing or empty "title" field');
      }
      if (content == null || content.isEmpty) {
        return const ImportResult.failure('Invalid JSON: missing or empty "content" field');
      }

      final sourceTypeStr = data['sourceType'] as String? ?? 'web';
      final sourceType = SourceType.values.firstWhere(
        (e) => e.name == sourceTypeStr,
        orElse: () => SourceType.web,
      );

      final contentTypeStr = data['contentType'] as String? ?? 'text';
      final contentType = ContentType.values.firstWhere(
        (e) => e.name == contentTypeStr,
        orElse: () => ContentType.text,
      );

      final url = data['url'] as String?;

      if (url != null && url.isNotEmpty && checkUrlExists != null) {
        final exists = await checkUrlExists(url);
        if (exists) {
          return const ImportResult.duplicate();
        }
      }

      final isFavorite = data['isFavorite'] as bool? ?? false;
      final now = DateTime.now();

      return ImportResult.success(Collection(
        sourceType: sourceType,
        url: url,
        title: title,
        content: content,
        contentType: contentType,
        isFavorite: isFavorite,
        createdAt: now,
        updatedAt: now,
      ));
    } on FormatException catch (e) {
      return ImportResult.failure('Invalid JSON format: ${e.message}');
    } catch (e) {
      return ImportResult.failure('Failed to parse JSON: $e');
    }
  }

  String _getFileName(Collection collection, ExportFormat format) {
    final sanitizedTitle = collection.title
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .toLowerCase();
    final extension = switch (format) {
      ExportFormat.json => 'json',
      ExportFormat.markdown => 'md',
      ExportFormat.text => 'txt',
    };
    return 'minddock_${sanitizedTitle}_${DateTime.now().millisecondsSinceEpoch}.$extension';
  }

  String _generateContent(Collection collection, ExportFormat format, {List<Tag>? tags}) {
    return switch (format) {
      ExportFormat.json => _toJson(collection, tags: tags),
      ExportFormat.markdown => _toMarkdown(collection, tags: tags),
      ExportFormat.text => _toText(collection),
    };
  }

  String _toJson(Collection collection, {List<Tag>? tags}) {
    final data = {
      'title': collection.title,
      'content': collection.content,
      'url': collection.url,
      'sourceType': collection.sourceType.name,
      'contentType': collection.contentType.name,
      'isFavorite': collection.isFavorite,
      'tags': tags?.map((t) => t.name).toList() ?? [],
      'createdAt': collection.createdAt.toIso8601String(),
      'updatedAt': collection.updatedAt.toIso8601String(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  String _toMarkdown(Collection collection, {List<Tag>? tags}) {
    final buffer = StringBuffer();
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');

    buffer.writeln('# ${collection.title}');
    buffer.writeln();

    if (collection.url != null && collection.url!.isNotEmpty) {
      buffer.writeln('**URL**: ${collection.url}');
      buffer.writeln();
    }

    buffer.writeln('**Source**: ${_getSourceDisplayName(collection.sourceType)}');
    buffer.writeln();

    if (tags != null && tags.isNotEmpty) {
      buffer.writeln('**Tags**: ${tags.map((t) => t.name).join(', ')}');
      buffer.writeln();
    }

    buffer.writeln('**Created**: ${dateFormat.format(collection.createdAt)}');
    buffer.writeln();

    buffer.writeln('---');
    buffer.writeln();
    buffer.writeln(collection.content);

    return buffer.toString();
  }

  String _toText(Collection collection) {
    final buffer = StringBuffer();
    buffer.writeln(collection.title);
    buffer.writeln('=' * collection.title.length);
    buffer.writeln();
    if (collection.url != null && collection.url!.isNotEmpty) {
      buffer.writeln('URL: ${collection.url}');
      buffer.writeln();
    }
    buffer.writeln(collection.content);
    return buffer.toString();
  }

  String _getSourceDisplayName(SourceType sourceType) {
    return switch (sourceType) {
      SourceType.web => 'Web',
      SourceType.bilibili => 'Bilibili',
      SourceType.xiaohongshu => '小红书',
    };
  }

  Future<void> _shareText(String content, String fileName) async {
    await Share.share(content, subject: fileName);
  }

  Future<void> _shareFile(String content, String fileName) async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(content);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: fileName,
    );
  }
}
