import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/collection.dart';
import '../models/sort_type.dart';
import '../models/tag.dart';
import '../models/collection_stats.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'minddock.db');

    return await openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE collections (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        source_type TEXT NOT NULL,
        url TEXT,
        title TEXT,
        content TEXT,
        html_content TEXT,
        screenshot_path TEXT,
        image_paths TEXT,
        content_type TEXT DEFAULT 'text',
        is_favorite INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_source_type ON collections(source_type)',
    );
    await db.execute(
      'CREATE INDEX idx_is_favorite ON collections(is_favorite)',
    );
    await db.execute(
      'CREATE INDEX idx_created_at ON collections(created_at)',
    );

    await db.execute('''
      CREATE TABLE tags (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        color INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE collection_tags (
        collection_id INTEGER NOT NULL,
        tag_id INTEGER NOT NULL,
        PRIMARY KEY (collection_id, tag_id),
        FOREIGN KEY (collection_id) REFERENCES collections(id) ON DELETE CASCADE,
        FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_collection_tags_collection ON collection_tags(collection_id)',
    );
    await db.execute(
      'CREATE INDEX idx_collection_tags_tag ON collection_tags(tag_id)',
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE collections ADD COLUMN screenshot_path TEXT');
      await db.execute("ALTER TABLE collections ADD COLUMN content_type TEXT DEFAULT 'text'");
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE collections ADD COLUMN html_content TEXT');
      await db.execute('ALTER TABLE collections ADD COLUMN image_paths TEXT');
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE tags (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE,
          color INTEGER NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE collection_tags (
          collection_id INTEGER NOT NULL,
          tag_id INTEGER NOT NULL,
          PRIMARY KEY (collection_id, tag_id),
          FOREIGN KEY (collection_id) REFERENCES collections(id) ON DELETE CASCADE,
          FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
        )
      ''');
      await db.execute(
        'CREATE INDEX idx_collection_tags_collection ON collection_tags(collection_id)',
      );
      await db.execute(
        'CREATE INDEX idx_collection_tags_tag ON collection_tags(tag_id)',
      );
    }
  }

  Future<int> insertCollection(Collection collection) async {
    final db = await database;
    final map = collection.toMap();
    map.remove('id');
    return await db.insert('collections', map);
  }

  Future<List<Collection>> getAllCollections({SortType sortType = SortType.dateDesc}) async {
    final db = await database;
    final orderBy = _getOrderByClause(sortType);
    final List<Map<String, dynamic>> maps = await db.query(
      'collections',
      orderBy: orderBy,
    );
    return maps.map((map) => Collection.fromMap(map)).toList();
  }

  String _getOrderByClause(SortType sortType) {
    switch (sortType) {
      case SortType.dateDesc:
        return 'created_at DESC';
      case SortType.dateAsc:
        return 'created_at ASC';
      case SortType.titleAsc:
        return 'title ASC';
      case SortType.titleDesc:
        return 'title DESC';
      case SortType.sourceType:
        return 'source_type ASC, created_at DESC';
    }
  }

  Future<List<Collection>> getCollectionsBySourceType(SourceType type) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'collections',
      where: 'source_type = ?',
      whereArgs: [type.name],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Collection.fromMap(map)).toList();
  }

  Future<List<Collection>> getFavoriteCollections() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'collections',
      where: 'is_favorite = ?',
      whereArgs: [1],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Collection.fromMap(map)).toList();
  }

  Future<bool> collectionExistsByUrl(String url) async {
    if (url.isEmpty) return false;
    final db = await database;
    final result = await db.query(
      'collections',
      where: 'url = ?',
      whereArgs: [url],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  Future<int> updateCollection(Collection collection) async {
    final db = await database;
    return await db.update(
      'collections',
      collection.toMap(),
      where: 'id = ?',
      whereArgs: [collection.id],
    );
  }

  Future<int> deleteCollection(int id) async {
    final db = await database;
    return await db.delete(
      'collections',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> toggleFavorite(int id, bool isFavorite) async {
    final db = await database;
    return await db.update(
      'collections',
      {
        'is_favorite': isFavorite ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Collection>> searchCollections(String query, {SortType sortType = SortType.dateDesc}) async {
    final db = await database;
    final searchPattern = '%$query%';
    final orderBy = _getOrderByClause(sortType);
    final List<Map<String, dynamic>> maps = await db.query(
      'collections',
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: [searchPattern, searchPattern],
      orderBy: orderBy,
    );
    return maps.map((map) => Collection.fromMap(map)).toList();
  }

  Future<Collection?> getCollectionById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'collections',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Collection.fromMap(maps.first);
  }

  Future<int> insertTag(Tag tag) async {
    final db = await database;
    return await db.insert('tags', tag.toMap());
  }

  Future<List<Tag>> getAllTags() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tags', orderBy: 'name ASC');
    return maps.map((map) => Tag.fromMap(map)).toList();
  }

  Future<int> deleteTag(int id) async {
    final db = await database;
    await db.delete('collection_tags', where: 'tag_id = ?', whereArgs: [id]);
    return await db.delete('tags', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<int>> getTagIdsForCollection(int collectionId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'collection_tags',
      columns: ['tag_id'],
      where: 'collection_id = ?',
      whereArgs: [collectionId],
    );
    return maps.map((map) => map['tag_id'] as int).toList();
  }

  Future<Map<int, List<int>>> getTagIdsForCollections(List<int> collectionIds) async {
    if (collectionIds.isEmpty) return {};
    final db = await database;
    final placeholders = List.filled(collectionIds.length, '?').join(',');
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT collection_id, tag_id FROM collection_tags WHERE collection_id IN ($placeholders)',
      collectionIds,
    );
    final result = <int, List<int>>{};
    for (final map in maps) {
      final collectionId = map['collection_id'] as int;
      final tagId = map['tag_id'] as int;
      result.putIfAbsent(collectionId, () => []).add(tagId);
    }
    return result;
  }

  Future<void> addTagToCollection(int collectionId, int tagId) async {
    final db = await database;
    await db.insert(
      'collection_tags',
      {'collection_id': collectionId, 'tag_id': tagId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeTagFromCollection(int collectionId, int tagId) async {
    final db = await database;
    await db.delete(
      'collection_tags',
      where: 'collection_id = ? AND tag_id = ?',
      whereArgs: [collectionId, tagId],
    );
  }

  Future<List<Collection>> getCollectionsByTag(int tagId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT c.* FROM collections c
      INNER JOIN collection_tags ct ON c.id = ct.collection_id
      WHERE ct.tag_id = ?
      ORDER BY c.created_at DESC
    ''', [tagId]);
    return maps.map((map) => Collection.fromMap(map)).toList();
  }

  Future<List<Tag>> getTagsForCollection(int collectionId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT t.* FROM tags t
      INNER JOIN collection_tags ct ON t.id = ct.tag_id
      WHERE ct.collection_id = ?
      ORDER BY t.name ASC
    ''', [collectionId]);
    return maps.map((map) => Tag.fromMap(map)).toList();
  }

  Future<CollectionStats> getCollectionStats() async {
    final db = await database;

    final totalResult = await db.rawQuery('SELECT COUNT(*) as count FROM collections');
    final totalCollections = Sqflite.firstIntValue(totalResult) ?? 0;

    final favoritesResult = await db.rawQuery('SELECT COUNT(*) as count FROM collections WHERE is_favorite = 1');
    final totalFavorites = Sqflite.firstIntValue(favoritesResult) ?? 0;

    final sourceResult = await db.rawQuery(
      'SELECT source_type, COUNT(*) as count FROM collections GROUP BY source_type',
    );
    final bySourceType = <String, int>{};
    for (final row in sourceResult) {
      bySourceType[row['source_type'] as String] = row['count'] as int;
    }

    final contentResult = await db.rawQuery(
      'SELECT content_type, COUNT(*) as count FROM collections GROUP BY content_type',
    );
    final byContentType = <String, int>{};
    for (final row in contentResult) {
      byContentType[row['content_type'] as String] = row['count'] as int;
    }

    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final startOfWeek = startOfToday.subtract(Duration(days: now.weekday - 1));
    final startOfMonth = DateTime(now.year, now.month, 1);

    final todayResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM collections WHERE created_at >= ?',
      [startOfToday.toIso8601String()],
    );
    final today = Sqflite.firstIntValue(todayResult) ?? 0;

    final weekResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM collections WHERE created_at >= ?',
      [startOfWeek.toIso8601String()],
    );
    final thisWeek = Sqflite.firstIntValue(weekResult) ?? 0;

    final monthResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM collections WHERE created_at >= ?',
      [startOfMonth.toIso8601String()],
    );
    final thisMonth = Sqflite.firstIntValue(monthResult) ?? 0;

    return CollectionStats(
      totalCollections: totalCollections,
      totalFavorites: totalFavorites,
      bySourceType: bySourceType,
      byContentType: byContentType,
      thisWeek: thisWeek,
      thisMonth: thisMonth,
      today: today,
    );
  }
}
