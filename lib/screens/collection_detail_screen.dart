import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../blocs/collection/collection_bloc.dart';
import '../blocs/collection/collection_event.dart';
import '../blocs/collection/collection_state.dart';
import '../config/theme.dart';
import '../models/collection.dart';
import '../models/tag.dart';
import '../services/export_service.dart';
import '../widgets/source_badge.dart';
import '../widgets/tag_widgets.dart';
import 'package:intl/intl.dart';
import 'edit_collection_screen.dart';

class CollectionDetailScreen extends StatefulWidget {
  final Collection collection;

  const CollectionDetailScreen({
    super.key,
    required this.collection,
  });

  @override
  State<CollectionDetailScreen> createState() => _CollectionDetailScreenState();
}

class _CollectionDetailScreenState extends State<CollectionDetailScreen> {
  late Collection _collection;
  final ExportService _exportService = ExportService();

  @override
  void initState() {
    super.initState();
    _collection = widget.collection;
    if (_collection.id != null) {
      context.read<CollectionBloc>().add(LoadTagsForCollection(_collection.id!));
    }
    context.read<CollectionBloc>().add(LoadTags());
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showExportMenu(BuildContext context, List<Tag> tags) {
    showModalBottomSheet(
      context: context,
      builder: (bottomSheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Export As',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.code),
              title: const Text('JSON'),
              subtitle: const Text('Full data in JSON format'),
              onTap: () async {
                Navigator.pop(bottomSheetContext);
                await _exportService.shareCollection(_collection, ExportFormat.json, tags: tags);
              },
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('Markdown'),
              subtitle: const Text('Formatted for documentation'),
              onTap: () async {
                Navigator.pop(bottomSheetContext);
                await _exportService.shareCollection(_collection, ExportFormat.markdown, tags: tags);
              },
            ),
            ListTile(
              leading: const Icon(Icons.text_snippet),
              title: const Text('Plain Text'),
              subtitle: const Text('Simple text format'),
              onTap: () async {
                Navigator.pop(bottomSheetContext);
                await _exportService.shareCollection(_collection, ExportFormat.text, tags: tags);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Collection'),
        content: const Text('Are you sure you want to delete this collection? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<CollectionBloc>().add(DeleteCollection(_collection.id!));
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showTagManager(BuildContext context, List<Tag> allTags, List<Tag> collectionTags) {
    showDialog(
      context: context,
      builder: (dialogContext) => TagManagerDialog(
        existingTags: allTags,
        collectionTags: collectionTags,
        onCreateTag: (tag) {
          context.read<CollectionBloc>().add(CreateTag(tag));
        },
        onDeleteTag: (tagId) {
          context.read<CollectionBloc>().add(DeleteTag(tagId));
        },
        onAddTagToCollection: (tagId) {
          if (_collection.id != null) {
            context.read<CollectionBloc>().add(
                  AddTagToCollection(collectionId: _collection.id!, tagId: tagId),
                );
          }
        },
        onRemoveTagFromCollection: (tagId) {
          if (_collection.id != null) {
            context.read<CollectionBloc>().add(
                  RemoveTagFromCollection(collectionId: _collection.id!, tagId: tagId),
                );
          }
        },
      ),
    );
  }

  void _viewImage(BuildContext context, String imagePath, int index) {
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
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${index + 1} / ${_collection.imagePaths.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');

    return BlocBuilder<CollectionBloc, CollectionState>(
      builder: (context, state) {
        final collectionTags = state.collectionTags;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Collection'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BlocProvider.value(
                        value: BlocProvider.of<CollectionBloc>(context),
                        child: EditCollectionScreen(collection: _collection),
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.file_download),
                onPressed: () => _showExportMenu(context, collectionTags),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SourceBadge(sourceType: _collection.sourceType),
                const SizedBox(height: 16),
                SelectableText(
                  _collection.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.onBackground,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  dateFormat.format(_collection.createdAt),
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (_collection.url != null && _collection.url!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SelectableText(
                    _collection.url ?? '',
                    onTap: () => _launchUrl(_collection.url!),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                _buildTagsSection(context, state.tags, collectionTags),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 24),
                if (_collection.hasImages) ...[
                  _buildImagesSection(context),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),
                ],
                if (_collection.hasScreenshot) ...[
                  _buildScreenshotSection(_collection.screenshotPath!),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 24),
                ],
                SelectableText(
                  _collection.content,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: AppTheme.onSurface,
                  ),
                ),
                const SizedBox(height: 48),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTagsSection(BuildContext context, List<Tag> allTags, List<Tag> collectionTags) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.label,
              size: 20,
              color: AppTheme.primary,
            ),
            const SizedBox(width: 8),
            const Text(
              'Tags',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.onBackground,
              ),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: () => _showTagManager(context, allTags, collectionTags),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (collectionTags.isEmpty)
          Text(
            'No tags',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: collectionTags.map((tag) => TagChip(tag: tag)).toList(),
          ),
      ],
    );
  }

  Widget _buildImagesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.image,
              size: 20,
              color: AppTheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'Images (${_collection.imagePaths.length})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.onBackground,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _collection.imagePaths.length,
            itemBuilder: (context, index) {
              final imagePath = _collection.imagePaths[index];
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => _viewImage(context, imagePath, index),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(imagePath),
                      width: 160,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 160,
                          height: 120,
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.broken_image,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildScreenshotSection(String screenshotPath) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.camera_alt,
              size: 20,
              color: AppTheme.secondary,
            ),
            SizedBox(width: 8),
            Text(
              'Screenshot',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.onBackground,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => _viewImage(context, screenshotPath, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(
              File(screenshotPath),
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 200,
                  color: Colors.grey[300],
                  child: const Center(
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.grey,
                      size: 48,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
