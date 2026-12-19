import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:langgananku/data/demo_data.dart';

import 'helpers/test_helpers.dart';

/// Mengambil screenshot dengan bayangan asli (bukan blok hitam khas test).
Future<void> _capture(
  WidgetTester tester,
  String fileName,
) async {
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$fileName.png'),
  );
}

void main() {
  testWidgets('screenshot beranda', (tester) async {
    debugDisableShadows = false;
    try {
      final prefs = await createTestPrefs(items: DemoData.subscriptions);
      await pumpTestApp(tester, prefs, devicePixelRatio: 2);
      await _capture(tester, 'home');
    } finally {
      debugDisableShadows = true;
    }
  });

  testWidgets('screenshot form tambah', (tester) async {
    debugDisableShadows = false;
    try {
      final prefs = await createTestPrefs();
      await pumpTestApp(
        tester,
        prefs,
        location: '/add',
        devicePixelRatio: 2,
      );
      await tester.enterText(
        find.byKey(const Key('name-field')),
        'Spotify Premium',
      );
      await tester.enterText(find.byKey(const Key('cost-field')), '54900');
      await tester.tap(find.byKey(const Key('category-musik')));
      await tester.tap(find.byKey(const Key('people-plus')));
      await tester.tap(find.byKey(const Key('people-plus')));
      await tester.pumpAndSettle();
      await _capture(tester, 'form');
    } finally {
      debugDisableShadows = true;
    }
  });

  testWidgets('screenshot detail', (tester) async {
    debugDisableShadows = false;
    try {
      final prefs = await createTestPrefs(items: DemoData.subscriptions);
      await pumpTestApp(
        tester,
        prefs,
        location: '/detail/netflix',
        devicePixelRatio: 2,
      );
      await _capture(tester, 'detail');
    } finally {
      debugDisableShadows = true;
    }
  });

  testWidgets('screenshot beranda kosong', (tester) async {
    debugDisableShadows = false;
    try {
      final prefs = await createTestPrefs();
      await pumpTestApp(tester, prefs, devicePixelRatio: 2);
      await _capture(tester, 'empty');
    } finally {
      debugDisableShadows = true;
    }
  });
}
