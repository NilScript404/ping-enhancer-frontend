class ServerConfig {
  ServerConfig({
    required this.id,
    required this.name,
    required this.location,
    required this.routeAddress,
    required this.routeType,
    required this.value,
    required this.bytesTotal,
    required this.bytesUsed,
    required this.remainingDays,
    this.pingMs,
    this.isPinging = false,
    this.pingFailed = false,
  });

  final int id;
  final String name;
  final String location;
  final String routeAddress;
  final String routeType;
  final String value;
  final int bytesTotal;
  final int bytesUsed;
  final int remainingDays;

  int? pingMs;
  bool isPinging;
  bool pingFailed;

  bool get isDirect => routeType.toLowerCase() == 'direct';
  String get displayType => isDirect ? 'Direct' : 'IR Relay';

  String get pingLabel {
    if (isPinging) return '...';
    if (pingMs != null) return '$pingMs ms';
    if (pingFailed) return 'Timeout';
    return '-- ms';
  }

  String get wireGuardEndpoint {
    final match = RegExp(
      r'Endpoint\s*=\s*([^\s]+)',
      caseSensitive: false,
    ).firstMatch(value);

    if (match?.group(1) != null) return match!.group(1)!.trim();
    return routeAddress.contains(':') ? routeAddress : '$routeAddress:51820';
  }

  factory ServerConfig.fromJson(Map<String, dynamic> json) {
    return ServerConfig(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      routeAddress: json['route_address']?.toString() ?? '',
      routeType: json['route_type']?.toString() ?? 'relay',
      value: json['value']?.toString() ?? '',
      bytesTotal: (json['bytes_total'] as num?)?.toInt() ?? 0,
      bytesUsed: (json['bytes_used'] as num?)?.toInt() ?? 0,
      remainingDays: (json['remaining_days'] as num?)?.toInt() ?? 0,
    );
  }
  bool get isUnlimited => bytesTotal == 0;

  String get formattedTraffic {
    if (isUnlimited) return 'Unlimited';
    final usedGb = (bytesUsed / (1024 * 1024 * 1024)).toStringAsFixed(1);
    final totalGb = (bytesTotal / (1024 * 1024 * 1024)).toStringAsFixed(1);
    return '$usedGb / $totalGb GB';
  }
}
