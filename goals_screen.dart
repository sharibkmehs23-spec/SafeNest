import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/savings_callbacks.dart';
import '../models/savings_purpose.dart';
import '../widgets/add_entry_sheet.dart';
import '../widgets/add_purpose_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/purpose_card.dart';
import 'purpose_details_screen.dart';

enum GoalSortMode { priority, deadline, progress, amount }

enum GoalStatusFilter {
  active,
  attention,
  dueSoon,
  almostComplete,
  recurring,
  emi,
  fund,
  habit,
  completed,
  archived,
  all;

  String get label => switch (this) {
        GoalStatusFilter.active => 'Active',
        GoalStatusFilter.attention => 'Needs attention',
        GoalStatusFilter.dueSoon => 'Due soon',
        GoalStatusFilter.almostComplete => 'Almost complete',
        GoalStatusFilter.recurring => 'Recurring',
        GoalStatusFilter.emi => 'EMI',
        GoalStatusFilter.fund => 'Funds',
        GoalStatusFilter.habit => 'Habits',
        GoalStatusFilter.completed => 'Completed',
        GoalStatusFilter.archived => 'Archived',
        GoalStatusFilter.all => 'All',
      };
}

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({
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
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  SavingsCategory? _category;
  GoalStatusFilter _status = GoalStatusFilter.active;
  GoalSortMode _sort = GoalSortMode.priority;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredGoals();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Row(
          children: [
            Expanded(child: Text('Goals', style: Theme.of(context).textTheme.headlineMedium)),
            IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: AppColors.ink),
              onPressed: () => showAddPurposeSheet(context, widget.onAddPurpose),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Search, sort and filter your goals without cluttering the dashboard.',
          style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(hintText: 'Search goals', prefixIcon: Icon(Icons.search)),
          onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<GoalSortMode>(
          value: _sort,
          decoration: const InputDecoration(labelText: 'Sort by'),
          items: const [
            DropdownMenuItem(value: GoalSortMode.priority, child: Text('Priority')),
            DropdownMenuItem(value: GoalSortMode.deadline, child: Text('Due date')),
            DropdownMenuItem(value: GoalSortMode.progress, child: Text('Progress')),
            DropdownMenuItem(value: GoalSortMode.amount, child: Text('Amount saved')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _sort = value);
          },
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: GoalStatusFilter.values
                .map(
                  (filter) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(filter.label),
                      selected: _status == filter,
                      onSelected: (_) => setState(() => _status = filter),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('All categories'),
                selected: _category == null,
                onSelected: (_) => setState(() => _category = null),
              ),
              const SizedBox(width: 8),
              ...SavingsCategory.values.map(
                (category) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category.label),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (widget.purposes.isEmpty)
          EmptyState(onCreate: () => showAddPurposeSheet(context, widget.onAddPurpose))
        else if (filtered.isEmpty)
          const _NoFilteredGoals()
        else
          ...filtered.map(
            (purpose) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: PurposeCard(
                purpose: purpose,
                hideBalances: widget.hideBalances,
                onTap: () => _openDetails(context, purpose),
                onQuickAdd: () => showAddEntrySheet(
                  context: context,
                  purpose: purpose,
                  onAddEntry: widget.onAddEntry,
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<SavingsPurpose> _filteredGoals() {
    final filtered = widget.purposes.where((purpose) {
      final categoryMatch = _category == null || purpose.category == _category;
      final searchMatch = _query.isEmpty || purpose.name.toLowerCase().contains(_query) || purpose.category.label.toLowerCase().contains(_query);
      final statusMatch = switch (_status) {
        GoalStatusFilter.active => !purpose.isArchived && !purpose.isCompleted,
        GoalStatusFilter.attention => !purpose.isArchived && (purpose.healthLabel == 'Behind plan' || purpose.healthLabel == 'Needs attention' || purpose.healthLabel == 'Need saving plan' || purpose.healthLabel == 'Needs refill'),
        GoalStatusFilter.dueSoon => !purpose.isArchived && (purpose.remainingDays ?? 9999) <= purpose.priority.dueSoonDays && !purpose.isCompleted,
        GoalStatusFilter.almostComplete => !purpose.isArchived && purpose.progress >= 0.75 && purpose.progress < 1,
        GoalStatusFilter.recurring => !purpose.isArchived && purpose.isRecurring,
        GoalStatusFilter.emi => !purpose.isArchived && purpose.isLimitedCycle,
        GoalStatusFilter.fund => !purpose.isArchived && purpose.isFund,
        GoalStatusFilter.habit => !purpose.isArchived && purpose.isHabit,
        GoalStatusFilter.completed => !purpose.isArchived && purpose.isCompleted,
        GoalStatusFilter.archived => purpose.isArchived,
        GoalStatusFilter.all => true,
      };
      return categoryMatch && searchMatch && statusMatch;
    }).toList();

    filtered.sort((a, b) {
      return switch (_sort) {
        GoalSortMode.priority => b.priority.index.compareTo(a.priority.index),
        GoalSortMode.deadline => (a.dueDate ?? DateTime(9999)).compareTo(b.dueDate ?? DateTime(9999)),
        GoalSortMode.progress => b.progress.compareTo(a.progress),
        GoalSortMode.amount => b.activeSaved.compareTo(a.activeSaved),
      };
    });

    return filtered;
  }

  void _openDetails(BuildContext context, SavingsPurpose purpose) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PurposeDetailsScreen(
          purpose: purpose,
          hideBalances: widget.hideBalances,
          onAddEntry: widget.onAddEntry,
          onUpdateEntry: widget.onUpdateEntry,
          onDeleteEntry: widget.onDeleteEntry,
          onDeletePurpose: widget.onDeletePurpose,
          onUpdatePurpose: widget.onUpdatePurpose,
          onArchivePurpose: widget.onArchivePurpose,
          onUpdatePurposeReminder: widget.onUpdatePurposeReminder,
        ),
      ),
    );
  }
}

class _NoFilteredGoals extends StatelessWidget {
  const _NoFilteredGoals();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.74), borderRadius: BorderRadius.circular(28)),
      child: const Column(
        children: [
          Icon(Icons.filter_alt_off_outlined, size: 42, color: AppColors.muted),
          SizedBox(height: 10),
          Text('No goals match this filter', style: TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
