import 'package:flutter/material.dart';

import 'billing.dart' as billing;

enum BillingCycle {
  monthly('Bulanan', false),
  yearly('Tahunan', true);

  const BillingCycle(this.label, this.isYearly);

  final String label;
  final bool isYearly;

  static BillingCycle fromName(String? value) => BillingCycle.values.firstWhere(
    (cycle) => cycle.name == value,
    orElse: () => BillingCycle.monthly,
  );
}

enum SubscriptionCategory {
  hiburan('Hiburan', Color(0xFFEC4899), Icons.movie_outlined),
  musik('Musik', Color(0xFF10B981), Icons.music_note_outlined),
  produktivitas(
    'Produktivitas',
    Color(0xFF8B5CF6),
    Icons.design_services_outlined,
  ),
  cloud('Cloud', Color(0xFF0EA5E9), Icons.cloud_outlined),
  kesehatan('Kesehatan', Color(0xFFF59E0B), Icons.favorite_border_outlined),
  lainnya('Lainnya', Color(0xFF64748B), Icons.apps_outlined);

  const SubscriptionCategory(this.label, this.color, this.icon);

  final String label;
  final Color color;
  final IconData icon;

  static SubscriptionCategory fromName(String? value) =>
      SubscriptionCategory.values.firstWhere(
        (category) => category.name == value,
        orElse: () => SubscriptionCategory.lainnya,
      );
}

class Subscription {
  const Subscription({
    required this.id,
    required this.name,
    required this.cost,
    required this.cycle,
    required this.startDate,
    required this.people,
    required this.category,
    this.isActive = true,
  });

  final String id;
  final String name;
  final int cost;
  final BillingCycle cycle;
  final DateTime startDate;
  final int people;
  final SubscriptionCategory category;
  final bool isActive;

  int get monthlyCost => billing.monthlyCost(cost, isYearly: cycle.isYearly);

  int get perPersonCost => billing.perPersonCost(cost, people);

  DateTime nextBillingDate(DateTime today) => billing.nextBillingDate(
    startDate: startDate,
    isYearly: cycle.isYearly,
    today: today,
  );

  int daysUntilBilling(DateTime today) => billing.daysUntilBilling(
    startDate: startDate,
    isYearly: cycle.isYearly,
    today: today,
  );

  bool isReminderDue(DateTime today, {int threshold = 3}) =>
      billing.isReminderDue(
        startDate: startDate,
        isYearly: cycle.isYearly,
        today: today,
        threshold: threshold,
      );

  Subscription copyWith({
    String? id,
    String? name,
    int? cost,
    BillingCycle? cycle,
    DateTime? startDate,
    int? people,
    SubscriptionCategory? category,
    bool? isActive,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      cost: cost ?? this.cost,
      cycle: cycle ?? this.cycle,
      startDate: startDate ?? this.startDate,
      people: people ?? this.people,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'cost': cost,
    'cycle': cycle.name,
    'startDate':
        '${startDate.year.toString().padLeft(4, '0')}-'
        '${startDate.month.toString().padLeft(2, '0')}-'
        '${startDate.day.toString().padLeft(2, '0')}',
    'people': people,
    'category': category.name,
    'isActive': isActive,
  };

  static Subscription fromJson(Map<String, dynamic> json) {
    final parsed = DateTime.tryParse(json['startDate'] as String? ?? '');
    return Subscription(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Tanpa nama',
      cost: (json['cost'] as num?)?.toInt() ?? 0,
      cycle: BillingCycle.fromName(json['cycle'] as String?),
      startDate: parsed ?? DateTime(2026, 1, 1),
      people: (json['people'] as num?)?.toInt() ?? 1,
      category: SubscriptionCategory.fromName(json['category'] as String?),
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}

/// Palet visual merek untuk ikon huruf. Tidak butuh aset eksternal.
class BrandStyle {
  const BrandStyle({required this.label, required this.color});

  final String label;
  final Color color;

  static BrandStyle of(Subscription subscription) {
    final name = subscription.name.toLowerCase();
    if (name.contains('netflix')) {
      return const BrandStyle(label: 'N', color: Color(0xFFE50914));
    }
    if (name.contains('spotify')) {
      return const BrandStyle(label: 'S', color: Color(0xFF1DB954));
    }
    if (name.contains('disney')) {
      return const BrandStyle(label: 'D+', color: Color(0xFF1F2937));
    }
    if (name.contains('canva')) {
      return const BrandStyle(label: 'C', color: Color(0xFF00C4CC));
    }
    if (name.contains('icloud') || name.contains('apple')) {
      return const BrandStyle(label: 'i', color: Color(0xFF0EA5E9));
    }
    if (name.contains('notion')) {
      return const BrandStyle(label: 'N', color: Color(0xFF111827));
    }
    if (name.contains('youtube')) {
      return const BrandStyle(label: 'Y', color: Color(0xFFFF0000));
    }
    final letter = subscription.name.trim().isEmpty
        ? '?'
        : subscription.name.trim()[0];
    return BrandStyle(
      label: letter.toUpperCase(),
      color: subscription.category.color,
    );
  }
}
