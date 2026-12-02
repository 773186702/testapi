// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/storage/token_storage_service.dart';
import '../../data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  final AuthRepository _repository;
  final TokenStorageService _storageService;

  AuthController(this._repository, this._storageService);

  final isLoading = false.obs;
  
  // Controllers for TextFields
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      Get.snackbar('خطأ', 'يرجى إدخال اسم المستخدم وكلمة المرور',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    try {
      isLoading.value = true;
      final response = await _repository.login(username, password);

      if (response.accessToken.isEmpty) {
        throw 'لم يتم استلام رمز الدخول من السيرفر.';
      }

      await _storageService.saveAuthData(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
        userEmail: response.email,
      );

      // Fetch user email from /auth/me if login payload didn't include it
      if (response.email == null || response.email!.isEmpty) {
        try {
          final user = await _repository.getCurrentUser();
          if (user.email.isNotEmpty) {
            await _storageService.saveAuthData(
              accessToken: response.accessToken,
              refreshToken: response.refreshToken,
              userEmail: user.email,
            );
          }
        } catch (_) {
          // Non-fatal: accessToken is already saved
        }
      }

      passwordController.clear();
      Get.offAllNamed('/categories');
    } catch (e) {
      Get.snackbar('فشل تسجيل الدخول', e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty || email.isEmpty || password.isEmpty) {
      Get.snackbar('خطأ', 'يرجى ملء جميع الحقول',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    try {
      isLoading.value = true;
      await _repository.register(username, email, password);

      if (Get.previousRoute == '/login') {
        Get.back();
      } else {
        Get.offNamed('/login');
      }
      Get.snackbar('نجاح', 'تم إنشاء الحساب بنجاح، يمكنك الآن تسجيل الدخول',
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('فشل التسجيل', e.toString(),
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _storageService.clearStorage();
    passwordController.clear();
    emailController.clear();
    Get.offAllNamed('/login');
  }

  @override
  void onClose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
