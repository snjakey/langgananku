import '../domain/subscription.dart';

/// Data contoh untuk mode demo (`?demo=1`) dan pengambilan screenshot.
/// Tanggal dipilih agar relevan dengan 14 Desember 2026.
abstract final class DemoData {
  static final List<Subscription> subscriptions = [
    Subscription(
      id: 'netflix',
      name: 'Netflix Premium',
      cost: 54000,
      cycle: BillingCycle.monthly,
      startDate: DateTime(2024, 3, 17),
      people: 3,
      category: SubscriptionCategory.hiburan,
    ),
    Subscription(
      id: 'spotify',
      name: 'Spotify Premium',
      cost: 54900,
      cycle: BillingCycle.monthly,
      startDate: DateTime(2025, 7, 20),
      people: 3,
      category: SubscriptionCategory.musik,
    ),
    Subscription(
      id: 'disney',
      name: 'Disney+ Hotstar',
      cost: 79000,
      cycle: BillingCycle.monthly,
      startDate: DateTime(2025, 9, 8),
      people: 4,
      category: SubscriptionCategory.hiburan,
      isActive: false,
    ),
    Subscription(
      id: 'canva',
      name: 'Canva Pro',
      cost: 1299000,
      cycle: BillingCycle.yearly,
      startDate: DateTime(2025, 1, 5),
      people: 2,
      category: SubscriptionCategory.produktivitas,
    ),
    Subscription(
      id: 'icloud',
      name: 'iCloud+ 200 GB',
      cost: 49000,
      cycle: BillingCycle.monthly,
      startDate: DateTime(2024, 11, 2),
      people: 1,
      category: SubscriptionCategory.cloud,
    ),
    Subscription(
      id: 'notion',
      name: 'Notion Plus',
      cost: 861000,
      cycle: BillingCycle.yearly,
      startDate: DateTime(2026, 2, 11),
      people: 1,
      category: SubscriptionCategory.produktivitas,
    ),
    Subscription(
      id: 'hallodoc',
      name: 'Hallo Doc',
      cost: 78000,
      cycle: BillingCycle.monthly,
      startDate: DateTime(2026, 3, 25),
      people: 1,
      category: SubscriptionCategory.kesehatan,
    ),
  ];
}
