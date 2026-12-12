import 'package:dio/dio.dart';

import '../../../core/device/device_id_service.dart';
import '../../../core/network/api_error.dart';
import '../../../core/storage/token_storage.dart';
import '../models/auth_user.dart';

class AuthRepository {
  AuthRepository({
    required Dio dio,
    required DeviceIdService deviceIdService,
    required TokenStorage tokenStorage,
  })  : _dio = dio,
        _deviceIdService = deviceIdService,
        _tokenStorage = tokenStorage;

  final Dio _dio;
  final DeviceIdService _deviceIdService;
  final TokenStorage _tokenStorage;

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final hwid = await _deviceIdService.getOrCreate();
    try {
      final response = await _dio.post(
        '/api/auth/login',
        data: {
          'email': email.trim(),
          'password': password,
          'hwid': hwid,
        },
        options: Options(extra: {'skipAuth': true}),
      );
      return _parseAuth(response.data, hasSubscriptionField: true);
    } on DioException catch (error) {
      throw ApiError.fromResponse(
        statusCode: error.response?.statusCode,
        data: error.response?.data,
        fallback: 'ورود ناموفق بود.',
      );
    }
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final hwid = await _deviceIdService.getOrCreate();
    try {
      final response = await _dio.post(
        '/api/auth/register',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'hwid': hwid,
        },
        options: Options(extra: {'skipAuth': true}),
      );
      return _parseAuth(response.data, hasSubscriptionField: false);
    } on DioException catch (error) {
      throw ApiError.fromResponse(
        statusCode: error.response?.statusCode,
        data: error.response?.data,
        fallback: 'ثبت‌نام ناموفق بود.',
      );
    }
  }

  AuthResult _parseAuth(dynamic data, {required bool hasSubscriptionField}) {
    if (data is! Map) {
      throw const FormatException('ساختار پاسخ احراز هویت معتبر نیست.');
    }
    final json = Map<String, dynamic>.from(data);
    // Backend's JSON tag is session_token for both register and login.
    final token = json['session_token']?.toString() ?? '';
    if (token.isEmpty) {
      throw const FormatException('توکن در پاسخ سرور وجود ندارد.');
    }
    final user = AuthUser.fromJson(json);
    final configsRaw = json['configs'];
    final configs = configsRaw is List
        ? configsRaw
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList()
        : <Map<String, dynamic>>[];
    return AuthResult(
      user: user,
      token: token,
      hasActiveSubscription:
          hasSubscriptionField && json['has_active_subscription'] == true,
      rawConfigs: configs,
    );
  }

  Future<void> logout() async {
    try {
      await _dio.post('/api/auth/logout');
    } on DioException catch (error) {
      throw ApiError.fromResponse(
        statusCode: error.response?.statusCode,
        data: error.response?.data,
        fallback: 'خروج از حساب در سرور انجام نشد.',
      );
    }
  }

  Future<void> deleteAccount() async {
    try {
      await _dio.delete('/api/auth/delete');
    } on DioException catch (error) {
      throw ApiError.fromResponse(
        statusCode: error.response?.statusCode,
        data: error.response?.data,
        fallback: 'حذف حساب ناموفق بود.',
      );
    }
  }

  Future<void> persistToken(String token) => _tokenStorage.saveToken(token);
  Future<String?> readToken() => _tokenStorage.readToken();
  Future<void> clearToken() => _tokenStorage.deleteToken();
}

class AuthResult {
  const AuthResult({
    required this.user,
    required this.token,
    required this.hasActiveSubscription,
    required this.rawConfigs,
  });

  final AuthUser user;
  final String token;
  final bool hasActiveSubscription;
  final List<Map<String, dynamic>> rawConfigs;
}