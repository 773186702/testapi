import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../core/storage/token_storage_service.dart';

class AuthGuardMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final storage = Get.find<TokenStorageService>();
    
    // If the user has a token, they are authenticated.
    // If they try to go to login or register, redirect to categories.
    // If they try to go to categories without a token, redirect to login.
    
    final isAuthenticated = storage.hasToken();
    
    if (isAuthenticated) {
      if (route == '/login' || route == '/register') {
        return const RouteSettings(name: '/categories');
      }
    } else {
      if (route == '/categories') {
        return const RouteSettings(name: '/login');
      }
    }
    
    return null;
  }
}
