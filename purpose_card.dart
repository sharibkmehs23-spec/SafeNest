import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/goal_icon_utils.dart';
import '../models/savings_purpose.dart';
import 'glass_card.dart';

class PurposeCard extends StatelessWidget {
  const PurposeCard({
    super.key,
    required this.purpose,
    required this.onTap,
    required this.onQuickAdd,
    this.hideBalances = false,
  });

  final SavingsPurpose purpose;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;
  final bool hideBalances;

  @override
  Widget build(BuildContext context) {
    final color = Color(purpose.colorValue);
    final progress = purpose.progress;

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                    child: Icon(iconForGoal(purpose.goalIcon), color: color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      purpose.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${purpose.goalType.label} • ${purpose.category.label} • ${purpose.priority.label}',
                      style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  foregroundColor: Colors.white,
                ),
                onPressed: onQuickAdd,
                icon: const Icon(Icons.add),
                tooltip: 'Add saving',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  purpose.targetAmount > 0
                      ? '${formatPrivateMoney(purpose.activeSaved, hideBalances)} of ${formatPrivateMoney(purpose.targetAmount, hideBalances)}'
                      : '${formatPrivateMoney(purpose.activeSaved, hideBalances)} saved',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                purpose.statusLabel,
                style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              minHeight: 10,
              value: purpose.targetAmount > 0
                  ? progress.clamp(0.0, 1.0).toDouble()
                  : null,
              backgroundColor: color.withOpacity(0.10),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Text(
                purpose.targetAmount > 0
                    ? '${(progress * 100).clamp(0, 999).toStringAsFixed(0)}% complete'
                    : 'Open target',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              if (purpose.isRecurring) ...[
                Text(
                  purpose.isLimitedCycle ? 'Pay ${purpose.currentCycleNumber}/${purpose.totalCycles <= 0 ? '?' : purpose.totalCycles}' : 'Cycle ${purpose.currentCycleNumber}',
                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w900),
                ),
                const SizedBox(width: 10),
              ],
              if (purpose.requiredDailySaving > 0) ...[
                Text(
                  '${formatPrivateMoney(purpose.requiredDailySaving, hideBalances)}/day',
                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w900),
                ),
                const SizedBox(width: 10),
              ],
              if (purpose.reminderEnabled) ...[
                Icon(Icons.notifications_active_outlined, size: 16, color: color),
                const SizedBox(width: 4),
                Text(
                  purpose.reminderFrequency.label,
                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w900),
                ),
                const SizedBox(width: 10),
              ],
              Text(
                '${purpose.entries.length} ${purpose.entries.length == 1 ? 'entry' : 'entries'}',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
