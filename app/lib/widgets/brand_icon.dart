import 'package:flutter/material.dart';

import '../domain/subscription.dart';

class BrandIcon extends StatelessWidget {
  const BrandIcon({super.key, required this.subscription, this.size = 42});

  final Subscription subscription;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brand = BrandStyle.of(subscription);
    final isWide = brand.label.length > 1;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: brand.color,
        borderRadius: BorderRadius.circular(size * 0.30),
        boxShadow: [
          BoxShadow(
            color: brand.color.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        brand.label,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: size * (isWide ? 0.30 : 0.40),
          height: 1,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}
