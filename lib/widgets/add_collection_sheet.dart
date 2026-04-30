import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/collection/collection_bloc.dart';
import '../blocs/collection/collection_event.dart';
import '../config/theme.dart';
import '../models/collection.dart';
import '../services/article_fetcher_service.dart';
import '../services/web_screenshot_service.dart';

class AddCollectionSheet extends StatefulWidget {
  const AddCollectionSheet({super.key});

  @override
  State<AddCollectionSheet> createState() => _AddCollectionSheetState();
}

class _AddCollectionSheetState extends State<AddCollectionSheet> {
  SourceType? _selectedSource;
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _logScrollController = ScrollController();

  @override
  void dispose() {
    _urlController.dispose();
    _titleController.dispose();
    _contentController.dispose();
    _logScrollController.dispose();
    super.dispose();
  }

  bool _isLoading = false;
  bool _autoFetchEnabled = true;
  bool _autoScreenshotEnabled = true;
  bool _fetchImagesEnabled = true;
  bool _showLogs = false;
  String? _screenshotPath;
  bool _isScreenshot = false;
  bool _hasCheckedScreenshotFile = false;
  final List<String> _logs = [];

  void _addLog(String message) {
    setState(() {
      _logs.add(message);
    });
    // Auto scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_logScrollController.hasClients) {
        _logScrollController.animateTo(
          _logScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearLogs() {
    setState(() {
      _logs.clear();
      _hasCheckedScreenshotFile = false;
    });
  }

  Future<File> _checkScreenshotFile() async {
    final file = File(_screenshotPath!);
    final exists = await file.exists();
    if (exists && !_hasCheckedScreenshotFile) {
      final stat = await file.stat();
      _addLog('Screenshot file exists, size: ${stat.size} bytes');
      setState(() {
        _hasCheckedScreenshotFile = true;
      });
    } else if (!exists && !_hasCheckedScreenshotFile) {
      _addLog('Screenshot file NOT found at: ${file.path}');
      setState(() {
        _hasCheckedScreenshotFile = true;
      });
    }
    return file;
  }

  void _copyLogsToClipboard() {
    if (_logs.isEmpty) return;

    final logText = _logs.join('\n');
    // Use a simple approach without external dependencies
    // For now, we'll show a dialog with the logs that can be selected
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logs'),
        content: Container(
          constraints: const BoxConstraints(maxHeight: 400),
          child: SingleChildScrollView(
            child: SelectableText(
              logText,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _viewScreenshotFullScreen(BuildContext context, String imagePath) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          fit: StackFit.expand,
          children: [
            InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Image.file(
                File(imagePath),
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              top: 40,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectSource(SourceType source) {
    setState(() {
      _selectedSource = source;
    });
  }

  Future<void> _fetchArticle() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    if (!_isValidUrl(url)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid URL'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
      _screenshotPath = null;
      _isScreenshot = false;
      _showLogs = true;
      _hasCheckedScreenshotFile = false;
    });
    _clearLogs();

    try {
      final result = await ArticleFetcherService().fetchArticle(
        url,
        tryScreenshotOnFailure: _autoScreenshotEnabled,
        fetchImages: _fetchImagesEnabled,
        onLog: _addLog,
      );

      if (!mounted) return;

      if (!result.success) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Failed to fetch article'),
            backgroundColor: AppTheme.error,
          ),
        );
        return;
      }

      final article = result.article!;
      _addLog(
          'Fetch result - isScreenshot: ${article.isScreenshot}, path: ${article.screenshotPath}');

      setState(() {
        if (_titleController.text.isEmpty && article.title.isNotEmpty) {
          _titleController.text = article.title;
        }
        if (article.isScreenshot) {
          _screenshotPath = article.screenshotPath;
          _isScreenshot = true;
          _contentController.text = article.content;
          _hasCheckedScreenshotFile = false;
        } else {
          if (article.content.isNotEmpty) {
            _contentController.text = article.content;
          }
        }
        _htmlContent = article.htmlContent;
        _imagePaths = article.imagePaths;
        _isLoading = false;
      });

      if (result.isScreenshot) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Content captured as screenshot'),
            backgroundColor: AppTheme.secondary,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Article fetched successfully'),
            backgroundColor: AppTheme.primary,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to fetch article: $e'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  Future<void> _takeScreenshotOnly() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    if (!_isValidUrl(url)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid URL'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
      _showLogs = true;
    });
    _clearLogs();
    _addLog('=== Starting screenshot capture ===');
    _addLog('URL: $url');

    try {
      _addLog('Calling screenshot service...');
      final result = await WebScreenshotService()
          .captureScreenshot(url, maxHeight: 20000, onLog: _addLog);

      if (!mounted) return;

      if (result.success && result.imagePath != null) {
        _addLog('Screenshot saved to: ${result.imagePath}');
        _addLog('Page title: ${result.pageTitle ?? 'Not found'}');
        setState(() {
          _screenshotPath = result.imagePath;
          _isScreenshot = true;
          _contentController.text = 'Content captured as screenshot';
          if (_titleController.text.isEmpty &&
              result.pageTitle != null &&
              result.pageTitle!.isNotEmpty) {
            _titleController.text = result.pageTitle!;
          }
          _isLoading = false;
          _hasCheckedScreenshotFile = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Screenshot captured successfully'),
            backgroundColor: AppTheme.primary,
          ),
        );
      } else {
        _addLog('Screenshot failed: ${result.error}');
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error ?? 'Failed to capture screenshot'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } catch (e) {
      _addLog('Exception: $e');
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to capture screenshot: $e'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  bool _isValidUrl(String url) {
    if (url.isEmpty) return false;

    final uri = Uri.tryParse(url);
    if (uri == null) return false;

    final scheme = uri.scheme;
    if (scheme != 'http' && scheme != 'https') return false;

    if (!uri.hasAuthority || uri.host.isEmpty) return false;

    final host = uri.host.toLowerCase();
    if (host == 'localhost' || host == '127.0.0.1') return false;

    return true;
  }

  String? _htmlContent;
  List<String> _imagePaths = [];

  void _submitCollection() {
    if (_selectedSource == null) return;
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    ContentType contentType;
    if (_isScreenshot) {
      contentType = ContentType.screenshot;
    } else if (_htmlContent != null && _htmlContent!.isNotEmpty) {
      contentType = ContentType.html;
    } else {
      contentType = ContentType.text;
    }

    final collection = Collection(
      sourceType: _selectedSource!,
      url: _urlController.text.isNotEmpty ? _urlController.text : null,
      title:
          _titleController.text.isNotEmpty ? _titleController.text : 'Untitled',
      content: _contentController.text,
      htmlContent: _htmlContent,
      screenshotPath: _screenshotPath,
      imagePaths: _imagePaths,
      contentType: contentType,
      createdAt: now,
      updatedAt: now,
    );

    context.read<CollectionBloc>().add(AddCollection(collection));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Collection added successfully'),
        backgroundColor: AppTheme.primary,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Add Collection'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: AppTheme.spacingLg,
            right: AppTheme.spacingLg,
            top: AppTheme.spacingLg,
            bottom:
                MediaQuery.of(context).viewInsets.bottom + AppTheme.spacingLg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_selectedSource == null) ...[
                const Text(
                  'Select Source',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.onBackground,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingMd),
                _buildSourceOption(
                  icon: Icons.language,
                  label: 'Web Page',
                  color: AppTheme.webColor,
                  onTap: () => _selectSource(SourceType.web),
                ),
                const SizedBox(height: AppTheme.spacingMd),
                _buildSourceOption(
                  icon: Icons.play_circle_filled,
                  label: 'Bilibili Article',
                  color: AppTheme.bilibiliColor,
                  onTap: () => _selectSource(SourceType.bilibili),
                ),
                const SizedBox(height: AppTheme.spacingMd),
                _buildSourceOption(
                  icon: Icons.book,
                  label: 'Xiaohongshu',
                  color: AppTheme.xiaohongshuColor,
                  onTap: () => _selectSource(SourceType.xiaohongshu),
                ),
              ] else ...[
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () {
                        setState(() {
                          _selectedSource = null;
                        });
                      },
                    ),
                    Text(
                      _getSourceLabel(_selectedSource!),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingMd),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _urlController,
                        decoration: InputDecoration(
                          labelText: 'URL',
                          hintText: 'https://...',
                          suffixIcon: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : IconButton(
                                  icon: const Icon(Icons.download),
                                  tooltip: 'Fetch article',
                                  onPressed: _fetchArticle,
                                ),
                        ),
                        keyboardType: TextInputType.url,
                      ),
                      const SizedBox(height: AppTheme.spacingXs),
                      Row(
                        children: [
                          Checkbox(
                            value: _autoFetchEnabled,
                            onChanged: (value) {
                              setState(() {
                                _autoFetchEnabled = value ?? true;
                              });
                            },
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          const Text(
                            'Auto-fetch',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          Checkbox(
                            value: _autoScreenshotEnabled,
                            onChanged: (value) {
                              setState(() {
                                _autoScreenshotEnabled = value ?? true;
                              });
                            },
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          const Text(
                            'Screenshot on fail',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Checkbox(
                            value: _fetchImagesEnabled,
                            onChanged: (value) {
                              setState(() {
                                _fetchImagesEnabled = value ?? true;
                              });
                            },
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          const Text(
                            'Fetch images',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton.icon(
                              onPressed: _isLoading ? null : _fetchArticle,
                              icon: _isLoading
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.auto_fix_high, size: 16),
                              label: Text(
                                  _isLoading ? 'Fetching...' : 'Fetch Content'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.primary,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ),
                          Expanded(
                            child: TextButton.icon(
                              onPressed:
                                  _isLoading ? null : _takeScreenshotOnly,
                              icon: _isLoading
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.camera_alt, size: 16),
                              label: Text(_isLoading
                                  ? 'Capturing...'
                                  : 'Screenshot Only'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.secondary,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingMd),
                      // Log display area
                      if (_showLogs || _logs.isNotEmpty) ...[
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: AppTheme.divider),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMd),
                            color: Colors.grey[900],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spacingSm,
                                  vertical: AppTheme.spacingXs,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[800],
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(AppTheme.radiusMd - 1),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.terminal,
                                      size: 14,
                                      color: Colors.green,
                                    ),
                                    const SizedBox(width: AppTheme.spacingXs),
                                    const Text(
                                      'Logs',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white70,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (_isLoading)
                                      const SizedBox(
                                        width: 12,
                                        height: 12,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.green),
                                        ),
                                      ),
                                    const SizedBox(width: AppTheme.spacingSm),
                                    GestureDetector(
                                      onTap: _copyLogsToClipboard,
                                      child: const Icon(
                                        Icons.copy,
                                        size: 14,
                                        color: Colors.white54,
                                      ),
                                    ),
                                    const SizedBox(width: AppTheme.spacingXs),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _showLogs = !_showLogs;
                                        });
                                      },
                                      child: Icon(
                                        _showLogs
                                            ? Icons.expand_less
                                            : Icons.expand_more,
                                        size: 18,
                                        color: Colors.white54,
                                      ),
                                    ),
                                    const SizedBox(width: AppTheme.spacingXs),
                                    GestureDetector(
                                      onTap: _clearLogs,
                                      child: const Icon(
                                        Icons.clear,
                                        size: 14,
                                        color: Colors.white54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_showLogs)
                                Container(
                                  constraints: const BoxConstraints(
                                    maxHeight: 150,
                                  ),
                                  child: _logs.isEmpty
                                      ? const Padding(
                                          padding: EdgeInsets.all(
                                              AppTheme.spacingMd),
                                          child: Text(
                                            'No logs yet...',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.white38,
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        )
                                      : ListView.builder(
                                          controller: _logScrollController,
                                          padding: const EdgeInsets.all(
                                              AppTheme.spacingSm),
                                          itemCount: _logs.length,
                                          shrinkWrap: true,
                                          itemBuilder: (context, index) {
                                            final log = _logs[index];
                                            final isError = log
                                                    .toLowerCase()
                                                    .contains('error') ||
                                                log
                                                    .toLowerCase()
                                                    .contains('fail');
                                            final isSuccess = log
                                                .toLowerCase()
                                                .contains('success');

                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 2),
                                              child: Text(
                                                log,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontFamily: 'monospace',
                                                  color: isError
                                                      ? Colors.redAccent
                                                      : isSuccess
                                                          ? Colors.greenAccent
                                                          : Colors.white70,
                                                  height: 1.3,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacingMd),
                      ],
                      if (_screenshotPath != null) ...[
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: AppTheme.divider),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMd),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding:
                                    const EdgeInsets.all(AppTheme.spacingSm),
                                decoration: BoxDecoration(
                                  color:
                                      AppTheme.secondary.withValues(alpha: 0.1),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(AppTheme.radiusMd - 1),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.camera_alt,
                                      size: 16,
                                      color: AppTheme.secondary,
                                    ),
                                    const SizedBox(width: AppTheme.spacingSm),
                                    const Text(
                                      'Screenshot Preview',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.secondary,
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(Icons.close, size: 18),
                                      onPressed: () {
                                        setState(() {
                                          _screenshotPath = null;
                                          _isScreenshot = false;
                                          _hasCheckedScreenshotFile = false;
                                        });
                                      },
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                              ),
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  bottom:
                                      Radius.circular(AppTheme.radiusMd - 1),
                                ),
                                child: FutureBuilder<File>(
                                  future: _checkScreenshotFile(),
                                  builder: (context, snapshot) {
                                    if (snapshot.hasData) {
                                      final file = snapshot.data!;
                                      return GestureDetector(
                                        onTap: () => _viewScreenshotFullScreen(
                                            context, file.path),
                                        child: Image.file(
                                          file,
                                          height: 200,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            debugPrint(
                                                'Screenshot load error: $error');
                                            debugPrint(
                                                'Stack trace: $stackTrace');
                                            return Container(
                                              height: 200,
                                              color: Colors.grey[300],
                                              child: Center(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    const Icon(
                                                      Icons.broken_image,
                                                      color: Colors.grey,
                                                      size: 48,
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                      'Failed to load screenshot',
                                                      style: TextStyle(
                                                        color: Colors.grey[600],
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      );
                                    } else {
                                      return Container(
                                        height: 200,
                                        color: Colors.grey[300],
                                        child: const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacingMd),
                      ],
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Title (optional)',
                          hintText: 'Enter title...',
                        ),
                        maxLines: 1,
                      ),
                      const SizedBox(height: AppTheme.spacingMd),
                      if (!_isScreenshot)
                        TextFormField(
                          controller: _contentController,
                          decoration: const InputDecoration(
                            labelText: 'Content',
                            hintText: 'Enter content...',
                            alignLabelWithHint: true,
                          ),
                          maxLines: 5,
                          validator: (value) {
                            if ((value == null || value.isEmpty) &&
                                _screenshotPath == null) {
                              return 'Please enter content or fetch from URL';
                            }
                            return null;
                          },
                        ),
                      const SizedBox(height: AppTheme.spacingLg),
                      ElevatedButton(
                        onPressed: _submitCollection,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            'Save Collection',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppTheme.spacingLg),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSourceOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingMd),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.divider),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingSm),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: AppTheme.spacingMd),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppTheme.onBackground,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  String _getSourceLabel(SourceType type) {
    switch (type) {
      case SourceType.web:
        return 'Web Page';
      case SourceType.bilibili:
        return 'Bilibili Article';
      case SourceType.xiaohongshu:
        return 'Xiaohongshu';
    }
  }
}
