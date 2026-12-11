class SubscriptionHistoryItem {
  final int id;
  final String tier;
  final int priceCents;
  final bool isActive;
  final int bytesTotal;
  final int bytesUsed;
  final int remainingDays;
  final DateTime? purchaseDate;
  final DateTime? startDate;
  final DateTime? endDate;

  const SubscriptionHistoryItem({
    required this.id,
    required this.tier,
    required this.priceCents,
    required this.isActive,
    required this.bytesTotal,
    required this.bytesUsed,
    required this.remainingDays,
    this.purchaseDate,
    this.startDate,
    this.endDate,
  });

  bool get isUnlimited => bytesTotal == 0;
  double get price => priceCents / 100.0;
  String get currency => 'USD';
  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
  String get status => isActive ? 'Active' : 'Expired';
  DateTime? get purchasedAt => purchaseDate;
  DateTime? get expiresAt => endDate;

  factory SubscriptionHistoryItem.fromJson(Map<String, dynamic> json) {
    return SubscriptionHistoryItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      tier: (json['tier'] ?? '').toString(),
      priceCents: (json['price'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] == true,
      bytesTotal: (json['bytes_total'] as num?)?.toInt() ?? 0,
      bytesUsed: (json['bytes_used'] as num?)?.toInt() ?? 0,
      remainingDays: (json['remaining_days'] as num?)?.toInt() ?? 0,
      purchaseDate: DateTime.tryParse((json['purchase_date'] ?? '').toString()),
      startDate: DateTime.tryParse((json['start_date'] ?? '').toString()),
      endDate: DateTime.tryParse((json['end_date'] ?? '').toString()),
    );
  }
}