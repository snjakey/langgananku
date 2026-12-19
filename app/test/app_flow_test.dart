import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:langgananku/data/demo_data.dart';
import 'package:langgananku/data/subscriptions_provider.dart';

import 'helpers/test_helpers.dart';

void main() {
  testWidgets('beranda menampilkan total, tagihan terdekat, dan grafik', (
    tester,
  ) async {
    final prefs = await createTestPrefs(items: DemoData.subscriptions);
    await pumpTestApp(tester, prefs);

    expect(find.text('Kelola langgananmu'), findsOneWidget);
    final total = tester.widget<Text>(find.byKey(const Key('home-total')));
    expect(total.data, '415.900');
    expect(find.text('Pengeluaran per kategori'), findsOneWidget);
    expect(find.text('Produktivitas'), findsOneWidget);
    expect(find.byKey(const Key('subscription-card-netflix')), findsOneWidget);
    expect(find.text('Netflix Premium'), findsNWidgets(2));
    expect(find.text('3 hari lagi'), findsOneWidget);
    expect(find.text('• 6 aktif'), findsOneWidget);
  });

  testWidgets('beranda kosong lalu tambah langganan berhasil', (tester) async {
    final prefs = await createTestPrefs();
    await pumpTestApp(tester, prefs);

    expect(find.textContaining('Mulai rapikan'), findsOneWidget);
    await tester.tap(find.byKey(const Key('empty-add')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('name-field')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('name-field')),
      'Vidio Premier',
    );
    await tester.enterText(find.byKey(const Key('cost-field')), '39000');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Vidio Premier'), findsNWidgets(2));
    final total = tester.widget<Text>(find.byKey(const Key('home-total')));
    expect(total.data, '39.000');
    expect(find.byKey(const Key('empty-add')), findsNothing);

    final stored = prefs.getString(SubscriptionsNotifier.storageKey);
    expect(stored, contains('Vidio Premier'));
    expect(stored, contains('39000'));
  });

  testWidgets('validasi form menampilkan pesan dalam bahasa Indonesia', (
    tester,
  ) async {
    final prefs = await createTestPrefs();
    await pumpTestApp(tester, prefs, location: '/add');

    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Nama langganan wajib diisi'), findsOneWidget);
    expect(find.text('Masukkan biaya lebih dari Rp0'), findsOneWidget);
  });

  testWidgets('toggle nonaktif mengeluarkan langganan dari total', (
    tester,
  ) async {
    final prefs = await createTestPrefs(items: DemoData.subscriptions);
    await pumpTestApp(tester, prefs, location: '/detail/netflix');

    expect(find.byKey(const Key('detail-name')), findsOneWidget);
    await tester.tap(find.byKey(const Key('detail-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Nonaktif'), findsOneWidget);

    await tester.tap(find.byKey(const Key('detail-back')));
    await tester.pumpAndSettle();

    final total = tester.widget<Text>(find.byKey(const Key('home-total')));
    expect(total.data, '361.900');
    expect(find.byKey(const Key('subscription-card-netflix')), findsOneWidget);
  });

  testWidgets('ubah biaya lewat form memperbarui detail', (tester) async {
    final prefs = await createTestPrefs(items: DemoData.subscriptions);
    await pumpTestApp(tester, prefs, location: '/detail/netflix');

    await tester.ensureVisible(find.byKey(const Key('detail-edit')));
    await tester.tap(find.byKey(const Key('detail-edit')));
    await tester.pumpAndSettle();

    expect(find.text('Ubah langganan'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('cost-field')), '60000');
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('detail-name')), findsOneWidget);
    expect(find.text('Rp60.000'), findsWidgets);
    expect(find.text('Rp20.000'), findsOneWidget);
  });

  testWidgets('hapus langganan meminta konfirmasi lalu menghapus', (
    tester,
  ) async {
    final prefs = await createTestPrefs(items: DemoData.subscriptions);
    await pumpTestApp(tester, prefs, location: '/detail/netflix');

    await tester.ensureVisible(find.byKey(const Key('detail-delete')));
    await tester.tap(find.byKey(const Key('detail-delete')));
    await tester.pumpAndSettle();

    expect(find.text('Hapus langganan?'), findsOneWidget);
    expect(find.textContaining('tidak bisa dibatalkan'), findsWidgets);

    await tester.tap(find.byKey(const Key('confirm-delete')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('subscription-card-netflix')), findsNothing);
    final total = tester.widget<Text>(find.byKey(const Key('home-total')));
    expect(total.data, '361.900');
    expect(
      prefs.getString(SubscriptionsNotifier.storageKey),
      isNot(contains('netflix')),
    );
  });

  testWidgets('detail tahunan menampilkan ekuivalen bulanan dan patungan', (
    tester,
  ) async {
    final prefs = await createTestPrefs(items: DemoData.subscriptions);
    await pumpTestApp(tester, prefs, location: '/detail/canva');

    expect(find.text('Canva Pro'), findsOneWidget);
    final monthlyStat = tester.widget<Text>(
      find.byKey(const Key('stat-Biaya per bulan')),
    );
    expect(monthlyStat.data, 'Rp108.250');
    final perPersonStat = tester.widget<Text>(
      find.byKey(const Key('stat-Patungan per orang')),
    );
    expect(perPersonStat.data, 'Rp649.500');
    expect(find.text('2 orang · per tahun'), findsOneWidget);
    expect(find.text('Rp1.299.000'), findsOneWidget);
  });
}
