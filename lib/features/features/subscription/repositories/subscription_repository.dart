import 'package:dio/dio.dart';
import 'package:my_app/features/home/models/server_config.dart';
import 'package:my_app/core/data/config_repository.dart';
import 'package:my_app/features/features/subscription/models/subscription_history_item.dart';
import 'package:my_app/features/features/subscription/models/subscription_plan.dart';

class SubscriptionApiException implements Exception {
  final String code;
  final String message;
  final int? statusCode;

  const SubscriptionApiException({
    required this.code,
    required this.message,
    this.statusCode,
  });

  @override
  String toString() => message;
}

class SubscriptionRepository {
  SubscriptionRepository(
    this._dio, {
    required ConfigRepository configRepository,
  }) : _configRepository = configRepository;

  final Dio _dio;
  final ConfigRepository _configRepository;

  List<ServerConfig> get currentConfigs => _configRepository.configs;

  /// GET /api/subscriptions/plans (public, no JWT required)
  Future<List<SubscriptionPlan>> fetchPlans() async {
    try {
      final response = await _dio.get('/api/subscriptions/plans');
      final list = _extractList(response.data, fallbackKey: 'plans');
      return list
          .map(
            (e) => SubscriptionPlan.fromJson(
          Map<String, dynamic>.from(e as Map),
        ),
      )
          .toList();
    } on DioException catch (e) {
      throw _parseError(e, 'Failed to load subscription plans.');
    } catch (e) {
      throw SubscriptionApiException(
        code: 'PARSE_ERROR',
        message: 'Unexpected response format from server: $e',
      );
    }
  }

  /// POST /api/subscriptions/register (requires JWT via AuthInterceptor)
  Future<void> purchasePlan(String tier) async {
    try {
      await _dio.post(
        '/api/subscriptions/register',
        data: {'tier': tier},
      );
    } on DioException catch (e) {
      throw _parseError(e, 'Failed to complete purchase.');
    }
  }

  /// GET /api/subscriptions/configs (requires JWT)
  /// Returns null on 404 NO_ACTIVE_SUBSCRIPTION so caller falls back to Free Configs.
  Future<List<ServerConfig>?> fetchPaidConfigs() {
    // One central source of truth for Home, ICMP and subscription state.
    return _configRepository.fetchSubscriptionConfigs();
  }

  /// GET /api/subscriptions/history (requires JWT)
  Future<List<SubscriptionHistoryItem>> fetchHistory() async {
    try {
      final response = await _dio.get('/api/subscriptions/history');
      final list = _extractList(response.data, fallbackKey: 'history');
      return list
          .map(
            (e) => SubscriptionHistoryItem.fromJson(
          Map<String, dynamic>.from(e as Map),
        ),
      )
          .toList();
    } on DioException catch (e) {
      throw _parseError(e, 'Failed to load purchase history.');
    }
  }

  List<dynamic> _extractList(dynamic data, {required String fallbackKey}) {
    if (data is List<dynamic>) return data;
    if (data is Map) {
      for (final key in [fallbackKey, 'data', 'items', 'results']) {
        if (data[key] is List<dynamic>) {
          return data[key] as List<dynamic>;
        }
      }
    }
    return const [];
  }

  SubscriptionApiException _parseError(DioException e, String fallbackMessage) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;

    if (data is Map) {
      return SubscriptionApiException(
        code: (data['code'] ?? 'UNKNOWN_ERROR').toString(),
        message: (data['message'] ?? fallbackMessage).toString(),
        statusCode: statusCode,
      );
    }

    if (statusCode != null) {
      return SubscriptionApiException(
        code: 'HTTP_$statusCode',
        message: '$fallbackMessage (HTTP $statusCode)',
        statusCode: statusCode,
      );
    }

    return SubscriptionApiException(
      code: 'NETWORK_ERROR',
      message:
      '$fallbackMessage (${e.type.name}: check if backend is running on port 3000)',
    );
  }
}