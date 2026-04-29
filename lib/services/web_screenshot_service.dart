import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ScreenshotResult {
  final String? imagePath;
  final String? error;
  final bool success;
  final String? pageTitle;

  const ScreenshotResult({
    this.imagePath,
    this.error,
    required this.success,
    this.pageTitle,
  });
}

class WebScreenshotService {
  static final WebScreenshotService _instance =
      WebScreenshotService._internal();
  factory WebScreenshotService() => _instance;
  WebScreenshotService._internal();

  bool _isInitialized = false;
  static const int _maxRetries = 3;
  static const Duration _retryDelay = Duration(seconds: 5);
  static const Duration _initialRenderDelay = Duration(seconds: 5);

  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;
  }

  Future<ScreenshotResult> captureScreenshot(
    String url, {
    InAppWebViewRect? captureArea,
    Function(String)? onLog,
    int maxHeight = 20000,
  }) async {
    void log(String message) {
      onLog?.call('[Screenshot] $message');
    }

    for (int attempt = 1; attempt <= _maxRetries; attempt++) {
      try {
        log('Attempt $attempt of $_maxRetries - Preparing to capture screenshot for: $url');

        final directory = await getApplicationDocumentsDirectory();
        log('Got application documents directory: ${directory.path}');

        final screenshotsDir =
            Directory(path.join(directory.path, 'screenshots'));

        if (!await screenshotsDir.exists()) {
          log('Creating screenshots directory...');
          await screenshotsDir.create(recursive: true);
        }

        final filename =
            'screenshot_${DateTime.now().millisecondsSinceEpoch}.png';
        final filePath = path.join(screenshotsDir.path, filename);
        log('Screenshot will be saved to: $filePath');

        log('Starting screenshot capture...');
        final result = await _takeScreenshot(
          url,
          captureArea: captureArea,
          onLog: log,
          maxHeight: maxHeight,
        );

        if (result.imagePath == null) {
          log('Screenshot capture returned null');
          if (attempt < _maxRetries) {
            log('Retrying in ${_retryDelay.inSeconds} seconds...');
            await Future.delayed(_retryDelay);
            continue;
          }
          return const ScreenshotResult(
            success: false,
            error: 'Failed to capture screenshot',
          );
        }

        log('Screenshot captured');

        final file = File(filePath);
        await file.writeAsBytes(result.imagePath!);
        log('Screenshot saved to file');

        return ScreenshotResult(
          success: true,
          imagePath: filePath,
          pageTitle: result.pageTitle,
        );
      } catch (e, stackTrace) {
        log('Screenshot error: $e');
        log('Stack trace: $stackTrace');
        if (attempt < _maxRetries) {
          log('Retrying in ${_retryDelay.inSeconds} seconds...');
          await Future.delayed(_retryDelay);
          continue;
        }
        return ScreenshotResult(
          success: false,
          error: 'Screenshot error: $e',
        );
      }
    }

    return const ScreenshotResult(
      success: false,
      error: 'Max retries exceeded',
    );
  }

  Future<({Uint8List? imagePath, String? pageTitle})> _takeScreenshot(
    String url, {
    InAppWebViewRect? captureArea,
    required Function(String) onLog,
    int maxHeight = 8000,
  }) async {
    final completer = Completer<({Uint8List? imagePath, String? pageTitle})>();
    HeadlessInAppWebView? webView;
    String? pageTitle;

    onLog('Initializing screenshot capture...');

    void disposeWebView() {
      if (webView != null) {
        try {
          webView.dispose();
          onLog('WebView disposed');
        } catch (e) {
          onLog('Warning: dispose error: $e');
        }
      }
    }

    final settings = InAppWebViewSettings(
      useOnDownloadStart: false,
      mediaPlaybackRequiresUserGesture: false,
      allowsInlineMediaPlayback: true,
      javaScriptEnabled: true,
      transparentBackground: false,
      javaScriptCanOpenWindowsAutomatically: true,
      supportZoom: true,
    );

    onLog('Creating HeadlessInAppWebView...');

    webView = HeadlessInAppWebView(
      initialUrlRequest: URLRequest(url: WebUri(url)),
      initialSettings: settings,
      initialSize: const Size(1200, 800),
      onWebViewCreated: (controller) {
        onLog('WebView created');
      },
      onLoadStart: (controller, url) {
        onLog('Page load started: $url');
      },
      onLoadStop: (controller, url) async {
        onLog(
            'Page load stopped, waiting ${_initialRenderDelay.inSeconds} seconds for complete rendering...');
        await Future.delayed(_initialRenderDelay);

        try {
          pageTitle = await controller.getTitle();
          onLog('Page title: ${pageTitle ?? 'No title'}');

          // 获取页面实际滚动高度 - 使用更全面的方法
          onLog('Getting actual page scroll height...');
          final scrollHeightResult = await controller.evaluateJavascript(
            source: '''
              Math.max(
                document.body.scrollHeight,
                document.documentElement.scrollHeight,
                document.body.offsetHeight,
                document.documentElement.offsetHeight,
                document.body.clientHeight,
                document.documentElement.clientHeight
              );
            ''',
          );
          final actualScrollHeight = scrollHeightResult is int
              ? scrollHeightResult.toDouble()
              : (scrollHeightResult is num
                  ? scrollHeightResult.toDouble()
                  : maxHeight.toDouble());

          // 使用实际高度和 maxHeight 中的较小值
          final actualHeight = actualScrollHeight > 0
              ? actualScrollHeight < maxHeight
                  ? actualScrollHeight
                  : maxHeight.toDouble()
              : maxHeight.toDouble();
          const actualWidth = 1200.0;

          onLog(
              'Setting capture size to 1200x$actualHeight (actual scroll height: $actualScrollHeight)...');

          // 再等一下确保渲染
          await Future.delayed(const Duration(milliseconds: 1000));

          onLog('Taking screenshot...');
          final screenshot = await controller.takeScreenshot(
            screenshotConfiguration: ScreenshotConfiguration(
              rect: InAppWebViewRect(
                x: 0,
                y: 0,
                width: actualWidth,
                height: actualHeight,
              ),
              compressFormat: CompressFormat.PNG,
              quality: 90,
            ),
          );

          onLog(
              'Screenshot taken: ${screenshot != null ? '${screenshot.length} bytes' : 'null'}');

          if (!completer.isCompleted) {
            completer.complete((imagePath: screenshot, pageTitle: pageTitle));
          }
        } catch (e) {
          onLog('Error taking screenshot: $e');
          if (!completer.isCompleted) {
            completer.completeError(e);
          }
        } finally {
          disposeWebView();
        }
      },
      onReceivedError: (controller, request, error) async {
        onLog('Received error: ${error.description}');
        if (!completer.isCompleted) {
          completer.completeError('Error: ${error.description}');
        }
        disposeWebView();
      },
      onReceivedHttpError: (controller, request, errorResponse) async {
        onLog('HTTP error: ${errorResponse.statusCode}');
      },
    );

    onLog('Running headless WebView...');

    try {
      await webView.run();
      onLog('Headless WebView started');
    } catch (e) {
      onLog('Failed to run headless WebView: $e');
      disposeWebView();
      return (imagePath: null, pageTitle: null);
    }

    try {
      onLog('Waiting for screenshot (timeout: 90s)...');
      final result = await completer.future.timeout(
        const Duration(seconds: 90),
        onTimeout: () {
          onLog('Screenshot timed out after 90 seconds');
          return (imagePath: null, pageTitle: null);
        },
      );
      onLog('Screenshot process completed');
      return result;
    } catch (e) {
      onLog('Screenshot failed: $e');
      disposeWebView();
      return (imagePath: null, pageTitle: null);
    }
  }

  Future<void> deleteScreenshot(String? filePath) async {
    if (filePath == null || filePath.isEmpty) return;

    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Failed to delete screenshot: $e');
    }
  }

  Future<void> clearOldScreenshots({int maxAgeDays = 30}) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final screenshotsDir =
          Directory(path.join(directory.path, 'screenshots'));

      if (!await screenshotsDir.exists()) return;

      final now = DateTime.now();
      final files = await screenshotsDir.list().toList();

      for (final entity in files) {
        if (entity is File) {
          final stat = await entity.stat();
          final age = now.difference(stat.modified).inDays;
          if (age > maxAgeDays) {
            await entity.delete();
            debugPrint('Deleted old screenshot: ${entity.path}');
          }
        }
      }
    } catch (e) {
      debugPrint('Failed to clear old screenshots: $e');
    }
  }
}
