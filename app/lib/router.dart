import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/detail/detail_screen.dart';
import 'features/form/subscription_form_screen.dart';
import 'features/home/home_screen.dart';

GoRouter createRouter({String initialLocation = '/'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/add',
        builder: (context, state) => const SubscriptionFormScreen(),
      ),
      GoRoute(
        path: '/edit/:id',
        builder: (context, state) =>
            SubscriptionFormScreen(subscriptionId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/detail/:id',
        builder: (context, state) =>
            DetailScreen(subscriptionId: state.pathParameters['id'] ?? ''),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Halaman tidak ditemukan'),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.go('/'),
              child: const Text('Kembali ke beranda'),
            ),
          ],
        ),
      ),
    ),
  );
}
