// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/category_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../../../core/network/network_service.dart';

enum CategoryState { loading, success, error, empty }

class CategoryController extends GetxController {
  final CategoryRepository _repository;
  final NetworkService _networkService;

  CategoryController(this._repository, this._networkService);

  final categories = <CategoryModel>[].obs;
  final state = CategoryState.loading.obs;
  final errorMessage = ''.obs;

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();

  int get totalCount => categories.length;
  int get syncedCount => categories.where((c) => c.syncStatus == SyncStatus.synced).length;
  int get pendingCount => categories.where((c) => c.syncStatus != SyncStatus.synced).length;

  @override
  void onInit() {
    super.onInit();
    _initAndFetch();

    // Auto sync when back online
    ever(_networkService.isOnline, (online) {
      if (online) {
        syncCategories();
      }
    });
  }

  Future<void> _initAndFetch() async {
    try {
      await _repository.init();
      await fetchCategories();
    } catch (e) {
      errorMessage.value = e.toString();
      state.value = CategoryState.error;
    }
  }

  Future<void> fetchCategories() async {
    try {
      state.value = CategoryState.loading;
      final result = await _repository.getAllCategories();
      categories.assignAll(result);

      if (categories.isEmpty) {
        state.value = CategoryState.empty;
      } else {
        state.value = CategoryState.success;
      }
    } catch (e) {
      errorMessage.value = e.toString();
      state.value = CategoryState.error;
    }
  }

  Future<void> syncCategories() async {
    try {
      Get.snackbar('المزامنة', 'جاري مزامنة البيانات...', snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 2));
      await _repository.sync();
      await fetchCategories();
      Get.snackbar('نجاح', 'تمت المزامنة بنجاح', backgroundColor: Colors.green, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('فشل المزامنة', e.toString(), backgroundColor: Colors.red, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> addCategory() async {
    final title = nameController.text.trim();
    final priceText = priceController.text.trim();
    final description = descriptionController.text.trim();

    if (title.isEmpty) {
      Get.snackbar('خطأ', 'يرجى إدخال الاسم', backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    final price = priceText.isEmpty ? 0.0 : double.tryParse(priceText);
    if (price == null || price < 0) {
      Get.snackbar('خطأ', 'يرجى إدخال سعر صحيح', backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    try {
      await _repository.createCategory(
        title,
        price: price,
        description: description.isEmpty ? null : description,
      );
      _clearForm();
      Get.back();
      fetchCategories();
      Get.snackbar('نجاح', 'تمت الإضافة محلياً (Offline-First)', backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('فشل الإضافة', e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> updateCategory(int id) async {
    final title = nameController.text.trim();
    final priceText = priceController.text.trim();
    final description = descriptionController.text.trim();

    if (title.isEmpty) {
      Get.snackbar('خطأ', 'يرجى إدخال الاسم', backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    final price = priceText.isEmpty ? 0.0 : double.tryParse(priceText);
    if (price == null || price < 0) {
      Get.snackbar('خطأ', 'يرجى إدخال سعر صحيح', backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    try {
      await _repository.updateCategory(
        id,
        title,
        price: price,
        description: description.isEmpty ? null : description,
      );
      _clearForm();
      Get.back();
      fetchCategories();
      Get.snackbar('نجاح', 'تم التحديث محلياً', backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('فشل التحديث', e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> deleteCategoryDual(int id, bool permanent) async {
    try {
      await _repository.deleteCategory(id, permanent: permanent);
      fetchCategories();
      Get.snackbar('نجاح', permanent ? 'تم الحذف النهائي (وعلى الخادم)' : 'تمت الإزالة من الهاتف فقط', backgroundColor: Colors.orange, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('فشل الحذف', e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  void _clearForm() {
    nameController.clear();
    priceController.clear();
    descriptionController.clear();
  }

  @override
  void onClose() {
    nameController.dispose();
    priceController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}
