import 'package:dio/dio.dart';

import '../device/device_id_service.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

class ApiClient {
  ApiClient({
    required TokenStorage tokenStorage,
    required DeviceIdService deviceIdService,
    required UnauthorizedCallback onUnauthorized,
    String? baseUrl,
  }) : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? ApiClient.baseUrl,
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 20),
            sendTimeout: const Duration(seconds: 20),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    dio.interceptors.add(
      AuthInterceptor(
        tokenStorage: tokenStorage,
        deviceIdService: deviceIdService,
        onUnauthorized: onUnauthorized,
      ),
    );
  }

  // Android Emulator -> host machine. Change this single value for a device
  // on the same LAN or a production HTTPS endpoint.
  static const String baseUrl = 'http://10.0.2.2:3000';

  final Dio dio;
}