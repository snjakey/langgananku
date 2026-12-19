import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/subscriptions_provider.dart';
import '../../domain/billing.dart' as billing;
import '../../domain/subscription.dart';

class SubscriptionFormScreen extends ConsumerStatefulWidget {
  const SubscriptionFormScreen({super.key, this.subscriptionId});

  final String? subscriptionId;

  @override
  ConsumerState<SubscriptionFormScreen> createState() =>
      _SubscriptionFormScreenState();
}

class _SubscriptionFormScreenState
    extends ConsumerState<SubscriptionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _costController;

  Subscription? _existing;
  late BillingCycle _cycle;
  late SubscriptionCategory _category;
  late DateTime _startDate;
  late int _people;
  late bool _isActive;

  bool get _isEditing => widget.subscriptionId != null;

  @override
  void initState() {
    super.initState();
    _existing = widget.subscriptionId == null
        ? null
        : ref
              .read(subscriptionsProvider.notifier)
              .findById(widget.subscriptionId!);
    final item = _existing;
    _nameController = TextEditingController(text: item?.name ?? '');
    _costController = TextEditingController(
      text: item == null ? '' : formatRibuan(item.cost.toString()),
    );
    _cycle = item?.cycle ?? BillingCycle.monthly;
    _category = item?.category ?? SubscriptionCategory.hiburan;
    _startDate = item?.startDate ?? DateTime.now();
    _people = item?.people ?? 1;
    _isActive = item?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _costController.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('id'),
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 10, 12, 31),
      helpText: 'Pilih tanggal mulai',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked != null && mounted) {
      setState(() => _startDate = picked);
    }
  }

  int? _parseCost() =>
      int.tryParse(_costController.text.replaceAll('.', '').trim());

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final cost = _parseCost()!;
    final notifier = ref.read(subscriptionsProvider.notifier);
    if (_existing == null) {
      notifier.add(
        name: _nameController.text,
        cost: cost,
        cycle: _cycle,
        startDate: _startDate,
        people: _people,
        category: _category,
        isActive: _isActive,
      );
    } else {
      notifier.update(
        _existing!.copyWith(
          name: _nameController.text.trim(),
          cost: cost,
          cycle: _cycle,
          startDate: _startDate,
          people: _people,
          category: _category,
          isActive: _isActive,
        ),
      );
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cost = _parseCost() ?? 0;
    final perPerson = cost > 0 ? billing.perPersonCost(cost, _people) : 0;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
              child: Row(
                children: [
                  _RoundIconButton(
                    key: const Key('form-back'),
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: _back,
                  ),
                  Expanded(
                    child: Text(
                      _isEditing ? 'Ubah langganan' : 'Tambah langganan',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 36, height: 36),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  children: [
                    Text(
                      _isEditing ? 'Perbarui detail' : 'Langganan baru,',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        height: 1.2,
                      ),
                    ),
                    const Text(
                      'catat sekarang.',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                        height: 1.2,
                        color: AppColors.mint,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Isi detailnya supaya total dan pengingat otomatis akurat.',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('name-field'),
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 60,
                      decoration: const InputDecoration(
                        labelText: 'Nama langganan',
                        hintText: 'Contoh: Spotify Premium',
                        counterText: '',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama langganan wajib diisi';
                        }
                        if (value.trim().length < 2) {
                          return 'Nama minimal 2 karakter';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const Key('cost-field'),
                      controller: _costController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [_ThousandsFormatter()],
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Biaya tagihan',
                        hintText: '0',
                        prefixText: 'Rp ',
                        prefixStyle: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                        suffixText: '/ siklus',
                      ),
                      validator: (value) {
                        final parsed = int.tryParse(
                          (value ?? '').replaceAll('.', '').trim(),
                        );
                        if (parsed == null || parsed <= 0) {
                          return 'Masukkan biaya lebih dari Rp0';
                        }
                        if (parsed > 2000000000) {
                          return 'Biaya terlalu besar';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('KATEGORI'),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        for (final category in SubscriptionCategory.values)
                          _CategoryChip(
                            category: category,
                            selected: _category == category,
                            onTap: () => setState(() => _category = category),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('SIKLUS TAGIHAN'),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        children: [
                          for (final cycle in BillingCycle.values)
                            Expanded(
                              child: _Segment(
                                key: Key('cycle-${cycle.name}'),
                                label: cycle.label,
                                selected: _cycle == cycle,
                                onTap: () => setState(() => _cycle = cycle),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _CompactField(
                            key: const Key('start-date-field'),
                            label: 'TANGGAL MULAI',
                            value: formatTanggalPendek(_startDate),
                            trailing: const Icon(
                              Icons.calendar_month_outlined,
                              size: 17,
                              color: AppColors.mint,
                            ),
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: 9),
                        SizedBox(
                          width: 152,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(13, 10, 13, 11),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FieldLabel('PATUNGAN'),
                                const SizedBox(height: 3),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _StepperButton(
                                      key: const Key('people-minus'),
                                      icon: Icons.remove_rounded,
                                      onTap: _people > 1
                                          ? () => setState(() => _people--)
                                          : null,
                                    ),
                                    Text(
                                      '$_people org',
                                      key: const Key('people-value'),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    _StepperButton(
                                      key: const Key('people-plus'),
                                      icon: Icons.add_rounded,
                                      filled: true,
                                      onTap: _people < 20
                                          ? () => setState(() => _people++)
                                          : null,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (perPerson > 0) ...[
                      const SizedBox(height: 5),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text.rich(
                          TextSpan(
                            text: '≈ ',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.muted,
                            ),
                            children: [
                              TextSpan(
                                text: formatRupiah(perPerson),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink2,
                                ),
                              ),
                              const TextSpan(text: ' per orang'),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Langganan aktif',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Nonaktif tidak masuk total bulanan',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            key: const Key('form-active'),
                            value: _isActive,
                            onChanged: (value) =>
                                setState(() => _isActive = value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.amberSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 16,
                            color: AppColors.amberDark,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pengingat otomatis muncul 3 hari sebelum tanggal tagihan.',
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.35,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00F5F7FB), AppColors.bg],
                  stops: [0, 0.3],
                ),
              ),
              child: FilledButton(
                key: const Key('save-button'),
                onPressed: _save,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_isEditing ? 'Simpan perubahan' : 'Simpan langganan'),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 17,
                      color: Color(0xFF6EE7B7),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Memformat angka ribuan dengan titik, mis. 1299000 -> 1.299.000.
String formatRibuan(String digits) {
  final clean = digits.replaceAll(RegExp(r'[^0-9]'), '');
  if (clean.isEmpty) return '';
  final buffer = StringBuffer();
  for (var i = 0; i < clean.length; i++) {
    if (i > 0 && (clean.length - i) % 3 == 0) buffer.write('.');
    buffer.write(clean[i]);
  }
  return buffer.toString();
}

class _ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    while (digits.length > 1 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    final formatted = formatRibuan(digits);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({super.key, required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 15, color: AppColors.ink),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: Color(0xFF94A3B8),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final SubscriptionCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('category-${category.name}'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: selected ? AppColors.navy : AppColors.line),
        ),
        child: Text(
          category.label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x140F172A),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.ink : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}

class _CompactField extends StatelessWidget {
  const _CompactField({
    super.key,
    required this.label,
    required this.value,
    required this.trailing,
    required this.onTap,
  });

  final String label;
  final String value;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(13, 10, 13, 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FieldLabel(label),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  trailing,
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: filled
          ? (enabled ? AppColors.mintSoft : AppColors.surfaceSoft)
          : const Color(0xFFF1F5F9),
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        onTap: onTap,
        child: SizedBox(
          width: 23,
          height: 23,
          child: Icon(
            icon,
            size: 15,
            color: filled
                ? (enabled ? AppColors.mintDark : AppColors.muted)
                : (enabled ? const Color(0xFF64748B) : AppColors.muted),
          ),
        ),
      ),
    );
  }
}
