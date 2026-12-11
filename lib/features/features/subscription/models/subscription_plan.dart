class SubscriptionPlan {
  final String tier;
  final int months;
  final int durationDays;
  final int priceCents;
  final double priceUsd;
  final int discountPercent;

  const SubscriptionPlan({
    required this.tier,
    required this.months,
    required this.durationDays,
    required this.priceCents,
    required this.priceUsd,
    this.discountPercent = 0,
  });

  String get name => tier;

  String get formattedPrice => '\$${priceUsd.toStringAsFixed(2)}';

  String get formattedDuration => months == 1
      ? '1 Month ($durationDays days)'
      : '$months Months ($durationDays days)';

  String get description => discountPercent > 0
      ? 'Save $discountPercent% • Unlimited bandwidth'
      : 'Unlimited bandwidth • Priority gaming routes';

  List<String> get features => const [];

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    final cents = (json['price_cents'] as num?)?.toInt() ?? 0;
    final usd = (json['price_usd'] as num?)?.toDouble() ?? (cents / 100.0);

    return SubscriptionPlan(
      tier: (json['tier'] ?? '').toString(),
      months: (json['months'] as num?)?.toInt() ?? 1,
      durationDays: (json['duration_days'] as num?)?.toInt() ?? 30,
      priceCents: cents,
      priceUsd: usd,
      discountPercent: (json['discount_percent'] as num?)?.toInt() ?? 0,
    );
  }
}