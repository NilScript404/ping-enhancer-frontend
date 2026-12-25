import 'package:flutter/foundation.dart';

class DnsPreset {
  final String label;
  final String? ip; // null = Automatic (keep backend config's default DNS)

  const DnsPreset({required this.label, this.ip});
}

class DnsController extends ChangeNotifier {
  static const List<DnsPreset> presets = [
    DnsPreset(label: 'Automatic (Recommended)', ip: null),
    DnsPreset(label: 'Cloudflare (1.1.1.1)', ip: '1.1.1.1'),
    DnsPreset(label: 'Google DNS (8.8.8.8)', ip: '8.8.8.8'),
    DnsPreset(label: 'Quad9 (9.9.9.9)', ip: '9.9.9.9'),
    DnsPreset(label: 'Electro DNS (78.157.42.100)', ip: '78.157.42.100'),
    DnsPreset(label: 'Shecan DNS (178.22.122.100)', ip: '178.22.122.100'),
  ];

  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;
  DnsPreset get selectedPreset => presets[_selectedIndex];
  String? get selectedDnsIp => presets[_selectedIndex].ip;

  void selectIndex(int index) {
    if (index < 0 || index >= presets.length || index == _selectedIndex) return;
    _selectedIndex = index;
    notifyListeners();
  }
}