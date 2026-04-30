import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../blocs/collection/collection_bloc.dart';
import '../blocs/collection/collection_event.dart';
import '../blocs/collection/collection_state.dart';
import '../models/collection.dart';
import '../models/sort_type.dart';
import '../models/tag.dart';
import '../services/export_service.dart';
import '../widgets/collection_list_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ExportService _exportService = ExportService();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _importCollection() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      if (file.path == null) return;

      final collectionResult = await _exportService.importFromJson(
        await File(file.path!).readAsString(),
        checkUrlExists: (url) async {
          final repository = context.read<CollectionBloc>().repository;
          return await repository.collectionExistsByUrl(url);
        },
      );

      if (collectionResult.isDuplicate && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Collection with this URL already exists'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      if (collectionResult.success && collectionResult.collection != null && mounted) {
        context.read<CollectionBloc>().add(AddCollection(collectionResult.collection!));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Imported: ${collectionResult.collection!.title}'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (collectionResult.errorMessage != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import failed: ${collectionResult.errorMessage}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showSearchDialog() {
    _searchController.clear();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Search Collections'),
        content: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Enter keywords...',
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                context.read<CollectionBloc>().add(ClearSearch());
              },
            ),
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              context.read<CollectionBloc>().add(SearchCollections(value));
            }
            Navigator.pop(dialogContext);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              _searchController.clear();
              context.read<CollectionBloc>().add(ClearSearch());
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final query = _searchController.text.trim();
              if (query.isNotEmpty) {
                context.read<CollectionBloc>().add(SearchCollections(query));
              }
              Navigator.pop(dialogContext);
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  void _showTagFilterDialog(List<Tag> tags, int? currentTagId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Filter by Tag'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                leading: const Icon(Icons.clear),
                title: const Text('All'),
                selected: currentTagId == null,
                onTap: () {
                  Navigator.pop(dialogContext);
                  context.read<CollectionBloc>().add(LoadCollections());
                },
              ),
              const Divider(),
              ...tags.map((tag) => ListTile(
                    leading: CircleAvatar(
                      backgroundColor: tag.color,
                      radius: 12,
                    ),
                    title: Text(tag.name),
                    selected: currentTagId == tag.id,
                    onTap: () {
                      Navigator.pop(dialogContext);
                      if (tag.id != null) {
                        context
                            .read<CollectionBloc>()
                            .add(LoadCollectionsByTag(tag.id!));
                      }
                    },
                  )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MindDock'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_upload),
            onPressed: _importCollection,
            tooltip: 'Import',
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
          ),
          BlocBuilder<CollectionBloc, CollectionState>(
            builder: (context, state) {
              return PopupMenuButton<FilterType>(
                icon: Icon(
                  Icons.filter_list,
                  color: state.filterType != FilterType.none
                      ? Theme.of(context).primaryColor
                      : null,
                ),
                onSelected: (FilterType value) {
                  if (value == FilterType.sourceType) {
                    _showSourceTypeMenu(context, state.sourceType);
                  } else if (value == FilterType.tag) {
                    _showTagFilterDialog(state.tags, state.tagId);
                  } else {
                    context.read<CollectionBloc>().add(LoadCollections());
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: FilterType.none,
                    child: Text('All'),
                  ),
                  const PopupMenuItem(
                    value: FilterType.sourceType,
                    child: Text('By Source'),
                  ),
                  const PopupMenuItem(
                    value: FilterType.tag,
                    child: Text('By Tag'),
                  ),
                ],
              );
            },
          ),
          PopupMenuButton<SortType>(
            icon: const Icon(Icons.sort),
            onSelected: (SortType value) {
              context.read<CollectionBloc>().add(ChangeSortType(value));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: SortType.dateDesc,
                child: Text('Newest First'),
              ),
              const PopupMenuItem(
                value: SortType.dateAsc,
                child: Text('Oldest First'),
              ),
              const PopupMenuItem(
                value: SortType.titleAsc,
                child: Text('Title A-Z'),
              ),
              const PopupMenuItem(
                value: SortType.titleDesc,
                child: Text('Title Z-A'),
              ),
              const PopupMenuItem(
                value: SortType.sourceType,
                child: Text('By Source'),
              ),
            ],
          ),
        ],
      ),
      body: BlocBuilder<CollectionBloc, CollectionState>(
        builder: (context, state) {
          final isSearchResult =
              state.searchQuery != null && state.searchQuery!.isNotEmpty;

          return CollectionListView(
            collections: state.collections,
            isLoading:
                state.status == CollectionStatus.loading || state.isSearching,
            errorMessage: state.status == CollectionStatus.failure
                ? state.errorMessage
                : null,
            emptyIcon: isSearchResult
                ? Icons.search_off
                : Icons.collections_bookmark_outlined,
            emptyTitle: isSearchResult ? 'No Results' : 'No Collections Yet',
            emptySubtitle: isSearchResult
                ? 'No collections found for "${state.searchQuery}"'
                : 'Tap the + button to add your first collection',
            onRefresh: () {
              context.read<CollectionBloc>().add(LoadCollections());
            },
            onRetry: () {
              context.read<CollectionBloc>().add(LoadCollections());
            },
          );
        },
      ),
    );
  }

  void _showSourceTypeMenu(BuildContext context, SourceType? currentSource) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Filter by Source'),
        content: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.clear),
              title: const Text('All'),
              selected: currentSource == null,
              onTap: () {
                Navigator.pop(dialogContext);
                context.read<CollectionBloc>().add(LoadCollections());
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Web'),
              selected: currentSource == SourceType.web,
              onTap: () {
                Navigator.pop(dialogContext);
                context
                    .read<CollectionBloc>()
                    .add(LoadBySourceType(SourceType.web));
              },
            ),
            ListTile(
              leading: const Icon(Icons.video_library),
              title: const Text('Bilibili'),
              selected: currentSource == SourceType.bilibili,
              onTap: () {
                Navigator.pop(dialogContext);
                context
                    .read<CollectionBloc>()
                    .add(LoadBySourceType(SourceType.bilibili));
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('小红书'),
              selected: currentSource == SourceType.xiaohongshu,
              onTap: () {
                Navigator.pop(dialogContext);
                context
                    .read<CollectionBloc>()
                    .add(LoadBySourceType(SourceType.xiaohongshu));
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
