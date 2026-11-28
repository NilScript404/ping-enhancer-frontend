
import 'dart:async';

import 'package:wireguard_flutter_plus/wireguard_flutter_plus.dart';

class HomeVpnService {
  final _wireguard = WireGuardFlutter.instance;

  StreamSubscription<VpnStage>? _stageSubscription;

  Future<void> initialize() async {
    await _wireguard.initialize(
      interfaceName: 'wg0',
      vpnName: 'Ping Enhancer',
    );
  }

  Future<VpnStage> currentStage() => _wireguard.stage();

  Stream<VpnStage> get stageStream => _wireguard.vpnStageSnapshot;

  void listen(void Function(VpnStage) onStage) {
    _stageSubscription?.cancel();
    _stageSubscription = stageStream.listen(onStage);
  }

  Future<void> connect({
    required String serverAddress,
    required String config,
    required List<String> includedApps,
  }) {
    return _wireguard.startVpn(
      serverAddress: serverAddress,
      wgQuickConfig: config,
      providerBundleIdentifier: 'com.example.my_app',
      includedApps: includedApps.isNotEmpty ? includedApps : null,
    );
  }

  Future<void> disconnect() => _wireguard.stopVpn();

  Future<void> dispose() async {
    await _stageSubscription?.cancel();
  }
}
