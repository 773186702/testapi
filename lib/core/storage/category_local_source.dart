import '../../features/categories/data/models/category_model.dart';

abstract class CategoryLocalSource {
  Future<void> init();
  Future<List<CategoryModel>> getCategories();
  Future<void> saveCategory(CategoryModel category);
  Future<void> updateCategory(CategoryModel category);
  Future<void> deleteCategoryLocally(int id);
  Future<void> deleteCategoryByLocalId(String localId);
  Future<void> clear();
}
