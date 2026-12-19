import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/subscriptions_provider.dart';
import '../../domain/subscription.dart';
import '../../widgets/brand_icon.dart';
import '../../widgets/status_pill.dart';
import '../../widgets/surface_card.dart';

class DetailScreen extends ConsumerWidget {
  const DetailScreen({super.key, required this.subscriptionId});

  final String subscriptionId;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Subscription item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Hapus langganan?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        content: Text(
          '“${item.name}” akan dihapus permanen dari perangkat ini. '
          'Tindakan ini tidak bisa dibatalkan.',
          style: const TextStyle(
            fontSize: 13,
            height: 1.5,
            color: AppColors.ink2,
          ),
        ),
        actions: [
          TextButton(
            key: const Key('cancel-delete'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('confirm-delete'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              minimumSize: const Size(88, 44),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(subscriptionsProvider.notifier).remove(item.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${item.name} dihapus')));
        context.go('/');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(subscriptionsProvider);
    Subscription? item;
    for (final candidate in items) {
      if (candidate.id == subscriptionId) {
        item = candidate;
        break;
      }
    }
    final today = ref.watch(todayProvider);

    if (item == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.search_off_rounded,
                  size: 44,
                  color: AppColors.muted,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Langganan tidak ditemukan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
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

    final subscription = item;
    final days = subscription.daysUntilBilling(today);
    final due = subscription.isReminderDue(today);
    final nextDate = subscription.nextBillingDate(today);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Header(
              item: subscription,
              days: days,
              due: due,
              onBack: () => _back(context),
              onDelete: () => _confirmDelete(context, ref, subscription),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Biaya per bulan',
                          value: formatRupiah(subscription.monthlyCost),
                          caption: subscription.cycle == BillingCycle.yearly
                              ? 'tahunan, setara bulanan'
                              : 'siklus bulanan',
                          highlight: false,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: _StatCard(
                          label: 'Patungan per orang',
                          value: formatRupiah(subscription.perPersonCost),
                          caption:
                              '${subscription.people} orang · per ${subscription.cycle == BillingCycle.monthly ? 'bulan' : 'tahun'}',
                          highlight: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SurfaceCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 50,
                              height: 54,
                              decoration: BoxDecoration(
                                color: AppColors.navy,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    formatTanggalPendek(nextDate)
                                        .split(' ')[1]
                                        .toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1,
                                      color: Color(0xFF6EE7B7),
                                    ),
                                  ),
                                  Text(
                                    '${nextDate.day}',
                                    style: const TextStyle(
                                      fontSize: 19,
                                      height: 1.1,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'TAGIHAN BERIKUTNYA',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    formatTanggalPanjang(nextDate),
                                    key: const Key('detail-next-date'),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Diperpanjang otomatis',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(
                              label: formatHariLagi(days),
                              background: due
                                  ? AppColors.amberSoft
                                  : AppColors.surfaceSoft,
                              foreground: due
                                  ? AppColors.amberDark
                                  : AppColors.muted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 11),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: due
                                ? const Color(0xFFFFFBEB)
                                : AppColors.surfaceSoft,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.notifications_none_rounded,
                                size: 15,
                                color: due
                                    ? AppColors.amberDark
                                    : AppColors.muted,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  due
                                      ? 'Pengingat aktif 3 hari sebelum tagihan'
                                      : 'Pengingat muncul 3 hari sebelum tagihan',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: due
                                        ? const Color(0xFF92400E)
                                        : AppColors.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Kelola langganan',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 9),
                  SurfaceCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _ManageRow(
                          key: const Key('detail-edit'),
                          icon: Icons.edit_outlined,
                          iconColor: AppColors.indigo,
                          iconBg: const Color(0xFFEEF2FF),
                          title: 'Ubah langganan',
                          subtitle: 'Nama, biaya, siklus, tanggal',
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: Color(0xFF94A3B8),
                          ),
                          onTap: () => context.push('/edit/${subscription.id}'),
                        ),
                        const Divider(height: 1, color: AppColors.line),
                        _ManageRow(
                          key: const Key('detail-toggle'),
                          icon: Icons.power_settings_new_rounded,
                          iconColor: AppColors.mintDark,
                          iconBg: AppColors.mintSoft,
                          title: 'Langganan aktif',
                          subtitle: subscription.isActive
                              ? 'Dihitung ke total bulanan'
                              : 'Tidak dihitung ke total bulanan',
                          trailing: Switch.adaptive(
                            value: subscription.isActive,
                            onChanged: (value) => ref
                                .read(subscriptionsProvider.notifier)
                                .toggleActive(subscription.id, isActive: value),
                          ),
                          onTap: () => ref
                              .read(subscriptionsProvider.notifier)
                              .toggleActive(subscription.id),
                        ),
                        const Divider(height: 1, color: AppColors.line),
                        _ManageRow(
                          key: const Key('detail-delete'),
                          icon: Icons.delete_outline_rounded,
                          iconColor: AppColors.red,
                          iconBg: AppColors.redSoft,
                          title: 'Hapus langganan',
                          titleColor: AppColors.red,
                          subtitle: 'Tindakan ini tidak bisa dibatalkan',
                          onTap: () =>
                              _confirmDelete(context, ref, subscription),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Center(
                    child: Text(
                      'Data tersimpan otomatis di perangkat ini.',
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.item,
    required this.days,
    required this.due,
    required this.onBack,
    required this.onDelete,
  });

  final Subscription item;
  final int days;
  final bool due;
  final VoidCallback onBack;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F172A), Color(0xFF172554), Color(0xFF064E3B)],
          stops: [0, 0.55, 1],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Color(0x3D0F172A),
            blurRadius: 36,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -80,
            top: -40,
            child: Container(
              width: 190,
              height: 190,
              decoration: const BoxDecoration(
                color: Color(0x2110B981),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 6,
            top: 36,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x2E6EE7B7)),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 34),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _GlassButton(
                        key: const Key('detail-back'),
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: onBack,
                      ),
                      const Expanded(
                        child: Text(
                          'Detail langganan',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xCCFFFFFF),
                          ),
                        ),
                      ),
                      _GlassButton(
                        icon: Icons.delete_outline_rounded,
                        iconColor: const Color(0xFFFDA4AF),
                        onTap: onDelete,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      BrandIcon(subscription: item, size: 56),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              key: const Key('detail-name'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: item.isActive
                                        ? const Color(0x2E10B981)
                                        : const Color(0x24FFFFFF),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    item.isActive ? '• Aktif' : 'Nonaktif',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: item.isActive
                                          ? const Color(0xFF6EE7B7)
                                          : const Color(0xFFCBD5E1),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0x1AFFFFFF),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    item.category.label,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFCBD5E1),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  formatRupiah(item.cost),
                                  style: const TextStyle(
                                    fontSize: 31,
                                    height: 1,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1.2,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Text(
                                    '/ ${item.cycle.label.toLowerCase()}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0x8CFFFFFF),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Mulai ${formatTanggalPendek(item.startDate)} · '
                              '${item.people} orang patungan',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0x80FFFFFF),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (due)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x29F59E0B),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            formatHariLagi(days),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFFCD34D),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.iconColor = Colors.white,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x1FFFFFFF),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 15, color: iconColor),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.caption,
    required this.highlight,
  });

  final String label;
  final String value;
  final String caption;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              key: Key('stat-$label'),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: highlight ? AppColors.mintDark : AppColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _ManageRow extends StatelessWidget {
  const _ManageRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    this.titleColor,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final Color? titleColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
