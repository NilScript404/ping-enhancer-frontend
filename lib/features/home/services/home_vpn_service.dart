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
    String? customDns,
  }) {
    final effectiveConfig = _applyCustomDns(config, customDns);
    return _wireguard.startVpn(
      serverAddress: serverAddress,
      wgQuickConfig: effectiveConfig,
      providerBundleIdentifier: 'com.example.my_app',
      includedApps: includedApps.isNotEmpty ? includedApps : null,
    );
  }

  String _applyCustomDns(String config, String? customDns) {
    if (customDns == null || customDns.trim().isEmpty) return config;

    final dnsValue = customDns.trim();
    final lines = config.split(RegExp(r'\r?\n'));
    final output = <String>[];
    var inInterface = false;
    var dnsReplaced = false;

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
        if (inInterface && !dnsReplaced) {
          output.add('DNS = $dnsValue');
          dnsReplaced = true;
        }
        inInterface = trimmed.toLowerCase() == '[interface]';
        output.add(line);
        continue;
      }

      if (inInterface &&
          RegExp(r'^dns\s*=', caseSensitive: false).hasMatch(trimmed)) {
        if (!dnsReplaced) {
          output.add('DNS = $dnsValue');
          dnsReplaced = true;
        }
        continue;
      }

      output.add(line);
    }

    if (inInterface && !dnsReplaced) {
      output.add('DNS = $dnsValue');
    }

    return output.join('\n');
  }

  Future<void> disconnect() => _wireguard.stopVpn();

  Future<void> dispose() async {
    await _stageSubscription?.cancel();
  }
}