import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../features/home/models/server_config.dart';
import '../network/api_error.dart';

class ConfigRepository extends ChangeNotifier {
  ConfigRepository(this._dio);

  final Dio _dio;
  List<ServerConfig> _configs = [];
  bool _loaded = false;

  List<ServerConfig> get configs => List.unmodifiable(_configs);
  bool get isLoaded => _loaded;

  void setConfigs(List<ServerConfig> configs) {
    _configs = List<ServerConfig>.of(configs);
    _loaded = true;
    notifyListeners();
  }

  Future<List<ServerConfig>> fetchFreeConfigs() async {
    try {
      final response = await _dio.get(
        '/api/devices/configs',
        options: Options(extra: {'skipAuth': true}),
      );
      final parsed = _parseConfigs(response.data);
      setConfigs(parsed);
      return configs;
    } on DioException catch (error) {
      throw ApiError.fromResponse(
        statusCode: error.response?.statusCode,
        data: error.response?.data,
        fallback: 'دریافت سرورهای رایگان ناموفق بود.',
      );
    }
  }

  Future<List<ServerConfig>?> fetchSubscriptionConfigs() async {
    try {
      final response = await _dio.get('/api/subscriptions/configs');
      final parsed = _parseConfigs(response.data);
      setConfigs(parsed);
      return configs;
    } on DioException catch (error) {
      final apiError = ApiError.fromResponse(
        statusCode: error.response?.statusCode,
        data: error.response?.data,
        fallback: 'دریافت سرورهای اشتراک ناموفق بود.',
      );
      if (apiError.statusCode == 404 &&
          apiError.code == 'NO_ACTIVE_SUBSCRIPTION') {
        return null;
      }
      rethrow;
    }
  }

  Future<List<ServerConfig>> ensureLoaded() async {
    if (_loaded) return configs;
    return fetchFreeConfigs();
  }

  List<ServerConfig> _parseConfigs(dynamic data) {
    if (data is! List) {
      throw const FormatException('پاسخ سرورها آرایه نیست.');
    }
    return data
        .whereType<Map>()
        .map((item) =>
            ServerConfig.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  void clear() {
    _configs = [];
    _loaded = false;
    notifyListeners();
  }
}