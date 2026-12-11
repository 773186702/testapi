import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../constants/api_constants.dart';

class NetworkService extends GetxService {
  final Connectivity _connectivity = Connectivity();
  final Dio _dio = Dio();
  
  final RxBool isOnline = false.obs;
  
  @override
  void onInit() {
    super.onInit();
    _initNetworkMonitoring();
  }

  void _initNetworkMonitoring() {
    // Initial check
    checkConnection();

    // Listen to connectivity changes
    _connectivity.onConnectivityChanged.listen((results) {
      // connectivity_plus 6+ returns List<ConnectivityResult>
      final hasConnection = results.any((result) => result != ConnectivityResult.none);
      if (hasConnection) {
        checkConnection();
      } else {
        isOnline.value = false;
      }
    });
  }

  Future<bool> checkConnection() async {
    try {
      final connectivityResults = await _connectivity.checkConnectivity();
      final hasNetwork = connectivityResults.any((result) => result != ConnectivityResult.none);
      if (!hasNetwork) {
        isOnline.value = false;
        return false;
      }

      // Real HTTP HEAD check to server
      final response = await _dio.head(
        ApiConstants.baseUrl,
        options: Options(
          receiveTimeout: const Duration(seconds: 5),
          sendTimeout: const Duration(seconds: 5),
        ),
      );
      
      final online = response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 500;
      isOnline.value = online;
      return online;
    } catch (e) {
      // Even if HEAD fails, if status code was received or general network is up, or fallback
      // But requirement states: "فحص HTTP HEAD حقيقي لرابط الخادم"
      isOnline.value = false;
      return false;
    }
  }
}
