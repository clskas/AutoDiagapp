class SubscriptionPlan {
  final String id;
  final String nameFr;
  final double priceEur;
  final List<String> features;
  final String? storeProductId;

  const SubscriptionPlan({
    required this.id,
    required this.nameFr,
    required this.priceEur,
    required this.features,
    this.storeProductId,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> j) => SubscriptionPlan(
        id: j['id'] as String,
        nameFr: j['name_fr'] as String? ?? j['id'] as String,
        priceEur: (j['price_eur'] as num?)?.toDouble() ?? 0,
        features: (j['features'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        storeProductId: j['store_product_id'] as String?,
      );
}

class UserSubscription {
  final String planId;
  final String planName;
  final String status;
  final DateTime? expiresAt;

  const UserSubscription({
    required this.planId,
    required this.planName,
    required this.status,
    this.expiresAt,
  });

  bool get isPro => planId == 'pro' && status == 'active';
  bool get isFleet => planId == 'fleet' && status == 'active';
  bool get hasProAccess => isPro || isFleet;

  factory UserSubscription.fromJson(Map<String, dynamic> j) => UserSubscription(
        planId: j['plan_id'] as String? ?? 'free',
        planName: j['plan_name'] as String? ?? 'Conducteur gratuit',
        status: j['status'] as String? ?? 'active',
        expiresAt: j['expires_at'] != null ? DateTime.tryParse(j['expires_at'] as String) : null,
      );

  static const free = UserSubscription(
    planId: 'free',
    planName: 'Conducteur gratuit',
    status: 'active',
  );
}
