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
        title: const Text('المنتجات (Offline-First)'),
        actions: [
          IconButton(icon: const Icon(Icons.sync), tooltip: 'مزامنة', onPressed: () => controller.syncCategories()),
          IconButton(icon: const Icon(Icons.logout), tooltip: 'خروج', onPressed: () => Get.find<AuthController>().logout())
        ],
      ),
      floatingActionButton: FloatingActionButton(onPressed: () => _dialog(), child: const Icon(Icons.add)),
      body: Column(
        children: [
          Obx(() => Container(
                padding: const EdgeInsets.all(12),
                color: Colors.blue.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _st('الإجمالي', '${controller.totalCount}', Colors.blue.shade800),
                    _st('متزامن', '${controller.syncedCount}', Colors.green.shade800),
                    _st('معلق', '${controller.pendingCount}', Colors.orange.shade800),
                  ],
                ),
              )),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => controller.fetchCategories(),
              child: Obx(() {
                if (controller.state.value == CategoryState.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.state.value == CategoryState.error) {
                  return Center(child: Text(controller.errorMessage.value));
                }
                if (controller.state.value == CategoryState.empty) {
                  return const Center(child: Text('لا توجد عناصر حالياً.'));
                }
                return ListView.builder(
                  itemCount: controller.categories.length,
                  itemBuilder: (context, i) {
                    final item = controller.categories[i];
                    return ListTile(
                      title: Row(
                        children: [
                          Expanded(child: Text(item.name)),
                          _badge(item.syncStatus),
                        ],
                      ),
                      subtitle: Text('السعر: ${item.price}${item.description != null && item.description!.isNotEmpty ? ' • ${item.description}' : ''}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: item.id == null ? null : () => _dialog(item: item)),
                          IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: item.id == null ? null : () => _dualDelete(item.id!)),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _st(String l, String v, Color c) => Column(children: [Text(l, style: const TextStyle(fontSize: 12)), Text(v, style: TextStyle(fontWeight: FontWeight.bold, color: c))]);

  Widget _badge(SyncStatus status) {
    Color color = status == SyncStatus.synced ? Colors.green : (status == SyncStatus.pendingDelete ? Colors.blue : Colors.orange);
    String text = status == SyncStatus.synced ? 'متزامن' : (status == SyncStatus.pendingDelete ? 'حذف معلق' : 'معلق');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12), border: Border.all(color: color)),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  void _dialog({CategoryModel? item}) {
    if (item != null) {
      controller.nameController.text = item.name;
      controller.priceController.text = item.price.toString();
      controller.descriptionController.text = item.description ?? '';
    } else {
      controller.nameController.clear();
      controller.priceController.clear();
      controller.descriptionController.clear();
    }
    Get.dialog(AlertDialog(
      title: Text(item == null ? 'إضافة' : 'تعديل'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: controller.nameController, decoration: const InputDecoration(hintText: 'الاسم')),
          TextField(controller: controller.priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'السعر')),
          TextField(controller: controller.descriptionController, decoration: const InputDecoration(hintText: 'الوصف')),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('إلغاء')),
        ElevatedButton(onPressed: () => item?.id == null ? controller.addCategory() : controller.updateCategory(item!.id!), child: const Text('حفظ')),
      ],
    ));
  }

  void _dualDelete(int id) {
    Get.dialog(AlertDialog(
      title: const Text('الحذف المزدوج'),
      content: const Text('اختر طريقة الحذف:'),
      actions: [
        TextButton(onPressed: () { Get.back(); controller.deleteCategoryDual(id, false); }, child: const Text('الهاتف فقط', style: TextStyle(color: Colors.blue))),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () { Get.back(); controller.deleteCategoryDual(id, true); }, child: const Text('نهائي')),
      ],
    ));
  }
}
