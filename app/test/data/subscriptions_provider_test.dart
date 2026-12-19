import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:langgananku/data/subscriptions_provider.dart';
import 'package:langgananku/domain/subscription.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> makeContainer({List<Subscription>? stored}) async {
    SharedPreferences.setMockInitialValues({
      if (stored != null)
        SubscriptionsNotifier.storageKey: jsonEncode(
          stored.map((item) => item.toJson()).toList(),
        ),
    });
    final prefs = await SharedPreferences.getInstance();
    return ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
  }

  test('total bulanan hanya menghitung langganan aktif', () async {
    final container = await makeContainer(
      stored: [
        Subscription(
          id: 'a',
          name: 'Aktif',
          cost: 100000,
          cycle: BillingCycle.monthly,
          startDate: DateTime(2026, 1, 1),
          people: 2,
          category: SubscriptionCategory.hiburan,
        ),
        Subscription(
          id: 'b',
          name: 'Tahunan',
          cost: 1200000,
          cycle: BillingCycle.yearly,
          startDate: DateTime(2026, 1, 1),
          people: 1,
          category: SubscriptionCategory.produktivitas,
        ),
        Subscription(
          id: 'c',
          name: 'Nonaktif',
          cost: 900000,
          cycle: BillingCycle.monthly,
          startDate: DateTime(2026, 1, 1),
          people: 1,
          category: SubscriptionCategory.hiburan,
          isActive: false,
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(monthlyTotalProvider), 200000);
    expect(container.read(categoryTotalsProvider), {
      SubscriptionCategory.hiburan: 100000,
      SubscriptionCategory.produktivitas: 100000,
    });
  });

  test(
    'tambah, ubah, toggle, dan hapus memperbarui state dan penyimpanan',
    () async {
      final container = await makeContainer();
      addTearDown(container.dispose);
      final notifier = container.read(subscriptionsProvider.notifier);

      final added = notifier.add(
        name: '  Spotify Premium  ',
        cost: 54900,
        cycle: BillingCycle.monthly,
        startDate: DateTime(2026, 12, 20),
        people: 3,
        category: SubscriptionCategory.musik,
        isActive: true,
      );
      expect(added.name, 'Spotify Premium');
      expect(container.read(subscriptionsProvider).length, 1);
      expect(container.read(monthlyTotalProvider), 54900);

      notifier.update(added.copyWith(cost: 60000));
      expect(container.read(subscriptionsProvider).single.cost, 60000);
      expect(container.read(monthlyTotalProvider), 60000);

      notifier.toggleActive(added.id);
      expect(container.read(subscriptionsProvider).single.isActive, isFalse);
      expect(container.read(monthlyTotalProvider), 0);

      notifier.toggleActive(added.id, isActive: true);
      expect(container.read(monthlyTotalProvider), 60000);

      notifier.remove(added.id);
      expect(container.read(subscriptionsProvider), isEmpty);

      final prefs = container.read(sharedPreferencesProvider);
      await Future<void>.delayed(Duration.zero);
      expect(prefs.getString(SubscriptionsNotifier.storageKey), '[]');
    },
  );

  test('data rusak tidak membuat aplikasi gagal', () async {
    SharedPreferences.setMockInitialValues({
      SubscriptionsNotifier.storageKey: 'bukan json',
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    expect(container.read(subscriptionsProvider), isEmpty);
    expect(container.read(monthlyTotalProvider), 0);
  });
}
