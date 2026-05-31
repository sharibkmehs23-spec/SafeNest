import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class PremiumScaffold extends StatelessWidget {
  const PremiumScaffold({
    super.key,
    required this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
  });

  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = isDark
        ? const [Color(0xFF07110D), Color(0xFF0F241B), Color(0xFF111827)]
        : const [Color(0xFFF6F0E7), Color(0xFFEAF6EF), Color(0xFFFFFBF5)];

    return Scaffold(
      extendBody: true,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            const _LuxuryBlurCircle(
              top: -70,
              left: -70,
              size: 220,
              color: AppColors.primaryLight,
            ),
            const _LuxuryBlurCircle(
              top: 130,
              right: -110,
              size: 260,
              color: AppColors.gold,
            ),
            const _LuxuryBlurCircle(
              bottom: -120,
              left: -90,
              size: 260,
              color: AppColors.blush,
            ),
            body,
          ],
        ),
      ),
    );
  }
}

class _LuxuryBlurCircle extends StatelessWidget {
  const _LuxuryBlurCircle({
    this.top,
    this.right,
    this.bottom,
    this.left,
    required this.size,
    required this.color,
  });

  final double? top;
  final double? right;
  final double? bottom;
  final double? left;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      right: right,
      bottom: bottom,
      left: left,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(
              Theme.of(context).brightness == Brightness.dark ? 0.08 : 0.14,
            ),
          ),
        ),
      ),
    );
  }
}
