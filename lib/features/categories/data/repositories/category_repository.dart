import '../../../../core/network/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final ApiService _apiService;

  CategoryRepository(this._apiService);

  Future<List<CategoryModel>> getAllCategories() async {
    final response = await _apiService.get(ApiConstants.products);
    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map(CategoryModel.fromJson)
          .toList();
    }
    return [];
  }

  Future<CategoryModel> createCategory(
    String name, {
    double price = 0,
    String? description,
  }) async {
    final response = await _apiService.post(
      ApiConstants.products,
      data: {
        'title': name,
        'price': price,
        if (description != null && description.isNotEmpty)
          'description': description,
        'is_available': true,
      },
    );
    if (response is Map<String, dynamic>) {
      return CategoryModel.fromJson(response);
    }
    throw 'استجابة غير متوقعة من السيرفر عند الإضافة.';
  }

  Future<void> updateCategory(
    int id,
    String name, {
    double price = 0,
    String? description,
  }) async {
    await _apiService.put(
      '/products/$id',
      data: {
        'title': name,
        'price': price,
        'description': description?.isEmpty == true ? null : description,
      },
    );
  }

  Future<void> deleteCategory(int id) async {
    await _apiService.delete('/products/$id');
  }
}
