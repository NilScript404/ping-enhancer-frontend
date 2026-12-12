
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'device_id_service.dart';

class DeviceRepository {
  DeviceRepository(this._dio, this._deviceIdService);

  final Dio _dio;
  final DeviceIdService _deviceIdService;

  Future<void>? _registration;

  Future<void> register() {
    return _registration ??= _registerOnce().whenComplete(() {
      _registration = null;
    });
  }

  Future<void> _registerOnce() async {
    final hwid = await _deviceIdService.getOrCreate();

    debugPrint('========== DEVICE REGISTRATION ==========');
    debugPrint('HWID: $hwid');

    try {
      final response = await _dio.post(
        '/api/devices/register',
        data: {'hwid': hwid},
        options: Options(extra: {'skipAuth': true}),
      );

      debugPrint('Registration status: ${response.statusCode}');
      debugPrint('Registration response: ${response.data}');
      debugPrint('=========================================');
    } on DioException catch (e) {
      debugPrint('DEVICE REGISTRATION FAILED');
      debugPrint('Status: ${e.response?.statusCode}');
      debugPrint('Response: ${e.response?.data}');
      debugPrint('Message: ${e.message}');
      debugPrint('=========================================');
      rethrow;
    }
  }
}
