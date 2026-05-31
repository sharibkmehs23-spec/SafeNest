import 'savings_entry.dart';
import 'savings_purpose.dart';

typedef AddPurposeCallback = void Function({
  required String name,
  required double targetAmount,
  required int colorValue,
  required bool reminderEnabled,
  required int reminderHour,
  required int reminderMinute,
  required SavingsCategory category,
  required SavingsPriority priority,
  required ReminderFrequency reminderFrequency,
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
});

typedef UpdatePurposeCallback = void Function({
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
});

typedef AddEntryCallback = void Function(String purposeId, SavingsEntry entry);
typedef UpdateEntryCallback = void Function(
  String purposeId,
  String entryId,
  SavingsEntry updatedEntry,
);
typedef DeleteEntryCallback = void Function(String purposeId, String entryId);
typedef DeletePurposeCallback = void Function(String purposeId);
typedef ArchivePurposeCallback = void Function(String purposeId, bool archived);

typedef UpdateReminderCallback = void Function({
  required String purposeId,
  required bool enabled,
  required int hour,
  required int minute,
  required ReminderFrequency frequency,
});
