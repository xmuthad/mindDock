import '../models/collection.dart';
import '../services/database_service.dart';

class CollectionRepository {
  final DatabaseService _databaseService;

  CollectionRepository({required DatabaseService databaseService})
      : _databaseService = databaseService;

  Future<List<Collection>> getAllCollections() async {
    return await _databaseService.getAllCollections();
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
    return await _databaseService.deleteCollection(id);
  }

  Future<int> toggleFavorite(int id, bool isFavorite) async {
    return await _databaseService.toggleFavorite(id, isFavorite);
  }
}
