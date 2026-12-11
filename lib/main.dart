// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'core/network/api_service.dart';
import 'core/network/dio_client.dart';
import 'core/network/network_service.dart';
import 'core/network/global_connection_banner.dart';
import 'core/storage/token_storage_service.dart';
import 'core/storage/category_local_source.dart';
import 'core/storage/drift_category_local_source.dart';
import 'core/storage/hive_category_local_source.dart';

import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/categories/data/repositories/category_repository.dart';
import 'features/categories/presentation/controllers/category_controller.dart';
import 'routes/app_pages.dart';

const bool useHiveStorage = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await GetStorage.init();

  final storageService = Get.put(TokenStorageService());
  final dioClient = Get.put(DioClient(storageService));
  final apiService = Get.put(ApiService(dioClient));
  final networkService = Get.put(NetworkService());

  final CategoryLocalSource localSource = useHiveStorage
      ? HiveCategoryLocalSource()
      : DriftCategoryLocalSource();

  final authRepository = Get.put(AuthRepository(apiService));
  final categoryRepository = Get.put(CategoryRepository(apiService, localSource, networkService));

  Get.put(AuthController(authRepository, storageService));
  Get.lazyPut(() => CategoryController(categoryRepository, networkService), fenix: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'API Taklif Offline-First',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      builder: (context, child) {
        return GlobalConnectionBanner(child: child ?? const SizedBox.shrink());
      },
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      locale: const Locale('ar', 'SA'),
      fallbackLocale: const Locale('en', 'US'),
    );
  }
}
