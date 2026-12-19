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

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final subscriptions = ref.watch(subscriptionsProvider);
    final total = ref.watch(monthlyTotalProvider);
    final categoryTotals = ref.watch(categoryTotalsProvider);
    final today = ref.watch(todayProvider);

    if (subscriptions.isEmpty) {
      return _EmptyHome(onAdd: () => context.push('/add'));
    }

    final active = subscriptions.where((item) => item.isActive).toList();
    final next = _nextSubscription(active, today);
    final visible = _showAll ? subscriptions : subscriptions.take(3).toList();
    final maxCategory = categoryTotals.values.isEmpty
        ? 1
        : categoryTotals.values.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        key: const Key('fab-add'),
        onPressed: () => context.push('/add'),
        backgroundColor: AppColors.mint,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            const _HomeHeader(),
            const SizedBox(height: 18),
            const Text(
              'Halo',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 2),
            const Text(
              'Kelola langgananmu',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 216,
              child: Stack(
                children: [
                  _HeroCard(
                    total: total,
                    activeCount: active.length,
                    today: today,
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _NextBillCard(
                      subscription: next,
                      today: today,
                      onTap: next == null
                          ? null
                          : () => context.push('/detail/${next.id}'),
                    ),
                  ),
                ],
              ),
            ),
            if (categoryTotals.isNotEmpty) ...[
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Pengeluaran per kategori',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        Text(
                          formatBulanTahun(today),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final category in SubscriptionCategory.values)
                      if ((categoryTotals[category] ?? 0) > 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: _CategoryBar(
                            category: category,
                            amount: categoryTotals[category]!,
                            ratio: categoryTotals[category]! / maxCategory,
                          ),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Langgananmu',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                if (subscriptions.length > 3)
                  GestureDetector(
                    key: const Key('toggle-show-all'),
                    onTap: () => setState(() => _showAll = !_showAll),
                    child: Text(
                      _showAll ? 'Ringkas' : 'Lihat semua',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.mintDark,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            for (final item in visible) ...[
              _SubscriptionTile(
                item: item,
                today: today,
                onTap: () => context.push('/detail/${item.id}'),
              ),
              const SizedBox(height: 9),
            ],
          ],
        ),
      ),
    );
  }

  static Subscription? _nextSubscription(
    List<Subscription> active,
    DateTime today,
  ) {
    if (active.isEmpty) return null;
    final sorted = [...active]
      ..sort(
        (a, b) =>
            a.daysUntilBilling(today).compareTo(b.daysUntilBilling(today)),
      );
    return sorted.first;
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.mint, Color(0xFF059669)],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x4710B981),
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const Text(
            'L',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Langgananku',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              SizedBox(height: 1),
              Text(
                'Semua langganan, satu tempat',
                style: TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        ),
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: Color(0xFFE8EDF6),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.person_outline_rounded,
            size: 20,
            color: Color(0xFF475569),
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.total,
    required this.activeCount,
    required this.today,
  });

  final int total;
  final int activeCount;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final perDay = (total / 30).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        height: 152,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF134E4A)],
            stops: [0, 0.62, 1],
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x380F172A),
              blurRadius: 34,
              offset: Offset(0, 16),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -46,
              top: -64,
              child: Container(
                width: 150,
                height: 150,
                decoration: const BoxDecoration(
                  color: Color(0x2910B981),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: 12,
              top: -18,
              child: Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0x4010B981)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 17, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'TOTAL PENGELUARAN BULANAN',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.05,
                            color: Color(0x9EFFFFFF),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x24FFFFFF),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          formatBulanTahun(today),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFD1FAE5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(bottom: 5),
                        child: Text(
                          'Rp',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFA7F3D0),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          formatRupiah(total).replaceFirst('Rp', ''),
                          key: const Key('home-total'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.4,
                            height: 1,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x2E10B981),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          '• $activeCount aktif',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF6EE7B7),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '≈ ${formatRupiah(perDay)} / hari',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0x8CFFFFFF),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextBillCard extends StatelessWidget {
  const _NextBillCard({
    required this.subscription,
    required this.today,
    required this.onTap,
  });

  final Subscription? subscription;
  final DateTime today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final item = subscription;
    final days = item?.daysUntilBilling(today) ?? 0;
    final due = item != null && item.isReminderDue(today);

    return SurfaceCard(
      padding: EdgeInsets.zero,
      radius: AppRadius.lg,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TAGIHAN TERDEKAT',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                    if (item != null)
                      StatusPill(
                        label: days <= 0 ? 'Hari ini' : formatHariLagi(days),
                        background: due
                            ? AppColors.amberSoft
                            : AppColors.surfaceSoft,
                        foreground: due ? AppColors.amberDark : AppColors.muted,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (item == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          color: AppColors.muted,
                          size: 28,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Belum ada tagihan aktif. Aktifkan langganan untuk melihat jadwal.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    children: [
                      BrandIcon(subscription: item, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${formatTanggalPendek(item.nextBillingDate(today))} · '
                              'patungan ${item.people} orang',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatRupiah(item.cost),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '/ ${item.cycle.label.toLowerCase()}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.category,
    required this.amount,
    required this.ratio,
  });

  final SubscriptionCategory category;
  final int amount;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 84,
          child: Text(
            category.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.ink2,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: Container(
              height: 7,
              color: const Color(0xFFF1F5F9),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: ratio.clamp(0.03, 1.0),
                  child: Container(color: category.color),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 68,
          child: Text(
            formatRupiah(amount),
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _SubscriptionTile extends StatelessWidget {
  const _SubscriptionTile({
    required this.item,
    required this.today,
    required this.onTap,
  });

  final Subscription item;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: item.isActive ? 1 : 0.66,
      child: SurfaceCard(
        padding: EdgeInsets.zero,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: Key('subscription-card-${item.id}'),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(
                children: [
                  BrandIcon(subscription: item, size: 38),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 7),
                            item.isActive
                                ? StatusPill.active(fontSize: 9)
                                : StatusPill.inactive(fontSize: 9),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.cycle.label} · ${item.people} orang · '
                          '${formatTanggalPendek(item.nextBillingDate(today))}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatRupiah(item.monthlyCost),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: item.isActive
                          ? AppColors.ink
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyHome extends StatelessWidget {
  const _EmptyHome({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.mint, Color(0xFF059669)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'L',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Langgananku',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    Text(
                      'Semua langganan, satu tempat',
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Transform.rotate(
                    angle: -0.10,
                    child: Container(
                      width: 220,
                      height: 132,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                  ),
                  Transform.rotate(
                    angle: 0.03,
                    child: Container(
                      width: 230,
                      height: 140,
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF0F172A), Color(0xFF134E4A)],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x3D0F172A),
                            blurRadius: 30,
                            offset: Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TOTAL BULANAN',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.9,
                              color: Color(0x8CFFFFFF),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Rp0',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Container(
                                width: 62,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: const Color(0x24FFFFFF),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 34,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: const Color(0x6610B981),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    top: 22,
                    child: _FloatingBrand(
                      letter: 'S',
                      color: const Color(0xFF1DB954),
                      angle: -0.18,
                    ),
                  ),
                  Positioned(
                    right: 4,
                    top: 74,
                    child: _FloatingBrand(
                      letter: 'N',
                      color: const Color(0xFFE50914),
                      angle: 0.16,
                    ),
                  ),
                  Positioned(
                    right: 34,
                    bottom: 4,
                    child: _FloatingBrand(
                      letter: 'C',
                      color: const Color(0xFF0EA5E9),
                      angle: -0.1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Mulai rapikan\nlangganan digitalmu.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                height: 1.18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Catat langganan, lihat total bulanan, dan tahu kapan tagihan berikutnya datang.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.55,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key('empty-add'),
              onPressed: onAdd,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.mint,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Tambah langganan pertama'),
            ),
            const SizedBox(height: 18),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: const [
                  _BenefitRow(
                    icon: Icons.lock_outline_rounded,
                    iconColor: AppColors.indigo,
                    iconBg: Color(0xFFEEF2FF),
                    title: 'Data tersimpan di HP kamu',
                    trailing: 'tanpa akun',
                  ),
                  _Divider(),
                  _BenefitRow(
                    icon: Icons.notifications_none_rounded,
                    iconColor: AppColors.amberDark,
                    iconBg: AppColors.amberSoft,
                    title: 'Pengingat 3 hari sebelum tagihan',
                    trailing: 'otomatis',
                  ),
                  _Divider(),
                  _BenefitRow(
                    icon: Icons.calculate_outlined,
                    iconColor: AppColors.mintDark,
                    iconBg: AppColors.mintSoft,
                    title: 'Hitung patungan per orang',
                    trailing: 'adil',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingBrand extends StatelessWidget {
  const _FloatingBrand({
    required this.letter,
    required this.color,
    required this.angle,
  });

  final String letter;
  final Color color;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F0F172A),
              blurRadius: 22,
              offset: Offset(0, 10),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            letter,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            trailing,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: AppColors.line);
  }
}
