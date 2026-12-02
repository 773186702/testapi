// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/category_model.dart';
import '../controllers/category_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class CategoryPage extends GetView<CategoryController> {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المنتجات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Get.find<AuthController>().logout(),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.fetchCategories(),
        child: Obx(() {
          switch (controller.state.value) {
            case CategoryState.loading:
              return const Center(child: CircularProgressIndicator());
            case CategoryState.error:
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(controller.errorMessage.value, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: controller.fetchCategories,
                              child: const Text('إعادة المحاولة'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            case CategoryState.empty:
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: const Center(
                      child: Text('لا توجد عناصر حالياً. اضغط + للإضافة.'),
                    ),
                  ),
                ],
              );
            case CategoryState.success:
              return ListView.builder(
                itemCount: controller.categories.length,
                itemBuilder: (context, index) {
                  final item = controller.categories[index];
                  return ListTile(
                    title: Text(item.name),
                    subtitle: Text(
                      [
                        'السعر: ${item.price}',
                        if (item.description != null && item.description!.isNotEmpty)
                          item.description!,
                      ].join(' • '),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: item.id == null
                              ? null
                              : () => _showCategoryDialog(item: item),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: item.id == null
                              ? null
                              : () => controller.deleteCategory(item.id!),
                        ),
                      ],
                    ),
                  );
                },
              );
          }
        }),
      ),
    );
  }

  void _showCategoryDialog({CategoryModel? item}) {
    if (item != null) {
      controller.nameController.text = item.name;
      controller.priceController.text = item.price.toString();
      controller.descriptionController.text = item.description ?? '';
    } else {
      controller.nameController.clear();
      controller.priceController.clear();
      controller.descriptionController.clear();
    }

    Get.dialog(
      AlertDialog(
        title: Text(item == null ? 'إضافة منتج جديد' : 'تعديل المنتج'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller.nameController,
                decoration: const InputDecoration(hintText: 'الاسم / العنوان'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller.priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(hintText: 'السعر (مثال: 10.5)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller.descriptionController,
                decoration: const InputDecoration(hintText: 'الوصف (اختياري)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () => item?.id == null
                ? controller.addCategory()
                : controller.updateCategory(item!.id!),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
