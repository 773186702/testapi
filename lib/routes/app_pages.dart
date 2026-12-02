import 'package:get/get.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/categories/presentation/pages/category_page.dart';
import 'auth_guard_middleware.dart';

class AppPages {
  static const initial = '/login';

  static final routes = [
    GetPage(
      name: '/login',
      page: () => const LoginScreen(),
      middlewares: [AuthGuardMiddleware()],
    ),
    GetPage(
      name: '/register',
      page: () => const RegisterScreen(),
      middlewares: [AuthGuardMiddleware()],
    ),
    GetPage(
      name: '/categories',
      page: () => const CategoryPage(),
      middlewares: [AuthGuardMiddleware()],
    ),
  ];
}
