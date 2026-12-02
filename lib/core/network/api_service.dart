import 'dio_client.dart';
import 'api_error_handler.dart';

class ApiService {
  final DioClient _dioClient;

  ApiService(this._dioClient);

  Future<dynamic> get(String endpoint, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await _dioClient.dio.get(endpoint, queryParameters: queryParameters);
      return response.data;
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  Future<dynamic> post(String endpoint, {dynamic data}) async {
    try {
      final response = await _dioClient.dio.post(endpoint, data: data);
      return response.data;
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  Future<dynamic> put(String endpoint, {dynamic data}) async {
    try {
      final response = await _dioClient.dio.put(endpoint, data: data);
      return response.data;
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  Future<dynamic> delete(String endpoint, {dynamic data}) async {
    try {
      final response = await _dioClient.dio.delete(endpoint, data: data);
      return response.data;
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }
}
