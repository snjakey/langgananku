import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/subscription.dart';

/// Di-override di main() dengan instance SharedPreferences yang sudah siap.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw UnimplementedError('sharedPreferencesProvider belum di-override'),
);

/// Sumber waktu tunggal agar widget test bisa memakai tanggal tetap.
final todayProvider = Provider<DateTime>((ref) => DateTime.now());

class SubscriptionsNotifier extends Notifier<List<Subscription>> {
  static const storageKey = 'subscriptions_v1';

  @override
  List<Subscription> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Subscription.fromJson)
          .where((item) => item.id.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  void _commit(List<Subscription> next) {
    state = List.unmodifiable(next);
    final prefs = ref.read(sharedPreferencesProvider);
    unawaited(
      prefs.setString(
        storageKey,
        jsonEncode(next.map((e) => e.toJson()).toList()),
      ),
    );
  }

  String _newId() {
    final base = DateTime.now().microsecondsSinceEpoch;
    var candidate = base.toString();
    var suffix = 0;
    while (state.any((item) => item.id == candidate)) {
      suffix++;
      candidate = '$base-$suffix';
    }
    return candidate;
  }

  Subscription add({
    required String name,
    required int cost,
    required BillingCycle cycle,
    required DateTime startDate,
    required int people,
    required SubscriptionCategory category,
    required bool isActive,
  }) {
    final item = Subscription(
      id: _newId(),
      name: name.trim(),
      cost: cost,
      cycle: cycle,
      startDate: DateTime(startDate.year, startDate.month, startDate.day),
      people: people,
      category: category,
      isActive: isActive,
    );
    _commit([...state, item]);
    return item;
  }

  void update(Subscription updated) {
    _commit([for (final item in state) item.id == updated.id ? updated : item]);
  }

  void remove(String id) {
    _commit(state.where((item) => item.id != id).toList(growable: false));
  }

  void toggleActive(String id, {bool? isActive}) {
    _commit([
      for (final item in state)
        if (item.id == id)
          item.copyWith(isActive: isActive ?? !item.isActive)
        else
          item,
    ]);
  }

  Subscription? findById(String id) {
    for (final item in state) {
      if (item.id == id) return item;
    }
    return null;
  }
}

final subscriptionsProvider =
    NotifierProvider<SubscriptionsNotifier, List<Subscription>>(
      SubscriptionsNotifier.new,
    );

/// Total biaya bulanan dari langganan aktif saja.
final monthlyTotalProvider = Provider<int>((ref) {
  final items = ref.watch(subscriptionsProvider);
  return items
      .where((item) => item.isActive)
      .fold<int>(0, (total, item) => total + item.monthlyCost);
});

/// Total biaya bulanan per kategori (hanya langganan aktif).
final categoryTotalsProvider = Provider<Map<SubscriptionCategory, int>>((ref) {
  final items = ref.watch(subscriptionsProvider);
  final totals = <SubscriptionCategory, int>{};
  for (final item in items.where((item) => item.isActive)) {
    totals.update(
      item.category,
      (value) => value + item.monthlyCost,
      ifAbsent: () => item.monthlyCost,
    );
  }
  return totals;
});
