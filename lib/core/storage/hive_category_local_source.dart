import 'package:hive_flutter/hive_flutter.dart';
import '../../features/categories/data/models/category_model.dart';
import 'category_local_source.dart';

class HiveCategoryLocalSource implements CategoryLocalSource {
  static const String boxName = 'categories_hive_box';
  late Box<Map> _box;

  @override
  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isBoxOpen(boxName)) {
      _box = await Hive.openBox<Map>(boxName);
    } else {
      _box = Hive.box<Map>(boxName);
    }
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    if (!Hive.isBoxOpen(boxName)) {
      _box = await Hive.openBox<Map>(boxName);
    }
    return _box.values.map((map) {
      final converted = Map<String, dynamic>.from(map);
      return CategoryModel.fromJson(converted);
    }).toList();
  }

  @override
  Future<void> saveCategory(CategoryModel category) async {
    if (!Hive.isBoxOpen(boxName)) {
      _box = await Hive.openBox<Map>(boxName);
    }
    await _box.put(category.localId, category.toJson());
  }

  @override
  Future<void> updateCategory(CategoryModel category) async {
    if (!Hive.isBoxOpen(boxName)) {
      _box = await Hive.openBox<Map>(boxName);
    }
    // Find key by localId or id
    String? keyToUpdate;
    for (var key in _box.keys) {
      final val = _box.get(key);
      if (val != null) {
        final item = CategoryModel.fromJson(Map<String, dynamic>.from(val));
        if (item.localId == category.localId || (category.id != null && item.id == category.id)) {
          keyToUpdate = key.toString();
          break;
        }
      }
    }
    if (keyToUpdate != null) {
      await _box.put(keyToUpdate, category.toJson());
    } else {
      await _box.put(category.localId, category.toJson());
    }
  }

  @override
  Future<void> deleteCategoryLocally(int id) async {
    if (!Hive.isBoxOpen(boxName)) {
      _box = await Hive.openBox<Map>(boxName);
    }
    String? keyToDelete;
    for (var key in _box.keys) {
      final val = _box.get(key);
      if (val != null) {
        final item = CategoryModel.fromJson(Map<String, dynamic>.from(val));
        if (item.id == id) {
          keyToDelete = key.toString();
          break;
        }
      }
    }
    if (keyToDelete != null) {
      await _box.delete(keyToDelete);
    }
  }

  @override
  Future<void> deleteCategoryByLocalId(String localId) async {
    if (!Hive.isBoxOpen(boxName)) {
      _box = await Hive.openBox<Map>(boxName);
    }
    await _box.delete(localId);
  }

  @override
  Future<void> clear() async {
    if (!Hive.isBoxOpen(boxName)) {
      _box = await Hive.openBox<Map>(boxName);
    }
    await _box.clear();
  }
}
