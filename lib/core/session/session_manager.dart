import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../features/auth/models/auth_user.dart';
import '../../features/auth/repositories/auth_repository.dart';
import '../../features/home/models/server_config.dart';
import '../data/config_repository.dart';
import '../device/device_id_service.dart';
import '../device/device_repository.dart';
import '../network/api_error.dart';
import '../session/session_state.dart';

class SessionManager extends ChangeNotifier {
  SessionManager({
    required AuthRepository authRepository,
    required DeviceIdService deviceIdService,
    required DeviceRepository deviceRepository,
    required ConfigRepository configRepository,
  })  : _authRepository = authRepository,
        _deviceIdService = deviceIdService,
        _deviceRepository = deviceRepository,
        _configRepository = configRepository;

  final AuthRepository _authRepository;
  final DeviceIdService _deviceIdService;
  final DeviceRepository _deviceRepository;
  final ConfigRepository _configRepository;

  SessionStatus _status = SessionStatus.loading;
  AuthUser? _user;
  bool _hasActiveSubscription = false;
  bool _initializing = false;
  bool _handlingUnauthorized = false;
  String? _lastError;

  SessionStatus get status => _status;
  AuthUser? get user => _user;
  bool get isLoggedIn => _status.isLoggedIn;
  bool get hasActiveSubscription => _hasActiveSubscription;
  String? get lastError => _lastError;
  List<ServerConfig> get configs => _configRepository.configs;

  Future<void> initialize() async {
    if (_initializing) return;
    _initializing = true;
    _status = SessionStatus.loading;
    notifyListeners();

    try {
      await _deviceIdService.getOrCreate();
      // Register is idempotent. It also provisions the device's free configs.
      await _configRepositoryDeviceRegister();
      final token = await _authRepository.readToken();
      if (token == null || token.isEmpty) {
        await _becomeLoggedOut(loadFree: false);
        await _loadFreeConfigs();
        return;
      }
      _user = _userFromToken(token);

      try {
        final paid = await _configRepository.fetchSubscriptionConfigs();
        if (paid != null) {
          _hasActiveSubscription = true;
          _status = SessionStatus.loggedIn;
        } else {
          await _loadFreeConfigs();
          _hasActiveSubscription = false;
          _status = SessionStatus.loggedInWithoutSubscription;
        }
      } on DioException catch (error) {
        if (error.response?.statusCode == 401) {
          // AuthInterceptor already invalidated the session and loaded the
          // guest configs before forwarding the original 401.
          return;
        }
        rethrow;
      } on ApiError catch (error) {
        if (error.statusCode == 401) {
          return;
        }
        rethrow;
      }
    } catch (error) {
      _lastError = _messageFor(error);
      // Keep app usable in guest mode even when API is temporarily offline.
      await _becomeLoggedOut(loadFree: false);
      try {
        await _loadFreeConfigs();
      } catch (_) {
        // The UI can retry via refresh.
      }
    } finally {
      _initializing = false;
      notifyListeners();
    }
  }

  Future<void> _configRepositoryDeviceRegister() async {
    await _deviceRepository.register();
  }

  Future<void> _loadFreeConfigs() async {
    await _configRepository.fetchFreeConfigs();
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _lastError = null;
    notifyListeners();
    await _deviceRepository.register();
    final result = await _authRepository.login(
      email: email,
      password: password,
    );
    await _acceptAuthResult(result);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _lastError = null;
    notifyListeners();
    await _deviceRepository.register();
    final result = await _authRepository.register(
      name: name,
      email: email,
      password: password,
    );
    await _acceptAuthResult(result);
  }

  Future<void> _acceptAuthResult(AuthResult result) async {
    await _authRepository.persistToken(result.token);
    _user = result.user;
    _hasActiveSubscription = result.hasActiveSubscription;

    if (result.rawConfigs.isNotEmpty) {
      final parsed = result.rawConfigs
          .map(ServerConfig.fromJson)
          .toList(growable: false);
      _configRepository.setConfigs(parsed);
    } else if (result.hasActiveSubscription) {
      final configs = await _configRepository.fetchSubscriptionConfigs();
      if (configs == null) {
        await _loadFreeConfigs();
        _hasActiveSubscription = false;
      }
    } else {
      await _loadFreeConfigs();
    }

    _status = _hasActiveSubscription
        ? SessionStatus.loggedIn
        : SessionStatus.loggedInWithoutSubscription;
    notifyListeners();
  }

  Future<void> refreshConfigs() async {
    if (isLoggedIn) {
      final paid = await _configRepository.fetchSubscriptionConfigs();
      if (paid == null) {
        _hasActiveSubscription = false;
        _status = SessionStatus.loggedInWithoutSubscription;
        await _loadFreeConfigs();
      } else {
        _hasActiveSubscription = true;
        _status = SessionStatus.loggedIn;
      }
    } else {
      await _loadFreeConfigs();
    }
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      if (isLoggedIn) await _authRepository.logout();
    } catch (error) {
      _lastError = _messageFor(error);
    } finally {
      await _authRepository.clearToken();
      await _becomeLoggedOut(loadFree: false);
      try {
        await _loadFreeConfigs();
      } catch (error) {
        _lastError ??= _messageFor(error);
      }
      notifyListeners();
    }
  }

  Future<void> deleteAccount() async {
    try {
      await _authRepository.deleteAccount();
    } catch (error) {
      _lastError = _messageFor(error);
    } finally {
      await _authRepository.clearToken();
      await _becomeLoggedOut(loadFree: false);
      try {
        await _loadFreeConfigs();
      } catch (error) {
        _lastError ??= _messageFor(error);
      }
      notifyListeners();
    }
  }

  Future<void> handleUnauthorized() async {
    if (_handlingUnauthorized) return;
    _handlingUnauthorized = true;
    try {
      await _authRepository.clearToken();
      await _becomeLoggedOut(loadFree: false);
      try {
        await _loadFreeConfigs();
      } catch (_) {}
    } finally {
      _handlingUnauthorized = false;
      notifyListeners();
    }
  }

  Future<void> _becomeLoggedOut({required bool loadFree}) async {
    _user = null;
    _hasActiveSubscription = false;
    _status = SessionStatus.loggedOut;
    _configRepository.clear();
    if (loadFree) await _loadFreeConfigs();
    notifyListeners();
  }

  AuthUser? _userFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final normalized = base64Url.normalize(parts[1]);
      final claims = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      if (claims is! Map) return null;
      final email = claims['email']?.toString() ?? '';
      return AuthUser(
        id: (claims['user_id'] as num?)?.toInt() ?? 0,
        name: email.isEmpty ? 'User' : email.split('@').first,
        email: email,
      );
    } catch (_) {
      return null;
    }
  }

  String _messageFor(Object error) {
    if (error is ApiError) return error.message;
    if (error is DioException) {
      return error.message ?? 'خطای ارتباط با سرور.';
    }
    return error.toString();
  }
}