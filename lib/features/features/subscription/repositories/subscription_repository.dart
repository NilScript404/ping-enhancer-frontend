import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:my_app/features/home/models/server_config.dart';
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
  final Dio _dio;

  /// Flip to true ONLY while testing UI before the backend endpoint is live.
  /// Must be false before merging to main.
  final bool useMockPlans;

  SubscriptionRepository(this._dio, {this.useMockPlans = false});

  /// GET /api/subscriptions/plans (public, no JWT required)
  Future<List<SubscriptionPlan>> fetchPlans() async {
    if (useMockPlans) {
      return const [
        SubscriptionPlan(
          tier: 'Pulse',
          months: 1,
          durationDays: 30,
          priceCents: 499,
          priceUsd: 4.99,
          discountPercent: 0,
        ),
        SubscriptionPlan(
          tier: 'Vortex',
          months: 3,
          durationDays: 90,
          priceCents: 1199,
          priceUsd: 11.99,
          discountPercent: 20,
        ),
        SubscriptionPlan(
          tier: 'Apex',
          months: 6,
          durationDays: 180,
          priceCents: 1999,
          priceUsd: 19.99,
          discountPercent: 33,
        ),
      ];
    }

    try {
      final response = await _dio.get('/api/subscriptions/plans');
      debugPrint(
        'GET /api/subscriptions/plans -> ${response.statusCode}: ${response.data}',
      );
      final list = _extractList(response.data, fallbackKey: 'plans');
      return list
          .map(
            (e) => SubscriptionPlan.fromJson(
          Map<String, dynamic>.from(e as Map),
        ),
      )
          .toList();
    } on DioException catch (e) {
      debugPrint(
        'fetchPlans DioException: ${e.type} | ${e.response?.statusCode} | ${e.response?.data}',
      );
      throw _parseError(e, 'Failed to load subscription plans.');
    } catch (e) {
      debugPrint('fetchPlans parse error: $e');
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
  Future<List<ServerConfig>?> fetchPaidConfigs() async {
    try {
      final response = await _dio.get('/api/subscriptions/configs');
      final list = _extractList(response.data, fallbackKey: 'configs');
      return list
          .map(
            (e) => ServerConfig.fromJson(
          Map<String, dynamic>.from(e as Map),
        ),
      )
          .toList();
    } on DioException catch (e) {
      final err = _parseError(e, 'Failed to load subscription configs.');
      if (err.statusCode == 404 && err.code == 'NO_ACTIVE_SUBSCRIPTION') {
        return null;
      }
      throw err;
    }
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