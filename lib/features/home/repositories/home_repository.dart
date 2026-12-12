import 'package:dio/dio.dart';

import 'package:my_app/core/data/config_repository.dart';
import 'package:my_app/features/home/models/game_item.dart';
import 'package:my_app/features/home/models/server_config.dart';
import 'package:my_app/features/home/services/home_ping_service.dart';
import 'package:my_app/features/home/services/home_vpn_service.dart';

class HomeRepository {
  HomeRepository({
    required Dio dio,
    required ConfigRepository configRepository,
    HomePingService? pingService,
    HomeVpnService? vpnService,
  })  : _dio = dio,
        _configRepository = configRepository,
        _pingService = pingService ?? HomePingService(),
        vpnService = vpnService ?? HomeVpnService();

  final Dio _dio;
  final ConfigRepository _configRepository;
  final HomePingService _pingService;
  final HomeVpnService vpnService;

  List<ServerConfig> get currentServers => _configRepository.configs;
  void addConfigListener(void Function() listener) =>
      _configRepository.addListener(listener);
  void removeConfigListener(void Function() listener) =>
      _configRepository.removeListener(listener);

  Future<List<ServerConfig>> fetchServers() {
    return _configRepository.ensureLoaded();
  }

  Future<List<GameItem>> fetchGames() async {
    final response = await _dio.get('/api/games');
    final data = response.data as List<dynamic>;
    return data
        .map((item) => GameItem.fromJson(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList();
  }

  Future<int?> pingServer(ServerConfig server) {
    return _pingService.pingServer(server.routeAddress);
  }
}
