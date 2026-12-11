import 'package:dio/dio.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/storage/category_local_source.dart';
import '../../../../core/network/network_service.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final ApiService _apiService;
  final CategoryLocalSource _localSource;
  final NetworkService _networkService;

  CategoryRepository(this._apiService, this._localSource, this._networkService);

  Future<void> init() async => await _localSource.init();

  Future<List<CategoryModel>> getAllCategories() async {
    try { if (_networkService.isOnline.value) await sync(); } catch (_) {}
    return await _localSource.getCategories();
  }

  Future<CategoryModel> createCategory(String name, {double price = 0, String? description}) async {
    final localId = DateTime.now().millisecondsSinceEpoch.toString();
    final cat = CategoryModel(localId: localId, name: name, price: price, description: description, syncStatus: SyncStatus.pendingCreate);
    await _localSource.saveCategory(cat);

    if (_networkService.isOnline.value) {
      try {
        final res = await _apiService.post(ApiConstants.products, data: {'title': name, 'price': price, if (description != null) 'description': description, 'is_available': true});
        if (res is Map<String, dynamic>) {
          final srv = CategoryModel.fromJson(res).copyWith(syncStatus: SyncStatus.synced);
          await _localSource.deleteCategoryByLocalId(localId);
          await _localSource.saveCategory(srv);
          return srv;
        }
      } on DioException catch (e) {
        if ((e.response?.statusCode ?? 0) >= 400 && (e.response?.statusCode ?? 0) < 500) {
          await _localSource.deleteCategoryByLocalId(localId);
          throw 'خطأ من الخادم: تم التراجع عن العملية (Rollback).';
        }
      } catch (_) {}
    }
    return cat;
  }

  Future<void> updateCategory(int id, String name, {double price = 0, String? description}) async {
    final local = await _localSource.getCategories();
    CategoryModel? existing;
    try { existing = local.firstWhere((c) => c.id == id); } catch (_) {}

    final localId = existing?.localId ?? id.toString();
    final updated = CategoryModel(id: id, localId: localId, name: name, price: price, description: description, syncStatus: SyncStatus.pendingUpdate);
    await _localSource.updateCategory(updated);

    if (_networkService.isOnline.value) {
      try {
        await _apiService.put('/products/$id', data: {'title': name, 'price': price, 'description': description});
        await _localSource.updateCategory(updated.copyWith(syncStatus: SyncStatus.synced));
      } on DioException catch (e) {
        if ((e.response?.statusCode ?? 0) >= 400 && (e.response?.statusCode ?? 0) < 500) {
          if (existing != null) await _localSource.updateCategory(existing);
          throw 'خطأ من الخادم: تم التراجع عن التعديل (Rollback).';
        }
      } catch (_) {}
    }
  }

  Future<void> deleteCategory(int id, {bool permanent = true}) async {
    final local = await _localSource.getCategories();
    CategoryModel? target;
    try { target = local.firstWhere((c) => c.id == id); } catch (_) {}

    if (!permanent) {
      if (target != null) await _localSource.deleteCategoryByLocalId(target.localId);
      return;
    }

    if (target != null) await _localSource.updateCategory(target.copyWith(syncStatus: SyncStatus.pendingDelete));

    if (_networkService.isOnline.value) {
      try {
        await _apiService.delete('/products/$id');
        if (target != null) await _localSource.deleteCategoryByLocalId(target.localId);
      } on DioException catch (e) {
        if ((e.response?.statusCode ?? 0) >= 400 && (e.response?.statusCode ?? 0) < 500) {
          if (target != null) await _localSource.updateCategory(target);
          throw 'خطأ من الخادم: فشل الحذف النهائي.';
        }
      } catch (_) {}
    }
  }

  Future<void> sync() async {
    if (!_networkService.isOnline.value) return;
    final local = await _localSource.getCategories();

    for (var item in local) {
      try {
        if (item.syncStatus == SyncStatus.pendingCreate) {
          final res = await _apiService.post(ApiConstants.products, data: {'title': item.name, 'price': item.price, 'description': item.description, 'is_available': true});
          if (res is Map<String, dynamic>) {
            await _localSource.deleteCategoryByLocalId(item.localId);
            await _localSource.saveCategory(CategoryModel.fromJson(res).copyWith(syncStatus: SyncStatus.synced));
          }
        } else if (item.syncStatus == SyncStatus.pendingUpdate && item.id != null) {
          await _apiService.put('/products/${item.id}', data: {'title': item.name, 'price': item.price, 'description': item.description});
          await _localSource.updateCategory(item.copyWith(syncStatus: SyncStatus.synced));
        } else if (item.syncStatus == SyncStatus.pendingDelete && item.id != null) {
          await _apiService.delete('/products/${item.id}');
          await _localSource.deleteCategoryByLocalId(item.localId);
        }
      } catch (_) {}
    }

    try {
      final res = await _apiService.get(ApiConstants.products);
      if (res is List) {
        final server = res.whereType<Map<String, dynamic>>().map(CategoryModel.fromJson).toList();
        for (var srv in server) {
          final idx = local.indexWhere((l) => l.id == srv.id);
          if (idx != -1 && local[idx].syncStatus == SyncStatus.synced) {
            await _localSource.updateCategory(srv.copyWith(localId: local[idx].localId, syncStatus: SyncStatus.synced));
          } else if (idx == -1) {
            await _localSource.saveCategory(srv.copyWith(syncStatus: SyncStatus.synced));
          }
        }
      }
    } catch (_) {}
  }
}
