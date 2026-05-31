import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/savings_stats.dart';
import '../../../data/services/storage_service.dart';
import '../models/savings_entry.dart';
import '../models/savings_purpose.dart';
import '../widgets/glass_card.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.purposes,
    required this.hideBalances,
  });

  final List<SavingsPurpose> purposes;
  final bool hideBalances;

  @override
  Widget build(BuildContext context) {
    final visiblePurposes = purposes.where((purpose) => !purpose.isArchived).toList();
    final topPurpose = SavingsStats.topPurpose(visiblePurposes);
    final thisMonth = DateTime(DateTime.now().year, DateTime.now().month);
    final lastMonth = DateTime(thisMonth.year, thisMonth.month - 1);
    final thisMonthReport = _monthReport(thisMonth, visiblePurposes);
    final lastMonthReport = _monthReport(lastMonth, visiblePurposes);
    final delta = thisMonthReport.net - lastMonthReport.net;
    final categories = _categoryTotals(visiblePurposes);
    final bestDay = _bestSavingDay(visiblePurposes);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Row(
          children: [
            Expanded(child: Text('Reports', style: Theme.of(context).textTheme.headlineMedium)),
            IconButton.filledTonal(
              tooltip: 'Copy CSV report',
              onPressed: () => _copyCsv(context),
              icon: const Icon(Icons.table_chart_outlined),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Monthly report, trends, category bars and saving habit insights.',
          style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 18),
        _ReportHero(
          report: thisMonthReport,
          delta: delta,
          hideBalances: hideBalances,
        ),
        const SizedBox(height: 14),
        _SevenDayChart(purposes: visiblePurposes, hideBalances: hideBalances),
        const SizedBox(height: 18),
        _InsightGrid(
          purposes: visiblePurposes,
          report: thisMonthReport,
          bestDay: bestDay,
          hideBalances: hideBalances,
        ),
        const SizedBox(height: 18),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Best performing purpose', style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 8),
              Text(
                topPurpose == null
                    ? 'No purpose yet'
                    : '${topPurpose.name} • ${formatPrivateMoney(topPurpose.activeSaved, hideBalances)}',
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: Text('Category breakdown', style: Theme.of(context).textTheme.titleLarge)),
            Text('${categories.length} categories', style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 12),
        if (categories.isEmpty)
          const GlassCard(
            child: Text(
              'Create goals to see category insights.',
              style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700),
            ),
          )
        else
          _CategoryBars(
            totals: categories,
            hideBalances: hideBalances,
          ),
        const SizedBox(height: 18),
        _CompletedSummary(purposes: visiblePurposes),
      ],
    );
  }

  Future<void> _copyCsv(BuildContext context) async {
    final csv = StorageService.instance.createCsvReport(purposes);
    await Clipboard.setData(ClipboardData(text: csv));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('CSV report copied to clipboard')),
      );
    }
  }

  _MonthReport _monthReport(DateTime month, List<SavingsPurpose> source) {
    var saved = 0.0;
    var withdrawn = 0.0;
    var transactions = 0;

    for (final purpose in source) {
      for (final entry in purpose.entries) {
        if (entry.date.year == month.year && entry.date.month == month.month) {
          transactions++;
          if (entry.type == SavingsEntryType.saving) {
            saved += entry.amount;
          } else {
            withdrawn += entry.amount;
          }
        }
      }
    }

    return _MonthReport(saved: saved, withdrawn: withdrawn, transactions: transactions);
  }

  Map<SavingsCategory, double> _categoryTotals(List<SavingsPurpose> source) {
    final result = <SavingsCategory, double>{};
    for (final purpose in source) {
      result[purpose.category] = (result[purpose.category] ?? 0) + purpose.activeSaved;
    }
    result.removeWhere((_, value) => value == 0);
    final entries = result.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  _BestDay? _bestSavingDay(List<SavingsPurpose> source) {
    final totals = <String, double>{};
    for (final purpose in source) {
      for (final entry in purpose.entries) {
        if (entry.type != SavingsEntryType.saving) continue;
        final key = DateTime(entry.date.year, entry.date.month, entry.date.day)
            .toIso8601String()
            .split('T')
            .first;
        totals[key] = (totals[key] ?? 0) + entry.amount;
      }
    }
    if (totals.isEmpty) return null;
    final best = totals.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return _BestDay(date: DateTime.parse(best.key), amount: best.value);
  }
}

class _ReportHero extends StatelessWidget {
  const _ReportHero({
    required this.report,
    required this.delta,
    required this.hideBalances,
  });

  final _MonthReport report;
  final double delta;
  final bool hideBalances;

  @override
  Widget build(BuildContext context) {
    final isPositive = delta >= 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        gradient: const LinearGradient(
          colors: [Color(0xFF111827), Color(0xFF11745A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.20),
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
              const Icon(Icons.summarize_outlined, color: Colors.white),
              const SizedBox(width: 10),
              Text('This month report', style: TextStyle(color: Colors.white.withOpacity(0.80), fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 24),
          Text('Net saved', style: TextStyle(color: Colors.white.withOpacity(0.72))),
          const SizedBox(height: 5),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(
              formatPrivateMoney(report.net, hideBalances),
              style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _HeroMetric(label: 'Saved', value: formatPrivateMoney(report.saved, hideBalances)),
              const SizedBox(width: 10),
              _HeroMetric(label: 'Withdrawn', value: formatPrivateMoney(report.withdrawn, hideBalances)),
              const SizedBox(width: 10),
              _HeroMetric(label: 'Entries', value: '${report.transactions}'),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '${isPositive ? '+' : ''}${formatPrivateMoney(delta, hideBalances)} vs last month',
            style: TextStyle(color: isPositive ? Colors.greenAccent : Colors.redAccent, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Colors.white.withOpacity(0.70), fontSize: 12)),
            const SizedBox(height: 4),
            FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SevenDayChart extends StatelessWidget {
  const _SevenDayChart({required this.purposes, required this.hideBalances});

  final List<SavingsPurpose> purposes;
  final bool hideBalances;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(7, (i) => DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i)));
    final values = days.map((day) => _savedOnDay(day)).toList();
    final maxValue = values.fold<double>(0, (max, value) => value > max ? value : max);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('7-day savings trend', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              Text(formatPrivateMoney(values.fold<double>(0, (sum, v) => sum + v), hideBalances), style: const TextStyle(fontWeight: FontWeight.w900)),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(days.length, (index) {
                final value = values[index];
                final factor = maxValue <= 0 ? 0.04 : (value / maxValue).clamp(0.04, 1.0);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: factor.toDouble(),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: value > 0 ? AppColors.primary : Colors.grey.withOpacity(0.22),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('${days[index].day}', style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  double _savedOnDay(DateTime day) {
    var total = 0.0;
    for (final purpose in purposes) {
      for (final entry in purpose.entries) {
        if (entry.type == SavingsEntryType.saving && isSameDay(entry.date, day)) {
          total += entry.amount;
        }
      }
    }
    return total;
  }
}

class _InsightGrid extends StatelessWidget {
  const _InsightGrid({
    required this.purposes,
    required this.report,
    required this.bestDay,
    required this.hideBalances,
  });

  final List<SavingsPurpose> purposes;
  final _MonthReport report;
  final _BestDay? bestDay;
  final bool hideBalances;

  @override
  Widget build(BuildContext context) {
    final average = SavingsStats.averageDailySaving(purposes);

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _InsightTile(icon: Icons.query_stats_rounded, label: 'Daily average', value: formatPrivateMoney(average, hideBalances))),
            const SizedBox(width: 12),
            Expanded(child: _InsightTile(icon: Icons.local_fire_department_outlined, label: 'Current streak', value: '${SavingsStats.currentStreak(purposes)} days')),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _InsightTile(icon: Icons.emoji_events_outlined, label: 'Best streak', value: '${SavingsStats.bestStreak(purposes)} days')),
            const SizedBox(width: 12),
            Expanded(
              child: _InsightTile(
                icon: Icons.calendar_today_outlined,
                label: 'Best day',
                value: bestDay == null ? '—' : formatPrivateMoney(bestDay!.amount, hideBalances),
                subtitle: bestDay == null ? null : formatDate(bestDay!.date),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CategoryBars extends StatelessWidget {
  const _CategoryBars({required this.totals, required this.hideBalances});

  final Map<SavingsCategory, double> totals;
  final bool hideBalances;

  @override
  Widget build(BuildContext context) {
    final maxValue = totals.values.fold<double>(0, (max, value) => value > max ? value : max);
    return Column(
      children: totals.entries.map((entry) {
        final factor = maxValue <= 0 ? 0.0 : entry.value / maxValue;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            borderRadius: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(entry.key.label, style: const TextStyle(fontWeight: FontWeight.w900))),
                    Text(formatPrivateMoney(entry.value, hideBalances), style: const TextStyle(fontWeight: FontWeight.w900)),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    minHeight: 9,
                    value: factor.clamp(0.0, 1.0).toDouble(),
                    backgroundColor: AppColors.mint,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _CompletedSummary extends StatelessWidget {
  const _CompletedSummary({required this.purposes});

  final List<SavingsPurpose> purposes;

  @override
  Widget build(BuildContext context) {
    final completedGoals = purposes.where((purpose) => purpose.isCompleted && !purpose.isRecurring).length;
    final completedCycles = purposes.fold<int>(0, (sum, purpose) => sum + purpose.completedCycles);

    return GlassCard(
      child: Row(
        children: [
          const Icon(Icons.workspace_premium_outlined, color: AppColors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$completedGoals completed goals • $completedCycles completed cycles',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({
    required this.icon,
    required this.label,
    required this.value,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 3),
            Text(subtitle!, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}

class _MonthReport {
  const _MonthReport({required this.saved, required this.withdrawn, required this.transactions});

  final double saved;
  final double withdrawn;
  final int transactions;

  double get net => saved - withdrawn;
}

class _BestDay {
  const _BestDay({required this.date, required this.amount});

  final DateTime date;
  final double amount;
}
