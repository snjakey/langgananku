import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme.dart';
import 'data/demo_data.dart';
import 'data/subscriptions_provider.dart';
import 'router.dart';

class LangganankuApp extends StatefulWidget {
  const LangganankuApp({super.key, this.initialLocation = '/'});

  final String initialLocation;

  @override
  State<LangganankuApp> createState() => _LangganankuAppState();
}

class _LangganankuAppState extends State<LangganankuApp> {
  late final router = createRouter(initialLocation: widget.initialLocation);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Langgananku',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
      locale: const Locale('id'),
      supportedLocales: const [Locale('id'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 0.9,
        maxScaleFactor: 1.25,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

/// Menyiapkan data contoh saat dibuka dengan demo=1 atau --dart-define=DEMO=true.
Future<void> seedDemoIfNeeded(SharedPreferences prefs) async {
  const demoBuild = bool.fromEnvironment('DEMO');
  final demoQuery = Uri.base.queryParameters['demo'] == '1';
  if (!demoBuild && !demoQuery) return;
  if (prefs.getString(SubscriptionsNotifier.storageKey) != null) return;
  await prefs.setString(
    SubscriptionsNotifier.storageKey,
    jsonEncode(DemoData.subscriptions.map((item) => item.toJson()).toList()),
  );
}
