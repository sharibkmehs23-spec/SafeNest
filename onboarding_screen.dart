import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/premium_scaffold.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    return PremiumScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(Icons.savings_outlined, color: AppColors.primary, size: 40),
              ),
              const SizedBox(height: 22),
              Text(
                AppConstants.appName,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                AppConstants.appTagline,
                style: TextStyle(color: AppColors.primary, fontSize: 17, height: 1.35, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              const Text(
                'Create goals, record savings and withdrawals, set smart reminders, track streaks, and keep your money plan private.',
                style: TextStyle(color: AppColors.muted, fontSize: 16, height: 1.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 26),
              const GlassCard(
                child: Column(
                  children: [
                    _OnboardingFeature(icon: Icons.flag_outlined, label: 'Purpose-wise goals with deadlines'),
                    SizedBox(height: 14),
                    _OnboardingFeature(icon: Icons.notifications_active_outlined, label: 'Daily, weekly and monthly reminders'),
                    SizedBox(height: 14),
                    _OnboardingFeature(icon: Icons.lock_outline, label: 'Hide balances and backup safely'),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              FilledButton.icon(
                onPressed: onGetStarted,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Get Started'),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingFeature extends StatelessWidget {
  const _OnboardingFeature({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}
