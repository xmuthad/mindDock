import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;
import 'package:html/dom.dart' as dom;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'web_screenshot_service.dart';

class ArticleData {
  final String title;
  final String content;
  final String? htmlContent;
  final String? author;
  final String? description;
  final String? screenshotPath;
  final List<String> imagePaths;
  final bool isScreenshot;

  const ArticleData({
    required this.title,
    required this.content,
    this.htmlContent,
    this.author,
    this.description,
    this.screenshotPath,
    this.imagePaths = const [],
    this.isScreenshot = false,
  });
}

class FetchResult {
  final ArticleData? article;
  final String? error;
  final bool success;
  final bool isScreenshot;
  final List<String> logs;

  const FetchResult({
    this.article,
    this.error,
    required this.success,
    this.isScreenshot = false,
    this.logs = const [],
  });
}

class ArticleFetcherService {
  static final ArticleFetcherService _instance = ArticleFetcherService._internal();
  factory ArticleFetcherService() => _instance;
  ArticleFetcherService._internal();

  final WebScreenshotService _screenshotService = WebScreenshotService();
  final bool _autoScreenshotOnFailure = true;
  static const int _maxConcurrentDownloads = 3;

  bool get autoScreenshotOnFailure => _autoScreenshotOnFailure;

  Future<FetchResult> fetchArticle(
    String url, {
    bool tryScreenshotOnFailure = true,
    bool fetchImages = true,
    Function(String)? onLog,
  }) async {
    final logs = <String>[];

    void log(String message) {
      logs.add('[${DateTime.now().toIso8601String()}] $message');
      onLog?.call(message);
    }

    try {
      log('Starting to fetch article from: $url');
      log('Fetch images: $fetchImages');
      ArticleData? article;

      if (_isBilibiliUrl(url)) {
        log('Detected Bilibili URL');
        article = await _fetchBilibiliArticle(url, log, fetchImages);
      } else if (_isXiaohongshuUrl(url)) {
        log('Detected Xiaohongshu URL');
        article = await _fetchXiaohongshuArticle(url, log, fetchImages);
      } else {
        log('Detected Web URL');
        article = await _fetchWebArticle(url, log, fetchImages);
      }

      if (article.content.isNotEmpty && article.content != 'Failed to extract content') {
        log('Content extracted successfully, length: ${article.content.length}');
        log('Images downloaded: ${article.imagePaths.length}');
        return FetchResult(
          article: article,
          success: true,
          isScreenshot: false,
          logs: logs,
        );
      }

      log('Content extraction failed or empty');
      if (tryScreenshotOnFailure && _autoScreenshotOnFailure) {
        log('Attempting to capture screenshot...');
        return await _tryScreenshot(url, title: article.title, logs: logs, onLog: log);
      }

      return FetchResult(
        article: article,
        success: true,
        isScreenshot: false,
        logs: logs,
      );
    } catch (e, stackTrace) {
      log('Error fetching article: $e');
      log('Stack trace: $stackTrace');

      if (tryScreenshotOnFailure && _autoScreenshotOnFailure) {
        log('Attempting to capture screenshot due to error...');
        return await _tryScreenshot(url, logs: logs, onLog: log);
      }

      return FetchResult(
        error: 'Failed to fetch article: $e',
        success: false,
        logs: logs,
      );
    }
  }

  Future<FetchResult> _tryScreenshot(String url, {String? title, required List<String> logs, required Function(String) onLog}) async {
    try {
      onLog('Initializing screenshot capture...');
      final result = await _screenshotService.captureScreenshot(url, onLog: onLog);

      if (result.success && result.imagePath != null) {
        onLog('Screenshot captured successfully: ${result.imagePath}');
        return FetchResult(
          article: ArticleData(
            title: title ?? result.pageTitle ?? 'Web Page Screenshot',
            content: 'Content captured as screenshot',
            screenshotPath: result.imagePath,
            isScreenshot: true,
          ),
          success: true,
          isScreenshot: true,
          logs: logs,
        );
      } else {
        onLog('Screenshot failed: ${result.error}');
        return FetchResult(
          error: 'Failed to fetch content and screenshot: ${result.error}',
          success: false,
          logs: logs,
        );
      }
    } catch (e, stackTrace) {
      onLog('Screenshot error: $e');
      onLog('Stack trace: $stackTrace');
      return FetchResult(
        error: 'Failed to capture screenshot: $e',
        success: false,
        logs: logs,
      );
    }
  }

  bool _isBilibiliUrl(String url) {
    return url.contains('bilibili.com') || url.contains('b23.tv');
  }

  bool _isXiaohongshuUrl(String url) {
    return url.contains('xiaohongshu.com') ||
        url.contains('xhslink.com') ||
        url.contains('xhs.cn');
  }

  bool _isMobileOptimizedSite(String url) {
    final mobileSites = [
      'mp.weixin.qq.com',
      'm.weibo.cn',
      'tieba.baidu.com',
      'zhihu.com',
      'douban.com',
      'xiaohongshu.com',
      'xhslink.com',
      'xhs.cn',
    ];
    return mobileSites.any((site) => url.contains(site));
  }

  static const String _desktopUserAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';

  static const String _mobileUserAgent =
      'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1';

  Future<ArticleData> _fetchWebArticle(String url, Function(String) log, bool fetchImages) async {
    try {
      final isMobileSite = _isMobileOptimizedSite(url);
      final userAgent = isMobileSite ? _mobileUserAgent : _desktopUserAgent;
      log('Sending HTTP GET request with ${isMobileSite ? 'mobile' : 'desktop'} User-Agent...');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent': userAgent,
          'Accept':
              'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
          'Accept-Language': 'zh-CN,zh;q=0.9,en;q=0.8',
        },
      );

      log('HTTP response status: ${response.statusCode}');
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      log('Parsing HTML document...');
      final document = parse(response.body);

      String title = '';
      final titleElement = document.querySelector('title');
      final ogTitle = document.querySelector('meta[property="og:title"]');
      if (ogTitle != null) {
        title = ogTitle.attributes['content'] ?? '';
        log('Found title from og:title meta tag');
      } else if (titleElement != null) {
        title = titleElement.text.trim();
        log('Found title from title element');
      }
      log('Extracted title: $title');

      String? author;
      final authorMeta = document.querySelector('meta[name="author"]');
      final ogAuthor = document.querySelector('meta[property="og:author"]');
      if (authorMeta != null) {
        author = authorMeta.attributes['content'];
        log('Found author from meta tag');
      } else if (ogAuthor != null) {
        author = ogAuthor.attributes['content'];
        log('Found author from og:author');
      }

      dom.Element? contentElement;
      String content = '';
      String? htmlContent;

      final isWeixin = url.contains('weixin.qq.com') || url.contains('mp.weixin.qq.com');

      if (isWeixin) {
        log('Detected WeChat article, using WeChat-specific selectors...');
        final wechatSelectors = [
          '#js_content',
          '.rich_media_content',
          '#content',
          'article',
        ];

        for (final selector in wechatSelectors) {
          contentElement = document.querySelector(selector);
          if (contentElement != null) {
            final text = contentElement.text.trim();
            if (text.length > 100) {
              log('Found WeChat content with selector: $selector, length: ${text.length}');
              break;
            }
          }
        }

        if (contentElement == null) {
          log('Trying WeChat paragraph extraction...');
          final allParagraphs = document.querySelectorAll('p, section');
          final buffer = StringBuffer();
          for (final p in allParagraphs) {
            final text = p.text.trim();
            if (text.isNotEmpty &&
                text.length > 10 &&
                !text.contains('轻触') &&
                !text.contains('向上滑动') &&
                !text.contains('阅读原文') &&
                !text.contains('关注') &&
                !text.contains('在看')) {
              buffer.writeln(text);
              buffer.writeln();
            }
          }
          content = buffer.toString();
          log('Extracted WeChat content from paragraphs, length: ${content.length}');
        }
      }

      if (contentElement == null && content.isEmpty) {
        final contentSelectors = [
          'article',
          '[class*="article"]',
          '[class*="content"]',
          '[class*="post"]',
          '[class*="entry"]',
          'main',
          '.post-content',
          '.entry-content',
          '.article-content',
          '#content',
          '.content',
        ];

        log('Trying generic content selectors...');
        for (final selector in contentSelectors) {
          final elements = document.querySelectorAll(selector);
          for (final element in elements) {
            final text = element.text.trim();
            if (text.length > (contentElement?.text.trim().length ?? 0)) {
              contentElement = element;
            }
          }
          if (contentElement != null && contentElement.text.trim().length > 200) {
            log('Content found with selector: $selector, length: ${contentElement.text.trim().length}');
            break;
          }
        }
      }

      if (contentElement != null) {
        content = _extractTextFromElement(contentElement);
        htmlContent = contentElement.outerHtml;
        log('Extracted HTML content, length: ${htmlContent.length}');
      }

      if (content.isEmpty) {
        log('No content found with selectors, trying all paragraphs...');
        final paragraphs = document.querySelectorAll('p');
        final buffer = StringBuffer();
        for (final p in paragraphs) {
          final text = p.text.trim();
          if (text.isNotEmpty && text.length > 20) {
            buffer.writeln(text);
            buffer.writeln();
          }
        }
        content = buffer.toString();
        log('Extracted content from paragraphs, length: ${content.length}');
      }

      content = _cleanContent(content);
      log('Content cleaned, final length: ${content.length}');

      List<String> imagePaths = [];
      if (fetchImages && contentElement != null) {
        imagePaths = await _downloadImages(contentElement, url, log);
      }

      return ArticleData(
        title: title.isNotEmpty ? title : 'Untitled',
        content: content.isNotEmpty ? content : 'Failed to extract content',
        htmlContent: htmlContent,
        author: author,
        imagePaths: imagePaths,
      );
    } catch (e, stackTrace) {
      log('Error in _fetchWebArticle: $e');
      log('Stack trace: $stackTrace');
      throw Exception('Failed to fetch web article: $e');
    }
  }

  Future<List<String>> _downloadImages(dom.Element contentElement, String baseUrl, Function(String) log) async {
    final imagePaths = <String>[];

    try {
      log('Starting image download...');
      final directory = await getApplicationDocumentsDirectory();
      final imagesDir = Directory(path.join(directory.path, 'article_images'));

      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final images = contentElement.querySelectorAll('img');
      log('Found ${images.length} images in content');

      if (images.isEmpty) {
        return imagePaths;
      }

      final baseUri = Uri.parse(baseUrl);
      final imageUrls = <String>[];

      for (final img in images) {
        final src = img.attributes['src'] ?? img.attributes['data-src'];
        if (src != null && src.isNotEmpty) {
          imageUrls.add(_resolveUrl(src, baseUri));
        }
      }

      log('Downloading ${imageUrls.length} images with max $_maxConcurrentDownloads concurrent...');

      final chunks = _chunkList(imageUrls, _maxConcurrentDownloads);
      int downloadedCount = 0;

      for (final chunk in chunks) {
        final futures = chunk.map((imageUrl) => _downloadSingleImage(imageUrl, imagesDir, log, downloadedCount++)).toList();
        final results = await Future.wait(futures);
        imagePaths.addAll(results.whereType<String>());
      }

      log('Downloaded ${imagePaths.length} images successfully');
    } catch (e) {
      log('Error in _downloadImages: $e');
    }

    return imagePaths;
  }

  List<List<T>> _chunkList<T>(List<T> list, int chunkSize) {
    final chunks = <List<T>>[];
    for (var i = 0; i < list.length; i += chunkSize) {
      chunks.add(list.sublist(i, i + chunkSize > list.length ? list.length : i + chunkSize));
    }
    return chunks;
  }

  Future<String?> _downloadSingleImage(String imageUrl, Directory imagesDir, Function(String) log, int index) async {
    try {
      log('Downloading image $index: $imageUrl');

      final response = await http.get(Uri.parse(imageUrl)).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Image download timeout');
        },
      );

      if (response.statusCode == 200) {
        final filename = 'img_${DateTime.now().millisecondsSinceEpoch}_$index.${_getImageExtension(imageUrl)}';
        final filePath = path.join(imagesDir.path, filename);

        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        log('Image saved: $filePath');
        return filePath;
      } else {
        log('Failed to download image $index: HTTP ${response.statusCode}');
        return null;
      }
    } catch (e) {
      log('Error downloading image $index: $e');
      return null;
    }
  }

  String _resolveUrl(String url, Uri baseUri) {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    } else if (url.startsWith('//')) {
      return '${baseUri.scheme}:$url';
    } else if (url.startsWith('/')) {
      return '${baseUri.scheme}://${baseUri.host}$url';
    } else {
      return '${baseUri.scheme}://${baseUri.host}${baseUri.path}/$url';
    }
  }

  String _getImageExtension(String url) {
    final lower = url.toLowerCase();
    if (lower.contains('.jpg') || lower.contains('.jpeg')) return 'jpg';
    if (lower.contains('.png')) return 'png';
    if (lower.contains('.gif')) return 'gif';
    if (lower.contains('.webp')) return 'webp';
    return 'jpg';
  }

  Future<ArticleData> _fetchBilibiliArticle(String url, Function(String) log, bool fetchImages) async {
    try {
      String resolvedUrl = url;
      if (url.contains('b23.tv')) {
        log('Resolving b23.tv short link...');
        resolvedUrl = await _resolveRedirect(url);
        log('Resolved to: $resolvedUrl');
      }

      log('Sending HTTP GET request to Bilibili...');
      final response = await http.get(
        Uri.parse(resolvedUrl),
        headers: {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
          'Referer': 'https://www.bilibili.com',
        },
      );

      log('HTTP response status: ${response.statusCode}');
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      log('Parsing Bilibili HTML...');
      final document = parse(response.body);

      String title = '';
      final titleElement = document.querySelector('h1.title');
      final ogTitle = document.querySelector('meta[property="og:title"]');
      if (titleElement != null) {
        title = titleElement.text.trim();
        log('Found title from h1.title');
      } else if (ogTitle != null) {
        title = ogTitle.attributes['content'] ?? '';
        log('Found title from og:title');
      }
      log('Extracted title: $title');

      String author = '';
      final authorElement = document.querySelector('.up-name, .username');
      if (authorElement != null) {
        author = authorElement.text.trim();
        log('Found author: $author');
      }

      dom.Element? contentElement;
      String content = '';
      String? htmlContent;

      contentElement = document.querySelector('.article-content, #read-article-holder');
      if (contentElement != null) {
        content = _extractTextFromElement(contentElement);
        htmlContent = contentElement.outerHtml;
        log('Found content from article container, length: ${content.length}');
      } else {
        log('No article content container found');
      }

      content = _cleanContent(content);

      List<String> imagePaths = [];
      if (fetchImages && contentElement != null) {
        imagePaths = await _downloadImages(contentElement, resolvedUrl, log);
      }

      return ArticleData(
        title: title.isNotEmpty ? title : 'Bilibili Article',
        content: content.isNotEmpty ? content : 'Failed to extract content',
        htmlContent: htmlContent,
        author: author.isNotEmpty ? author : null,
        imagePaths: imagePaths,
      );
    } catch (e, stackTrace) {
      log('Error in _fetchBilibiliArticle: $e');
      log('Stack trace: $stackTrace');
      throw Exception('Failed to fetch Bilibili article: $e');
    }
  }

  Future<ArticleData> _fetchXiaohongshuArticle(String url, Function(String) log, bool fetchImages) async {
    try {
      String resolvedUrl = url;
      if (url.contains('xhslink.com')) {
        log('Resolving xhslink.com short link...');
        resolvedUrl = await _resolveRedirect(url);
        log('Resolved to: $resolvedUrl');
      }

      log('Sending HTTP GET request to Xiaohongshu...');
      final response = await http.get(
        Uri.parse(resolvedUrl),
        headers: {
          'User-Agent':
              'Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.0 Mobile/15E148 Safari/604.1',
          'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
          'Accept-Language': 'zh-CN,zh;q=0.9',
        },
      );

      log('HTTP response status: ${response.statusCode}');
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      log('Parsing Xiaohongshu HTML...');
      final document = parse(response.body);

      String title = '';
      final titleElement = document.querySelector('h1, .title');
      final ogTitle = document.querySelector('meta[property="og:title"]');
      if (ogTitle != null) {
        title = ogTitle.attributes['content'] ?? '';
        log('Found title from og:title');
      } else if (titleElement != null) {
        title = titleElement.text.trim();
        log('Found title from h1/title element');
      }
      log('Extracted title: $title');

      String author = '';
      final authorElement = document.querySelector('.author-name, .nickname, [class*="author"]');
      if (authorElement != null) {
        author = authorElement.text.trim();
        log('Found author: $author');
      }

      dom.Element? contentElement;
      String content = '';
      String? htmlContent;

      final contentSelectors = [
        '.content',
        '.desc',
        '.note-content',
        '[class*="content"]',
        '[class*="desc"]',
      ];

      log('Trying content selectors...');
      for (final selector in contentSelectors) {
        contentElement = document.querySelector(selector);
        if (contentElement != null) {
          final text = contentElement.text.trim();
          if (text.length > content.length) {
            content = text;
          }
        }
      }

      if (content.isEmpty) {
        log('No content found with selectors, trying description meta...');
        final descMeta = document.querySelector('meta[name="description"]');
        if (descMeta != null) {
          content = descMeta.attributes['content'] ?? '';
          log('Found content from description meta, length: ${content.length}');
        }
      } else {
        log('Content found, length: ${content.length}');
        if (contentElement != null) {
          htmlContent = contentElement.outerHtml;
        }
      }

      content = _cleanContent(content);

      List<String> imagePaths = [];
      if (fetchImages && contentElement != null) {
        imagePaths = await _downloadImages(contentElement, resolvedUrl, log);
      }

      return ArticleData(
        title: title.isNotEmpty ? title : '小红书笔记',
        content: content.isNotEmpty ? content : 'Failed to extract content',
        htmlContent: htmlContent,
        author: author.isNotEmpty ? author : null,
        imagePaths: imagePaths,
      );
    } catch (e, stackTrace) {
      log('Error in _fetchXiaohongshuArticle: $e');
      log('Stack trace: $stackTrace');
      throw Exception('Failed to fetch Xiaohongshu article: $e');
    }
  }

  Future<String> _resolveRedirect(String url) async {
    try {
      final request = http.Request('HEAD', Uri.parse(url))
        ..followRedirects = false;
      final streamedResponse = await request.send();

      if (streamedResponse.statusCode >= 300 && streamedResponse.statusCode < 400) {
        final location = streamedResponse.headers['location'];
        if (location != null) {
          return location;
        }
      }
      return url;
    } catch (e) {
      return url;
    }
  }

  String _extractTextFromElement(dom.Element element) {
    final buffer = StringBuffer();

    void traverse(dom.Node node) {
      if (node.nodeType == dom.Node.TEXT_NODE) {
        final text = node.text?.trim() ?? '';
        if (text.isNotEmpty) {
          buffer.write(text);
          buffer.write(' ');
        }
      }

      if (node.hasChildNodes()) {
        for (final child in node.nodes) {
          traverse(child);
          if (child is dom.Element) {
            if (child.localName == 'p' ||
                child.localName == 'div' ||
                child.localName == 'br' ||
                child.localName == 'h1' ||
                child.localName == 'h2' ||
                child.localName == 'h3' ||
                child.localName == 'h4' ||
                child.localName == 'h5' ||
                child.localName == 'h6' ||
                child.localName == 'li') {
              buffer.writeln();
            }
          }
        }
      }
    }

    traverse(element);
    return buffer.toString().trim();
  }

  String _cleanContent(String content) {
    return content
        .replaceAll(RegExp(r'\n\s*\n\s*\n+'), '\n\n')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'^\s+|\s+$'), '')
        .trim();
  }
}

class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);
  @override
  String toString() => message;
}
