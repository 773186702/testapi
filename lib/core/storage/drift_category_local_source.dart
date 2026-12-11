import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../features/categories/data/models/category_model.dart';
import 'category_local_source.dart';

class AppDatabase {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app_database.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER,
            local_id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            description TEXT,
            price REAL NOT NULL,
            is_available INTEGER NOT NULL,
            sync_status TEXT NOT NULL
          )
        ''');
      },
    );
  }
}

class DriftCategoryLocalSource implements CategoryLocalSource {
  final AppDatabase appDatabase = AppDatabase();

  @override
  Future<void> init() async {
    await appDatabase.database;
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final db = await appDatabase.database;
    final result = await db.query('categories');
    return result.map((map) {
      return CategoryModel(
        id: map['id'] as int?,
        localId: map['local_id'] as String?,
        name: map['title'] as String,
        description: map['description'] as String?,
        price: (map['price'] as num?)?.toDouble() ?? 0.0,
        isAvailable: (map['is_available'] as int?) == 1,
        syncStatus: _parseSyncStatus(map['sync_status'] as String?),
      );
    }).toList();
  }

  @override
  Future<void> saveCategory(CategoryModel category) async {
    final db = await appDatabase.database;
    await db.insert(
      'categories',
      {
        'id': category.id,
        'local_id': category.localId,
        'title': category.name,
        'description': category.description,
        'price': category.price,
        'is_available': category.isAvailable ? 1 : 0,
        'sync_status': category.syncStatus.name,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateCategory(CategoryModel category) async {
    final db = await appDatabase.database;
    await db.update(
      'categories',
      {
        'id': category.id,
        'title': category.name,
        'description': category.description,
        'price': category.price,
        'is_available': category.isAvailable ? 1 : 0,
        'sync_status': category.syncStatus.name,
      },
      where: 'local_id = ? OR id = ?',
      whereArgs: [category.localId, category.id],
    );
  }

  @override
  Future<void> deleteCategoryLocally(int id) async {
    final db = await appDatabase.database;
    await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteCategoryByLocalId(String localId) async {
    final db = await appDatabase.database;
    await db.delete(
      'categories',
      where: 'local_id = ?',
      whereArgs: [localId],
    );
  }

  @override
  Future<void> clear() async {
    final db = await appDatabase.database;
    await db.delete('categories');
  }

  SyncStatus _parseSyncStatus(String? val) {
    switch (val) {
      case 'pendingCreate':
        return SyncStatus.pendingCreate;
      case 'pendingUpdate':
        return SyncStatus.pendingUpdate;
      case 'pendingDelete':
        return SyncStatus.pendingDelete;
      default:
        return SyncStatus.synced;
    }
  }
}
