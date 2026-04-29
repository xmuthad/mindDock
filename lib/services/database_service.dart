import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/collection.dart';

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
      version: 3,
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
  }

  Future<int> insertCollection(Collection collection) async {
    final db = await database;
    final map = collection.toMap();
    map.remove('id');
    return await db.insert('collections', map);
  }

  Future<List<Collection>> getAllCollections() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'collections',
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Collection.fromMap(map)).toList();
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
}
