import 'package:flutter/material.dart';

import '../core/theme.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.background = AppColors.mintSoft,
    this.foreground = AppColors.mintDark,
    this.fontSize = 10,
  });

  final String label;
  final Color background;
  final Color foreground;
  final double fontSize;

  factory StatusPill.active({Key? key, double fontSize = 10}) =>
      StatusPill(key: key, label: 'Aktif', fontSize: fontSize);

  factory StatusPill.inactive({Key? key, double fontSize = 10}) => StatusPill(
    key: key,
    label: 'Nonaktif',
    background: AppColors.surfaceSoft,
    foreground: AppColors.muted,
    fontSize: fontSize,
  );

  factory StatusPill.reminder(String label, {Key? key, double fontSize = 10}) =>
      StatusPill(
        key: key,
        label: label,
        background: AppColors.amberSoft,
        foreground: AppColors.amberDark,
        fontSize: fontSize,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: fontSize * 0.8,
        vertical: fontSize * 0.35,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
      ),
    );
  }
}
