import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:langgananku/app.dart';
import 'package:langgananku/data/subscriptions_provider.dart';
import 'package:langgananku/domain/subscription.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool _fontsLoaded = false;

Future<void> loadAppFonts() async {
  if (_fontsLoaded) return;
  final roboto = FontLoader('Roboto');
  for (final file in [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
  ]) {
    roboto.addFont(rootBundle.load('assets/fonts/$file'));
  }
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('assets/fonts/materialicons-regular.otf'));
  await icons.load();
  _fontsLoaded = true;
}

Future<SharedPreferences> createTestPrefs({
  List<Subscription>? items,
  Map<String, Object> extra = const {},
}) async {
  SharedPreferences.setMockInitialValues({
    if (items != null)
      SubscriptionsNotifier.storageKey: jsonEncode(
        items.map((item) => item.toJson()).toList(),
      ),
    ...extra,
  });
  return SharedPreferences.getInstance();
}

Future<void> pumpTestApp(
  WidgetTester tester,
  SharedPreferences prefs, {
  String location = '/',
  DateTime? today,
  Size size = const Size(390, 844),
  double devicePixelRatio = 1.0,
}) async {
  await loadAppFonts();
  tester.view.physicalSize = Size(
    size.width * devicePixelRatio,
    size.height * devicePixelRatio,
  );
  tester.view.devicePixelRatio = devicePixelRatio;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        todayProvider.overrideWithValue(today ?? DateTime(2026, 12, 14)),
      ],
      child: LangganankuApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
}
