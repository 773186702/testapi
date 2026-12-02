import 'package:dio/dio.dart';
import 'package:get/get.dart' as get_x;
import '../storage/token_storage_service.dart';

class AuthInterceptor extends Interceptor {
  final TokenStorageService _storageService;

  AuthInterceptor(this._storageService);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _storageService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['Content-Type'] = 'application/json';
    options.headers['Accept'] = 'application/json';
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Token expired or invalid
      await _storageService.clearStorage();
      if (get_x.Get.currentRoute != '/login' &&
          get_x.Get.currentRoute != '/register') {
        get_x.Get.offAllNamed('/login');
      }
    }
    super.onError(err, handler);
  }
}
