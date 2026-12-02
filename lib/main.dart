// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'core/network/api_service.dart';
import 'core/network/dio_client.dart';
import 'core/storage/token_storage_service.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/categories/data/repositories/category_repository.dart';
import 'features/categories/presentation/controllers/category_controller.dart';
import 'routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize GetStorage
  await GetStorage.init();

  // 1. Core Services
  final storageService = Get.put(TokenStorageService());
  final dioClient = Get.put(DioClient(storageService));
  final apiService = Get.put(ApiService(dioClient));

  // 2. Repositories
  final authRepository = Get.put(AuthRepository(apiService));
  final categoryRepository = Get.put(CategoryRepository(apiService));

  // 3. Controllers
  Get.put(AuthController(authRepository, storageService));
  Get.lazyPut(() => CategoryController(categoryRepository), fenix: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'API Taklif',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      locale: const Locale('ar', 'SA'),
      fallbackLocale: const Locale('en', 'US'),
    );
  }
}
