import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/goal_icon_utils.dart';
import '../models/savings_callbacks.dart';
import '../models/savings_purpose.dart';
import '../widgets/add_entry_sheet.dart';
import '../widgets/edit_entry_sheet.dart';
import '../widgets/edit_purpose_sheet.dart';
import '../widgets/edit_reminder_sheet.dart';
import '../widgets/glass_card.dart';
import '../widgets/premium_scaffold.dart';
import '../widgets/section_header.dart';

class PurposeDetailsScreen extends StatefulWidget {
  const PurposeDetailsScreen({
    super.key,
    required this.purpose,
    required this.hideBalances,
    required this.onAddEntry,
    required this.onUpdateEntry,
    required this.onDeleteEntry,
    required this.onDeletePurpose,
    required this.onUpdatePurpose,
    required this.onArchivePurpose,
    required this.onUpdatePurposeReminder,
  });

  final SavingsPurpose purpose;
  final bool hideBalances;
  final AddEntryCallback onAddEntry;
  final UpdateEntryCallback onUpdateEntry;
  final DeleteEntryCallback onDeleteEntry;
  final DeletePurposeCallback onDeletePurpose;
  final UpdatePurposeCallback onUpdatePurpose;
  final ArchivePurposeCallback onArchivePurpose;
  final UpdateReminderCallback onUpdatePurposeReminder;

  @override
  State<PurposeDetailsScreen> createState() => _PurposeDetailsScreenState();
}

class _PurposeDetailsScreenState extends State<PurposeDetailsScreen> {
  SavingsPurpose get purpose => widget.purpose;

  Future<void> _confirmDeletePurpose() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete purpose?'),
        content: Text('This will remove ${purpose.name} and all its saving entries.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && mounted) {
      widget.onDeletePurpose(purpose.id);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(purpose.colorValue);

    return PremiumScaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddEntrySheet(
          context: context,
          purpose: purpose,
          onAddEntry: (purposeId, entry) {
            widget.onAddEntry(purposeId, entry);
            setState(() {});
          },
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add Saving'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 110),
          children: [
            _DetailsHeader(
              purpose: purpose,
              color: color,
              onEdit: () => showEditPurposeSheet(
                context: context,
                purpose: purpose,
                onUpdatePurpose: ({
                  required String purposeId,
                  required String name,
                  required double targetAmount,
                  required int colorValue,
                  required SavingsCategory category,
                  required SavingsPriority priority,
                  required DateTime? deadline,
                  required GoalType goalType,
                  required GoalIcon goalIcon,
                  required double plannedAmount,
                  required PlannedFrequency plannedFrequency,
                  required int cycleLengthDays,
                  required int totalCycles,
                  required CycleResetMode cycleResetMode,
                  required CycleScheduleType scheduleType,
                  required DateTime scheduleStartDate,
                  required int dueDayOfMonth,
                }) {
                  widget.onUpdatePurpose(
                    purposeId: purposeId,
                    name: name,
                    targetAmount: targetAmount,
                    colorValue: colorValue,
                    category: category,
                    priority: priority,
                    deadline: deadline,
                    goalType: goalType,
                    goalIcon: goalIcon,
                    plannedAmount: plannedAmount,
                    plannedFrequency: plannedFrequency,
                    cycleLengthDays: cycleLengthDays,
                    totalCycles: totalCycles,
                    cycleResetMode: cycleResetMode,
                    scheduleType: scheduleType,
                    scheduleStartDate: scheduleStartDate,
                    dueDayOfMonth: dueDayOfMonth,
                  );
                  setState(() {});
                },
              ),
              onArchive: () {
                widget.onArchivePurpose(purpose.id, !purpose.isArchived);
                setState(() {});
              },
              onDelete: _confirmDeletePurpose,
            ),
            const SizedBox(height: 18),
            _GoalHeroCard(purpose: purpose, hideBalances: widget.hideBalances),
            const SizedBox(height: 14),
            _HealthCard(purpose: purpose, hideBalances: widget.hideBalances),
            const SizedBox(height: 14),
            _ReminderCard(
              purpose: purpose,
              onUpdatePurposeReminder: ({
                required String purposeId,
                required bool enabled,
                required int hour,
                required int minute,
                required ReminderFrequency frequency,
              }) {
                widget.onUpdatePurposeReminder(
                  purposeId: purposeId,
                  enabled: enabled,
                  hour: hour,
                  minute: minute,
                  frequency: frequency,
                );
                setState(() {});
              },
            ),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Saving history',
              action: Text(
                '${purpose.entries.length} total',
                style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 12),
            if (purpose.entries.isEmpty)
              const _NoEntriesCard()
            else
              ...purpose.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    borderRadius: 24,
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            entry.isSaving
                                ? Icons.payments_outlined
                                : Icons.remove_circle_outline,
                            color: entry.isSaving ? color : Colors.redAccent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${entry.isSaving ? '+' : '-'}${formatPrivateMoney(entry.amount, widget.hideBalances)}',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: entry.isSaving ? AppColors.ink : Colors.redAccent,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                entry.note.trim().isEmpty
                                    ? '${formatDate(entry.date)} • ${entry.source.label}'
                                    : '${formatDate(entry.date)} • ${entry.source.label} • ${entry.note}',
                                style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert_rounded),
                          onSelected: (value) async {
                            if (value == 'edit') {
                              showEditEntrySheet(
                                context: context,
                                purpose: purpose,
                                entry: entry,
                                onUpdateEntry: (purposeId, entryId, updated) {
                                  widget.onUpdateEntry(purposeId, entryId, updated);
                                  setState(() {});
                                },
                              );
                            }
                            if (value == 'delete') {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete transaction?'),
                                  content: const Text('This transaction will be removed.'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton.tonal(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                widget.onDeleteEntry(purpose.id, entry.id);
                                setState(() {});
                              }
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(value: 'delete', child: Text('Delete')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailsHeader extends StatelessWidget {
  const _DetailsHeader({
    required this.purpose,
    required this.color,
    required this.onEdit,
    required this.onArchive,
    required this.onDelete,
  });

  final SavingsPurpose purpose;
  final Color color;
  final VoidCallback onEdit;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withOpacity(0.86),
            foregroundColor: AppColors.ink,
          ),
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            purpose.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'archive') onArchive();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit purpose')),
            PopupMenuItem(
              value: 'archive',
              child: Text(purpose.isArchived ? 'Restore purpose' : 'Archive purpose'),
            ),
            const PopupMenuItem(value: 'delete', child: Text('Delete purpose')),
          ],
        ),
      ],
    );
  }
}

class _GoalHeroCard extends StatelessWidget {
  const _GoalHeroCard({required this.purpose, required this.hideBalances});

  final SavingsPurpose purpose;
  final bool hideBalances;

  @override
  Widget build(BuildContext context) {
    final color = Color(purpose.colorValue);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: LinearGradient(
          colors: [color.withOpacity(0.92), color.withOpacity(0.76), AppColors.ink],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.24),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(iconForGoal(purpose.goalIcon), color: Colors.white),
              ),
              const Spacer(),
              if (purpose.targetAmount > 0)
                Text(
                  '${(purpose.progress * 100).clamp(0, 999).toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
          Text('Saved so far', style: TextStyle(color: Colors.white.withOpacity(0.76))),
          const SizedBox(height: 6),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(
              formatPrivateMoney(purpose.activeSaved, hideBalances),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.4,
              ),
            ),
          ),
          const SizedBox(height: 22),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              minHeight: 11,
              value: purpose.targetAmount > 0
                  ? purpose.progress.clamp(0.0, 1.0).toDouble()
                  : null,
              backgroundColor: Colors.white.withOpacity(0.18),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  purpose.targetAmount > 0
                      ? 'Target: ${formatPrivateMoney(purpose.targetAmount, hideBalances)}'
                      : 'No fixed target yet',
                  style: TextStyle(color: Colors.white.withOpacity(0.84), fontWeight: FontWeight.w700),
                ),
              ),
              if (purpose.remainingAmount > 0)
                Text(
                  '${formatPrivateMoney(purpose.remainingAmount, hideBalances)} left',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HealthCard extends StatelessWidget {
  const _HealthCard({required this.purpose, required this.hideBalances});

  final SavingsPurpose purpose;
  final bool hideBalances;

  @override
  Widget build(BuildContext context) {
    final color = Color(purpose.colorValue);
    final planned = purpose.plannedAmount > 0 && purpose.plannedFrequency != PlannedFrequency.none
        ? '${formatPrivateMoney(purpose.plannedAmount, hideBalances)} ${purpose.plannedFrequency.label.toLowerCase()}'
        : 'No planned saving set';
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.monitor_heart_outlined, color: color),
              const SizedBox(width: 8),
              Expanded(child: Text(purpose.healthLabel, style: const TextStyle(fontWeight: FontWeight.w900))),
              if (purpose.isRecurring)
                Text('Cycle ${purpose.currentCycleNumber}', style: TextStyle(color: color, fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 10),
          Text('Plan: $planned', style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
          if (purpose.dueDate != null) ...[
            const SizedBox(height: 6),
            Text(
              purpose.isLimitedCycle
                  ? 'Current payment due: ${formatDate(purpose.dueDate!)}'
                  : 'Due date: ${formatDate(purpose.dueDate!)}',
              style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700),
            ),
          ],
          if (purpose.requiredDailySaving > 0) ...[
            const SizedBox(height: 6),
            Text(
              'Required: ${formatPrivateMoney(purpose.requiredDailySaving, hideBalances)}/day',
              style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700),
            ),
          ],
          if (purpose.completedCycles > 0) ...[
            const SizedBox(height: 6),
            Text('Completed cycles: ${purpose.completedCycles}', style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
          ],
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.purpose,
    required this.onUpdatePurposeReminder,
  });

  final SavingsPurpose purpose;
  final UpdateReminderCallback onUpdatePurposeReminder;

  @override
  Widget build(BuildContext context) {
    final color = Color(purpose.colorValue);

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              purpose.reminderEnabled
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Daily reminder', style: TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                Text(
                  purpose.reminderEnabled
                      ? '${purpose.reminderFrequency.label} at ${formatReminderTime(purpose.reminderHour, purpose.reminderMinute)}'
                      : 'Off — tap edit to set a notification',
                  style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => showReminderSheet(
              context: context,
              purpose: purpose,
              onUpdatePurposeReminder: onUpdatePurposeReminder,
            ),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }
}

class _NoEntriesCard extends StatelessWidget {
  const _NoEntriesCard();

  @override
  Widget build(BuildContext context) {
    return const GlassCard(
      padding: EdgeInsets.all(26),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, size: 44, color: AppColors.muted),
          SizedBox(height: 12),
          Text(
            'No savings recorded yet',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
          SizedBox(height: 6),
          Text(
            'Tap “Add Saving” to record today’s contribution.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
