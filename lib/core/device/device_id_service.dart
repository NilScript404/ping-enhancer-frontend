import 'dart:math';

import 'package:android_id/android_id.dart';
import 'package:crypto/crypto.dart';

import 'dart:convert';
import '../storage/token_storage.dart';

/// Creates a stable app-scoped Android identifier and stores it securely.
/// Android ID is not a hardware serial number; Android scopes it to the app
/// signing key, Android user and device. A random persistent fallback is used
/// if the platform does not expose Android ID.
class DeviceIdService {
  DeviceIdService(this._storage);

  final TokenStorage _storage;
  static const AndroidId _androidId = AndroidId();

  Future<String> getOrCreate() async {
    final saved = await _storage.readDeviceId();
    if (saved != null && saved.isNotEmpty) return saved;

    String? raw;
    try {
      raw = await _androidId.getId();
    } catch (_) {
      raw = null;
    }

    final source = (raw == null || raw.isEmpty)
        ? _randomFallback()
        : raw;
    final digest = sha256.convert(utf8.encode(source)).toString().toUpperCase();
    final hwid = 'ANDR-${digest.substring(0, 4)}-${digest.substring(4, 8)}-${digest.substring(8, 12)}-${digest.substring(12, 16)}';
    await _storage.saveDeviceId(hwid);
    return hwid;
  }

  String _randomFallback() {
    final random = Random.secure();
    return List<int>.generate(32, (_) => random.nextInt(256))
        .map((e) => e.toRadixString(16).padLeft(2, '0'))
        .join();
  }
}