import '../../features/savings/models/savings_entry.dart';
import '../../features/savings/models/savings_purpose.dart';
import 'formatters.dart';

class SavingsStats {
  SavingsStats._();

  static double totalSaved(List<SavingsPurpose> purposes) {
    return purposes.fold<double>(0, (sum, purpose) => sum + purpose.totalSaved);
  }

  static double todaySaved(List<SavingsPurpose> purposes) {
    final today = DateTime.now();
    return purposes.fold<double>(0, (sum, purpose) {
      return sum +
          purpose.entries
              .where((entry) =>
                  entry.type == SavingsEntryType.saving &&
                  isSameDay(entry.date, today))
              .fold<double>(0, (entrySum, entry) => entrySum + entry.amount);
    });
  }

  static double monthSaved(List<SavingsPurpose> purposes) {
    final now = DateTime.now();
    return purposes.fold<double>(0, (sum, purpose) {
      return sum +
          purpose.entries
              .where((entry) =>
                  entry.type == SavingsEntryType.saving &&
                  entry.date.year == now.year &&
                  entry.date.month == now.month)
              .fold<double>(0, (entrySum, entry) => entrySum + entry.amount);
    });
  }

  static int totalEntries(List<SavingsPurpose> purposes) {
    return purposes.fold<int>(0, (sum, purpose) => sum + purpose.entries.length);
  }

  static int completedGoals(List<SavingsPurpose> purposes) {
    return purposes.where((purpose) => purpose.isCompleted).length;
  }

  static SavingsPurpose? topPurpose(List<SavingsPurpose> purposes) {
    if (purposes.isEmpty) return null;
    final sorted = [...purposes]..sort((a, b) => b.totalSaved.compareTo(a.totalSaved));
    return sorted.first;
  }

  static double averageDailySaving(List<SavingsPurpose> purposes) {
    final savingEntries = purposes
        .expand((purpose) => purpose.entries)
        .where((entry) => entry.type == SavingsEntryType.saving)
        .toList();

    if (savingEntries.isEmpty) return 0;

    savingEntries.sort((a, b) => a.date.compareTo(b.date));
    final first = DateTime(
      savingEntries.first.date.year,
      savingEntries.first.date.month,
      savingEntries.first.date.day,
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = today.difference(first).inDays + 1;
    final total = savingEntries.fold<double>(0, (sum, entry) => sum + entry.amount);
    return days <= 0 ? total : total / days;
  }

  static int currentStreak(List<SavingsPurpose> purposes) {
    final savingDates = _savingDates(purposes);
    if (savingDates.isEmpty) return 0;

    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    var streak = 0;

    while (savingDates.contains(_dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }

  static int bestStreak(List<SavingsPurpose> purposes) {
    final dates = _savingDates(purposes).toList()..sort();
    if (dates.isEmpty) return 0;

    var best = 1;
    var current = 1;

    for (var i = 1; i < dates.length; i++) {
      final previous = DateTime.parse(dates[i - 1]);
      final currentDate = DateTime.parse(dates[i]);
      if (currentDate.difference(previous).inDays == 1) {
        current++;
      } else {
        current = 1;
      }
      if (current > best) best = current;
    }

    return best;
  }

  static Map<String, double> savingsByDate(List<SavingsPurpose> purposes) {
    final result = <String, double>{};
    for (final purpose in purposes) {
      for (final entry in purpose.entries) {
        final key = _dateKey(entry.date);
        result[key] = (result[key] ?? 0) + entry.signedAmount;
      }
    }
    return result;
  }

  static Set<String> _savingDates(List<SavingsPurpose> purposes) {
    return purposes
        .expand((purpose) => purpose.entries)
        .where((entry) => entry.type == SavingsEntryType.saving)
        .map((entry) => _dateKey(entry.date))
        .toSet();
  }

  static String _dateKey(DateTime date) {
    final clean = DateTime(date.year, date.month, date.day);
    return clean.toIso8601String().split('T').first;
  }
}
