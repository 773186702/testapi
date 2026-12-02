// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/category_model.dart';
import '../../data/repositories/category_repository.dart';

enum CategoryState { loading, success, error, empty }

class CategoryController extends GetxController {
  final CategoryRepository _repository;

  CategoryController(this._repository);

  final categories = <CategoryModel>[].obs;
  final state = CategoryState.loading.obs;
  final errorMessage = ''.obs;

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  void onInit() {
    fetchCategories();
    super.onInit();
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

  Future<void> addCategory() async {
    final title = nameController.text.trim();
    final priceText = priceController.text.trim();
    final description = descriptionController.text.trim();

    if (title.isEmpty) {
      Get.snackbar('خطأ', 'يرجى إدخال الاسم',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    final price = priceText.isEmpty ? 0.0 : double.tryParse(priceText);
    if (price == null || price < 0) {
      Get.snackbar('خطأ', 'يرجى إدخال سعر صحيح',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    try {
      await _repository.createCategory(
        title,
        price: price,
        description: description.isEmpty ? null : description,
      );
      _clearForm();
      Get.back(); // Close dialog
      fetchCategories();
      Get.snackbar('نجاح', 'تمت الإضافة بنجاح',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('فشل الإضافة', e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> updateCategory(int id) async {
    final title = nameController.text.trim();
    final priceText = priceController.text.trim();
    final description = descriptionController.text.trim();

    if (title.isEmpty) {
      Get.snackbar('خطأ', 'يرجى إدخال الاسم',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    final price = priceText.isEmpty ? 0.0 : double.tryParse(priceText);
    if (price == null || price < 0) {
      Get.snackbar('خطأ', 'يرجى إدخال سعر صحيح',
          backgroundColor: Colors.red, colorText: Colors.white);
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
      Get.snackbar('نجاح', 'تم التحديث بنجاح',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('فشل التحديث', e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _repository.deleteCategory(id);
      fetchCategories();
      Get.snackbar('نجاح', 'تم الحذف بنجاح',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('فشل الحذف', e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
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
