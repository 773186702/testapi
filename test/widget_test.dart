import 'package:dio/dio.dart' as dio;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:testapi/core/network/api_error_handler.dart';
import 'package:testapi/core/network/api_service.dart';
import 'package:testapi/core/network/dio_client.dart';
import 'package:testapi/core/storage/token_storage_service.dart';
import 'package:testapi/features/auth/data/models/auth_response_model.dart';
import 'package:testapi/features/auth/data/repositories/auth_repository.dart';
import 'package:testapi/features/auth/presentation/controllers/auth_controller.dart';
import 'package:testapi/features/categories/data/models/category_model.dart';
import 'package:testapi/main.dart';

class _FakeTokenStorageService implements TokenStorageService {
  String? _accessToken;
  String? _refreshToken;
  String? _userEmail;

  @override
  Future<void> saveAuthData({
    required String accessToken,
    String? refreshToken,
    String? userEmail,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _userEmail = userEmail;
  }

  @override
  String? getAccessToken() => _accessToken;

  @override
  String? getRefreshToken() => _refreshToken;

  @override
  String? getUserEmail() => _userEmail;

  @override
  bool hasToken() => _accessToken != null && _accessToken!.isNotEmpty;

  @override
  Future<void> clearStorage() async {
    _accessToken = null;
    _refreshToken = null;
    _userEmail = null;
  }
}

void main() {
  setUp(() {
    Get.reset();
    final storageService = Get.put<TokenStorageService>(_FakeTokenStorageService());
    final dioClient = Get.put(DioClient(storageService));
    final apiService = Get.put(ApiService(dioClient));
    final authRepository = Get.put(AuthRepository(apiService));
    Get.put(AuthController(authRepository, storageService));
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('App renders login screen when unauthenticated', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('دخول'), findsOneWidget);
  });

  test('AuthResponseModel parses FastAPI Token payload', () {
    final model = AuthResponseModel.fromJson({
      'access_token': 'jwt.token.value',
      'token_type': 'bearer',
    });
    expect(model.accessToken, 'jwt.token.value');
  });

  test('CategoryModel parses FastAPI ProductResponse payload', () {
    final model = CategoryModel.fromJson({
      'id': 7,
      'title': 'Keyboard',
      'description': 'Mechanical',
      'price': 49.5,
      'is_available': true,
    });
    expect(model.id, 7);
    expect(model.name, 'Keyboard');
    expect(model.description, 'Mechanical');
    expect(model.price, 49.5);
    expect(model.isAvailable, true);
  });

  test('ApiErrorHandler formats FastAPI 422 validation errors in Arabic', () {
    final err = dio.DioException(
      requestOptions: dio.RequestOptions(path: '/auth/register'),
      type: dio.DioExceptionType.badResponse,
      response: dio.Response(
        requestOptions: dio.RequestOptions(path: '/auth/register'),
        statusCode: 422,
        data: {
          'detail': [
            {
              'loc': ['body', 'email'],
              'msg': 'value is not a valid email address',
              'type': 'value_error',
            },
          ],
        },
      ),
    );
    expect(
      ApiErrorHandler.handle(err),
      'البريد الإلكتروني: صيغة البريد الإلكتروني غير صحيحة',
    );
  });

  test('ApiErrorHandler localizes Invalid credentials and guards HTML errors', () {
    final loginErr = dio.DioException(
      requestOptions: dio.RequestOptions(path: '/auth/login'),
      type: dio.DioExceptionType.badResponse,
      response: dio.Response(
        requestOptions: dio.RequestOptions(path: '/auth/login'),
        statusCode: 401,
        data: {'detail': 'Invalid credentials'},
      ),
    );
    expect(
      ApiErrorHandler.handle(loginErr),
      'اسم المستخدم أو كلمة المرور غير صحيحة.',
    );

    final htmlErr = dio.DioException(
      requestOptions: dio.RequestOptions(path: '/products/'),
      type: dio.DioExceptionType.badResponse,
      response: dio.Response(
        requestOptions: dio.RequestOptions(path: '/products/'),
        statusCode: 502,
        data: '<!DOCTYPE html><html><body><h1>502 Bad Gateway</h1></body></html>',
      ),
    );
    expect(
      ApiErrorHandler.handle(htmlErr),
      'السيرفر غير متاح حالياً أو قيد الاستيقاظ. يرجى المحاولة بعد قليل.',
    );
  });
}
