import 'package:dio/dio.dart';

import '../device/device_id_service.dart';
import '../storage/token_storage.dart';

typedef UnauthorizedCallback = Future<void> Function();

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    required DeviceIdService deviceIdService,
    required UnauthorizedCallback onUnauthorized,
  })  : _tokenStorage = tokenStorage,
        _deviceIdService = deviceIdService,
        _onUnauthorized = onUnauthorized;

  final TokenStorage _tokenStorage;
  final DeviceIdService _deviceIdService;
  final UnauthorizedCallback _onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final hwid = await _deviceIdService.getOrCreate();
      options.headers['X-Device-HWID'] = hwid;

      if (options.extra['skipAuth'] != true) {
        final token = await _tokenStorage.readToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
      }
      handler.next(options);
    } catch (error) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          type: DioExceptionType.unknown,
        ),
      );
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;
    final isSkipped = request.extra['skipUnauthorizedHandler'] == true ||
        request.extra['skipAuth'] == true;
    final alreadyHandled = request.extra['unauthorizedHandled'] == true;

    if (isUnauthorized && !isSkipped && !alreadyHandled) {
      request.extra['unauthorizedHandled'] = true;
      try {
        await _onUnauthorized();
      } catch (_) {
        // The original 401 remains the request result. Session cleanup is
        // best-effort and must never hide the original API error.
      }
    }
    handler.next(err);
  }
}