import 'package:dio/dio.dart';

import 'package:my_app/core/network/api_client.dart';
import 'package:my_app/features/home/models/game_item.dart';
import 'package:my_app/features/home/models/server_config.dart';
import 'package:my_app/features/home/services/home_ping_service.dart';
import 'package:my_app/features/home/services/home_vpn_service.dart';

class HomeRepository {
  HomeRepository({
    Dio? dio,
    HomePingService? pingService,
    HomeVpnService? vpnService,
  })  : _dio = dio ?? ApiClient.createDio(),
        _pingService = pingService ?? HomePingService(),
        vpnService = vpnService ?? HomeVpnService();

  final Dio _dio;
  final HomePingService _pingService;
  final HomeVpnService vpnService;

  Future<List<ServerConfig>> fetchServers() async {
    final response = await _dio.get('/api/configs');
    final data = response.data as List<dynamic>;
    return data
        .map((item) => ServerConfig.fromJson(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList();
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
