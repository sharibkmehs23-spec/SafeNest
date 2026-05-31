import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/savings_stats.dart';
import '../models/savings_callbacks.dart';
import '../models/savings_purpose.dart';
import '../widgets/add_entry_sheet.dart';
import '../widgets/add_purpose_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/purpose_card.dart';
import '../widgets/section_header.dart';
import '../widgets/summary_card.dart';
import 'purpose_details_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.purposes,
    required this.hideBalances,
    required this.onAddPurpose,
    required this.onAddEntry,
    required this.onUpdateEntry,
    required this.onDeleteEntry,
    required this.onDeletePurpose,
    required this.onUpdatePurpose,
    required this.onArchivePurpose,
    required this.onUpdatePurposeReminder,
  });

  final List<SavingsPurpose> purposes;
  final bool hideBalances;
  final AddPurposeCallback onAddPurpose;
  final AddEntryCallback onAddEntry;
  final UpdateEntryCallback onUpdateEntry;
  final DeleteEntryCallback onDeleteEntry;
  final DeletePurposeCallback onDeletePurpose;
  final UpdatePurposeCallback onUpdatePurpose;
  final ArchivePurposeCallback onArchivePurpose;
  final UpdateReminderCallback onUpdatePurposeReminder;

  @override
  Widget build(BuildContext context) {
    final visiblePurposes = purposes.where((purpose) => !purpose.isArchived).toList();
    final focusPurpose = _todayFocusGoal(visiblePurposes);
    final priorityGoals = _priorityPurposes(visiblePurposes).take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        _DashboardHeader(onAddPurpose: onAddPurpose),
        const SizedBox(height: 18),
        SummaryCard(
          totalSaved: SavingsStats.totalSaved(visiblePurposes),
          todaySaved: SavingsStats.todaySaved(visiblePurposes),
          purposeCount: visiblePurposes.length,
          entryCount: SavingsStats.totalEntries(visiblePurposes),
          hideBalances: hideBalances,
        ),
        if (focusPurpose != null) ...[
          const SizedBox(height: 16),
          _TodayFocusCard(
            purpose: focusPurpose,
            hideBalances: hideBalances,
            onOpen: () => _openDetails(context, focusPurpose),
            onAddSaving: () => showAddEntrySheet(
              context: context,
              purpose: focusPurpose,
              onAddEntry: onAddEntry,
            ),
          ),
        ],
        const SizedBox(height: 16),
        _QuickActions(
          hasGoals: visiblePurposes.isNotEmpty,
          onNewGoal: () => showAddPurposeSheet(context, onAddPurpose),
          onAddSaving: visiblePurposes.isEmpty
              ? null
              : () => showAddEntrySheet(
                    context: context,
                    purpose: visiblePurposes.first,
                    onAddEntry: onAddEntry,
                  ),
          onReportsHint: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Open the Reports tab for detailed insights.')),
          ),
          onBackupHint: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Open Menu to export backup or CSV report.')),
          ),
        ),
        const SizedBox(height: 22),
        SectionHeader(
          title: 'Priority goals',
          action: TextButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Open the Goals tab to see all filters.')),
            ),
            child: const Text('View all'),
          ),
        ),
        const SizedBox(height: 12),
        if (visiblePurposes.isEmpty)
          EmptyState(onCreate: () => showAddPurposeSheet(context, onAddPurpose))
        else
          ...priorityGoals.map(
            (purpose) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: PurposeCard(
                purpose: purpose,
                hideBalances: hideBalances,
                onTap: () => _openDetails(context, purpose),
                onQuickAdd: () => showAddEntrySheet(
                  context: context,
                  purpose: purpose,
                  onAddEntry: onAddEntry,
                ),
              ),
            ),
          ),
      ],
    );
  }

  SavingsPurpose? _todayFocusGoal(List<SavingsPurpose> source) {
    if (source.isEmpty) return null;

    final attention = source.where(
      (purpose) =>
          purpose.healthLabel == 'Behind plan' ||
          purpose.healthLabel == 'Needs attention' ||
          purpose.healthLabel == 'Need saving plan' ||
          purpose.healthLabel == 'Needs refill',
    );
    if (attention.isNotEmpty) return attention.first;

    final dueSoon = source.where(
      (purpose) => (purpose.remainingDays ?? 9999) <= purpose.priority.dueSoonDays && !purpose.isCompleted,
    );
    if (dueSoon.isNotEmpty) return dueSoon.first;

    final almostComplete = source.where(
      (purpose) => purpose.progress >= 0.75 && purpose.progress < 1,
    );
    if (almostComplete.isNotEmpty) return almostComplete.first;

    final recurring = source.where((purpose) => purpose.isRecurring || purpose.isHabit || purpose.isFund);
    if (recurring.isNotEmpty) return recurring.first;

    return _priorityPurposes(source).first;
  }

  List<SavingsPurpose> _priorityPurposes(List<SavingsPurpose> source) {
    final sorted = [...source]
      ..sort((a, b) {
        final priorityCompare = b.priority.index.compareTo(a.priority.index);
        if (priorityCompare != 0) return priorityCompare;
        return b.progress.compareTo(a.progress);
      });
    return sorted;
  }

  void _openDetails(BuildContext context, SavingsPurpose purpose) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PurposeDetailsScreen(
          purpose: purpose,
          hideBalances: hideBalances,
          onAddEntry: onAddEntry,
          onUpdateEntry: onUpdateEntry,
          onDeleteEntry: onDeleteEntry,
          onDeletePurpose: onDeletePurpose,
          onUpdatePurpose: onUpdatePurpose,
          onArchivePurpose: onArchivePurpose,
          onUpdatePurposeReminder: onUpdatePurposeReminder,
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.onAddPurpose});

  final AddPurposeCallback onAddPurpose;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.78),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  'Your safe place for every saving goal',
                  style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: 14),
              Text('SaveNest', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              const Text(
                'Today’s overview, focus and quick actions.',
                style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withOpacity(0.86),
            foregroundColor: AppColors.ink,
          ),
          onPressed: () => showAddPurposeSheet(context, onAddPurpose),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.hasGoals,
    required this.onNewGoal,
    required this.onReportsHint,
    required this.onBackupHint,
    this.onAddSaving,
  });

  final bool hasGoals;
  final VoidCallback onNewGoal;
  final VoidCallback? onAddSaving;
  final VoidCallback onReportsHint;
  final VoidCallback onBackupHint;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _QuickActionCard(icon: Icons.add_circle_outline, label: 'New goal', color: AppColors.primary, onTap: onNewGoal),
          _QuickActionCard(icon: Icons.savings_outlined, label: 'Add saving', color: AppColors.gold, onTap: onAddSaving, disabled: !hasGoals),
          _QuickActionCard(icon: Icons.insights_outlined, label: 'Reports', color: const Color(0xFF2563EB), onTap: onReportsHint),
          _QuickActionCard(icon: Icons.backup_outlined, label: 'Backup', color: const Color(0xFF7C3AED), onTap: onBackupHint),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.icon, required this.label, required this.color, required this.onTap, this.disabled = false});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = disabled ? AppColors.muted : color;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: SizedBox(
        width: 112,
        child: GlassCard(
          padding: const EdgeInsets.all(14),
          borderRadius: 22,
          onTap: disabled ? null : onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: effectiveColor),
              const SizedBox(height: 10),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w900, color: disabled ? AppColors.muted : null)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayFocusCard extends StatelessWidget {
  const _TodayFocusCard({required this.purpose, required this.hideBalances, required this.onOpen, required this.onAddSaving});

  final SavingsPurpose purpose;
  final bool hideBalances;
  final VoidCallback onOpen;
  final VoidCallback onAddSaving;

  @override
  Widget build(BuildContext context) {
    final color = Color(purpose.colorValue);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(colors: [color.withOpacity(0.92), AppColors.ink], begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: [BoxShadow(color: color.withOpacity(0.18), blurRadius: 26, offset: const Offset(0, 14))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.16), borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.lightbulb_outline, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text('Today’s focus', style: TextStyle(color: Colors.white.withOpacity(0.82), fontWeight: FontWeight.w900))),
              Text(purpose.healthLabel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 18),
          Text(purpose.name, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(_focusMessage(), style: TextStyle(color: Colors.white.withOpacity(0.82), height: 1.35, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: BorderSide(color: Colors.white.withOpacity(0.45))),
                  onPressed: onOpen,
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('Open'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: color),
                  onPressed: onAddSaving,
                  icon: const Icon(Icons.add),
                  label: const Text('Save'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _focusMessage() {
    if (purpose.isLimitedCycle) {
      return 'Payment ${purpose.currentCycleNumber} of ${purpose.totalCycles <= 0 ? '?' : purpose.totalCycles} is due in ${purpose.currentCycleDaysLeft} days. Save ${formatPrivateMoney(purpose.requiredDailySaving, hideBalances)}/day to stay ready.';
    }
    if (purpose.isCyclic) {
      return 'Cycle ${purpose.currentCycleNumber} has ${purpose.currentCycleDaysLeft} days left. Current progress is ${formatPrivateMoney(purpose.activeSaved, hideBalances)} of ${formatPrivateMoney(purpose.targetAmount, hideBalances)}.';
    }
    if (purpose.isFund) {
      return purpose.healthLabel == 'Needs refill'
          ? 'Refill this fund by ${formatPrivateMoney(purpose.remainingAmount, hideBalances)} to reach its safe level.'
          : 'This fund is healthy. Keep it protected.';
    }
    if (purpose.isHabit) {
      return purpose.healthLabel == 'Habit done today'
          ? 'Great job. Your saving habit is done for today.'
          : 'Add today’s planned saving to keep the streak alive.';
    }
    if (purpose.requiredDailySaving > 0) return 'Save around ${formatPrivateMoney(purpose.requiredDailySaving, hideBalances)} per day to stay on track.';
    if (purpose.progress >= 0.75 && purpose.progress < 1) return 'You are almost there — only ${formatPrivateMoney(purpose.remainingAmount, hideBalances)} left.';
    if (purpose.healthLabel == 'Need saving plan') return 'Add a planned saving amount to make this goal easier to follow.';
    return 'Add a small saving today to keep your progress moving.';
  }
}
