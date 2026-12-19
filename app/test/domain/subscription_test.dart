import 'package:flutter_test/flutter_test.dart';
import 'package:langgananku/domain/subscription.dart';

void main() {
  final base = Subscription(
    id: 'netflix',
    name: 'Netflix Premium',
    cost: 54000,
    cycle: BillingCycle.monthly,
    startDate: DateTime(2024, 3, 17),
    people: 3,
    category: SubscriptionCategory.hiburan,
  );

  test('biaya bulanan langganan tahunan memakai ekuivalen bulanan', () {
    final canva = base.copyWith(
      id: 'canva',
      cost: 1299000,
      cycle: BillingCycle.yearly,
      people: 2,
    );
    expect(canva.monthlyCost, 108250);
    expect(canva.perPersonCost, 649500);
  });

  test('perhitungan tagihan mengikuti aturan bisnis', () {
    expect(base.monthlyCost, 54000);
    expect(base.perPersonCost, 18000);
    expect(
      base.nextBillingDate(DateTime(2026, 12, 14)),
      DateTime(2026, 12, 17),
    );
    expect(base.daysUntilBilling(DateTime(2026, 12, 14)), 3);
    expect(base.isReminderDue(DateTime(2026, 12, 14)), isTrue);
    expect(base.isReminderDue(DateTime(2026, 12, 10)), isFalse);
  });

  test('copyWith hanya mengubah field yang diberikan', () {
    final updated = base.copyWith(name: 'Netflix Premium 4K', people: 4);
    expect(updated.name, 'Netflix Premium 4K');
    expect(updated.people, 4);
    expect(updated.cost, 54000);
    expect(updated.cycle, BillingCycle.monthly);
    expect(updated.category, SubscriptionCategory.hiburan);
  });

  test('serialisasi JSON bolak-balik mempertahankan data', () {
    final json = base.copyWith(isActive: false).toJson();
    expect(json['startDate'], '2024-03-17');
    expect(json['cycle'], 'monthly');
    expect(json['category'], 'hiburan');

    final restored = Subscription.fromJson(json);
    expect(restored.id, base.id);
    expect(restored.name, base.name);
    expect(restored.cost, base.cost);
    expect(restored.cycle, BillingCycle.monthly);
    expect(restored.startDate, DateTime(2024, 3, 17));
    expect(restored.people, 3);
    expect(restored.category, SubscriptionCategory.hiburan);
    expect(restored.isActive, isFalse);
  });

  test('fromJson memakai default aman untuk data rusak', () {
    final item = Subscription.fromJson({
      'id': 'x',
      'name': 'Langganan',
      'cost': 1000,
      'startDate': 'bukan-tanggal',
    });
    expect(item.cycle, BillingCycle.monthly);
    expect(item.category, SubscriptionCategory.lainnya);
    expect(item.people, 1);
    expect(item.isActive, isTrue);
    expect(item.startDate, DateTime(2026, 1, 1));
  });
}
