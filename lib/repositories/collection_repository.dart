import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/collection.dart';
import '../models/sort_type.dart';
import '../models/tag.dart';
import '../services/database_service.dart';

class CollectionRepository {
  final DatabaseService _databaseService;

  CollectionRepository({required DatabaseService databaseService})
      : _databaseService = databaseService;

  Future<List<Collection>> getAllCollections({SortType sortType = SortType.dateDesc}) async {
    final collections = await _databaseService.getAllCollections(sortType: sortType);
    return _loadTagIdsForCollections(collections);
  }

  Future<List<Collection>> _loadTagIdsForCollections(List<Collection> collections) async {
    final collectionIds = collections.where((c) => c.id != null).map((c) => c.id!).toList();
    final tagIdsMap = await _databaseService.getTagIdsForCollections(collectionIds);
    return collections.map((collection) {
      if (collection.id == null) return collection;
      final tagIds = tagIdsMap[collection.id] ?? [];
      return collection.copyWith(tagIds: tagIds);
    }).toList();
  }

  Future<List<Collection>> getCollectionsBySourceType(SourceType type) async {
    return await _databaseService.getCollectionsBySourceType(type);
  }

  Future<List<Collection>> getFavoriteCollections() async {
    return await _databaseService.getFavoriteCollections();
  }

  Future<Collection?> getCollectionById(int id) async {
    return await _databaseService.getCollectionById(id);
  }

  Future<int> addCollection(Collection collection) async {
    return await _databaseService.insertCollection(collection);
  }

  Future<int> updateCollection(Collection collection) async {
    return await _databaseService.updateCollection(collection);
  }

  Future<int> deleteCollection(int id) async {
    final collection = await _databaseService.getCollectionById(id);
    if (collection != null) {
      await _deleteCollectionFiles(collection);
    }
    return await _databaseService.deleteCollection(id);
  }

  Future<void> _deleteCollectionFiles(Collection collection) async {
    try {
      if (collection.screenshotPath != null && collection.screenshotPath!.isNotEmpty) {
        final screenshotFile = File(collection.screenshotPath!);
        if (await screenshotFile.exists()) {
          await screenshotFile.delete();
        }
      }
      for (final imagePath in collection.imagePaths) {
        if (imagePath.isNotEmpty) {
          final imageFile = File(imagePath);
          if (await imageFile.exists()) {
            await imageFile.delete();
          }
        }
      }
    } catch (e) {
      debugPrint('Error deleting collection files: $e');
    }
  }

  Future<int> toggleFavorite(int id, bool isFavorite) async {
    return await _databaseService.toggleFavorite(id, isFavorite);
  }

  Future<List<Collection>> searchCollections(String query, {SortType sortType = SortType.dateDesc}) async {
    return await _databaseService.searchCollections(query, sortType: sortType);
  }

  Future<int> createTag(Tag tag) async {
    return await _databaseService.insertTag(tag);
  }

  Future<List<Tag>> getAllTags() async {
    return await _databaseService.getAllTags();
  }

  Future<int> deleteTag(int id) async {
    return await _databaseService.deleteTag(id);
  }

  Future<void> addTagToCollection(int collectionId, int tagId) async {
    await _databaseService.addTagToCollection(collectionId, tagId);
  }

  Future<void> removeTagFromCollection(int collectionId, int tagId) async {
    await _databaseService.removeTagFromCollection(collectionId, tagId);
  }

  Future<List<Collection>> getCollectionsByTag(int tagId) async {
    return await _databaseService.getCollectionsByTag(tagId);
  }

  Future<List<Tag>> getTagsForCollection(int collectionId) async {
    return await _databaseService.getTagsForCollection(collectionId);
  }

  Future<bool> collectionExistsByUrl(String url) async {
    return await _databaseService.collectionExistsByUrl(url);
  }
}
