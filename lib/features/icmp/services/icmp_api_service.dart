import 'package:my_app/core/data/config_repository.dart';
import 'package:my_app/features/icmp/models/ping_target.dart';

class IcmpApiService {
  IcmpApiService(this._configRepository);

  final ConfigRepository _configRepository;

  void addListener(void Function() listener) =>
      _configRepository.addListener(listener);
  void removeListener(void Function() listener) =>
      _configRepository.removeListener(listener);

  Future<List<PingTarget>> fetchTargets() async {
    final configs = await _configRepository.ensureLoaded();
    return configs.map((config) => PingTarget(
      countryCode: config.location,
      name: config.name,
      type: config.routeType,
      routeAddress: config.routeAddress,
      min: 0,
      avg: 0,
      max: 0,
      loss: 0,
    )).toList(growable: false);
  }
}