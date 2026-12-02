import 'package:get_storage/get_storage.dart';

class TokenStorageService {
  final GetStorage _storage = GetStorage();

  static const String _keyAccessToken = 'access_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyUserEmail = 'user_email';

  // Save tokens and user info
  Future<void> saveAuthData({
    required String accessToken,
    String? refreshToken,
    String? userEmail,
  }) async {
    await _storage.write(_keyAccessToken, accessToken);
    if (refreshToken != null) {
      await _storage.write(_keyRefreshToken, refreshToken);
    }
    if (userEmail != null) {
      await _storage.write(_keyUserEmail, userEmail);
    }
  }

  // Getters
  String? getAccessToken() => _storage.read<String>(_keyAccessToken);
  String? getRefreshToken() => _storage.read<String>(_keyRefreshToken);
  String? getUserEmail() => _storage.read<String>(_keyUserEmail);

  // Check if token exists
  bool hasToken() {
    final token = getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // Clear storage on logout or session expiration
  Future<void> clearStorage() async {
    await _storage.remove(_keyAccessToken);
    await _storage.remove(_keyRefreshToken);
    await _storage.remove(_keyUserEmail);
  }
}
