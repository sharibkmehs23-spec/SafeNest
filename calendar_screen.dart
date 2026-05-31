import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../models/savings_entry.dart';
import '../models/savings_purpose.dart';
import '../widgets/glass_card.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.purposes,
    required this.hideBalances,
  });

  final List<SavingsPurpose> purposes;
  final bool hideBalances;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  @override
  Widget build(BuildContext context) {
    final monthEntries = _entriesForMonth(_focusedMonth);
    final selectedEntries = _entriesForDay(_selectedDay);
    final monthSaved = _sumEntries(monthEntries, SavingsEntryType.saving);
    final monthWithdrawn = _sumEntries(monthEntries, SavingsEntryType.withdrawal);
    final net = monthSaved - monthWithdrawn;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Calendar', style: Theme.of(context).textTheme.headlineMedium),
            ),
            IconButton.filledTonal(
              onPressed: () => setState(() {
                final now = DateTime.now();
                _focusedMonth = DateTime(now.year, now.month);
                _selectedDay = DateTime(now.year, now.month, now.day);
              }),
              icon: const Icon(Icons.today_outlined),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Monthly view with savings, withdrawals and daily activity.',
          style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _MonthMetricCard(
                label: 'Saved',
                value: formatPrivateMoney(monthSaved, widget.hideBalances),
                icon: Icons.arrow_upward_rounded,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MonthMetricCard(
                label: 'Withdrawn',
                value: formatPrivateMoney(monthWithdrawn, widget.hideBalances),
                icon: Icons.arrow_downward_rounded,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MonthMetricCard(
                label: 'Net',
                value: formatPrivateMoney(net, widget.hideBalances),
                icon: Icons.account_balance_wallet_outlined,
                color: AppColors.gold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        GlassCard(
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() {
                      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
                      _selectedDay = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
                    }),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Text(
                      _monthTitle(_focusedMonth),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() {
                      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
                      _selectedDay = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
                    }),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Row(
                children: [
                  _WeekdayLabel('Sun'),
                  _WeekdayLabel('Mon'),
                  _WeekdayLabel('Tue'),
                  _WeekdayLabel('Wed'),
                  _WeekdayLabel('Thu'),
                  _WeekdayLabel('Fri'),
                  _WeekdayLabel('Sat'),
                ],
              ),
              const SizedBox(height: 8),
              _CalendarGrid(
                focusedMonth: _focusedMonth,
                selectedDay: _selectedDay,
                entries: monthEntries,
                onDaySelected: (day) => setState(() => _selectedDay = day),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          isSameDay(_selectedDay, DateTime.now()) ? 'Today' : formatDate(_selectedDay),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        if (selectedEntries.isEmpty)
          const GlassCard(
            child: Text(
              'No transactions recorded on this date.',
              style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700),
            ),
          )
        else
          ...selectedEntries.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _DayEntryTile(
                item: item,
                hideBalances: widget.hideBalances,
              ),
            ),
          ),
      ],
    );
  }

  List<_CalendarEntry> _entriesForMonth(DateTime month) {
    final result = <_CalendarEntry>[];
    for (final purpose in widget.purposes) {
      for (final entry in purpose.entries) {
        if (entry.date.year == month.year && entry.date.month == month.month) {
          result.add(_CalendarEntry(purpose: purpose, entry: entry));
        }
      }
    }
    return result..sort((a, b) => b.entry.date.compareTo(a.entry.date));
  }

  List<_CalendarEntry> _entriesForDay(DateTime day) {
    return _entriesForMonth(day)
        .where((item) => isSameDay(item.entry.date, day))
        .toList();
  }

  double _sumEntries(List<_CalendarEntry> entries, SavingsEntryType type) {
    return entries
        .where((item) => item.entry.type == type)
        .fold<double>(0, (sum, item) => sum + item.entry.amount);
  }

  String _monthTitle(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.focusedMonth,
    required this.selectedDay,
    required this.entries,
    required this.onDaySelected,
  });

  final DateTime focusedMonth;
  final DateTime selectedDay;
  final List<_CalendarEntry> entries;
  final ValueChanged<DateTime> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final leadingDays = firstDay.weekday % 7;
    final start = firstDay.subtract(Duration(days: leadingDays));
    final days = List.generate(42, (index) => start.add(Duration(days: index)));

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: days.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemBuilder: (context, index) {
        final day = days[index];
        final isThisMonth = day.month == focusedMonth.month;
        final isToday = isSameDay(day, DateTime.now());
        final isSelected = isSameDay(day, selectedDay);
        final dayEntries = entries.where((item) => isSameDay(item.entry.date, day)).toList();
        final hasSaving = dayEntries.any((item) => item.entry.type == SavingsEntryType.saving);
        final hasWithdrawal = dayEntries.any((item) => item.entry.type == SavingsEntryType.withdrawal);

        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => onDaySelected(day),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary
                  : isToday
                      ? AppColors.gold.withOpacity(0.18)
                      : Colors.white.withOpacity(isThisMonth ? 0.58 : 0.20),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isToday ? AppColors.gold : Colors.white.withOpacity(0.5),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${day.day}',
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : isThisMonth
                            ? null
                            : AppColors.muted,
                    fontWeight: isSelected || isToday ? FontWeight.w900 : FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (hasSaving) const _Dot(color: AppColors.primary),
                    if (hasWithdrawal) const _Dot(color: Colors.redAccent),
                    if (!hasSaving && !hasWithdrawal)
                      const SizedBox(width: 6, height: 6),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DayEntryTile extends StatelessWidget {
  const _DayEntryTile({required this.item, required this.hideBalances});

  final _CalendarEntry item;
  final bool hideBalances;

  @override
  Widget build(BuildContext context) {
    final isSaving = item.entry.type == SavingsEntryType.saving;
    final color = isSaving ? AppColors.primary : Colors.redAccent;

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 22,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.12),
            child: Icon(isSaving ? Icons.add_rounded : Icons.remove_rounded, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.purpose.name, style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                Text(
                  '${item.entry.source.label} • Cycle ${item.entry.cycleNumber}',
                  style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Text(
            '${isSaving ? '+' : '-'}${formatPrivateMoney(item.entry.amount, hideBalances)}',
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _MonthMetricCard extends StatelessWidget {
  const _MonthMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 4),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          ),
        ],
      ),
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  const _WeekdayLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w800, fontSize: 12),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _CalendarEntry {
  const _CalendarEntry({required this.purpose, required this.entry});

  final SavingsPurpose purpose;
  final SavingsEntry entry;
}
