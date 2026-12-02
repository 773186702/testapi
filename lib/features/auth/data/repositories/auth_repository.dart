import '../../../../core/network/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiService _apiService;

  AuthRepository(this._apiService);

  Future<AuthResponseModel> login(String username, String password) async {
    final response = await _apiService.post(
      ApiConstants.login,
      data: {
        'username': username,
        'password': password,
      },
    );
    if (response is Map<String, dynamic>) {
      return AuthResponseModel.fromJson(response);
    }
    throw 'استجابة غير متوقعة من السيرفر عند تسجيل الدخول.';
  }

  Future<void> register(String username, String email, String password) async {
    await _apiService.post(
      ApiConstants.register,
      data: {
        'username': username,
        'email': email,
        'password': password,
      },
    );
  }

  Future<UserModel> getCurrentUser() async {
    final response = await _apiService.get(ApiConstants.me);
    if (response is Map<String, dynamic>) {
      return UserModel.fromJson(response);
    }
    throw 'استجابة غير متوقعة من السيرفر عند جلب بيانات المستخدم.';
  }
}
