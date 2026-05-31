import 'savings_entry.dart';

enum SavingsCategory {
  travel,
  education,
  emergency,
  investment,
  shopping,
  vehicle,
  gift,
  health,
  home,
  other;

  String get label => switch (this) {
        SavingsCategory.travel => 'Travel',
        SavingsCategory.education => 'Education',
        SavingsCategory.emergency => 'Emergency',
        SavingsCategory.investment => 'Investment',
        SavingsCategory.shopping => 'Shopping',
        SavingsCategory.vehicle => 'Vehicle',
        SavingsCategory.gift => 'Gift',
        SavingsCategory.health => 'Health',
        SavingsCategory.home => 'Home',
        SavingsCategory.other => 'Other',
      };

  String get storageValue => name;

  static SavingsCategory fromStorage(String? value) {
    return SavingsCategory.values.firstWhere(
      (category) => category.storageValue == value,
      orElse: () => SavingsCategory.other,
    );
  }
}

enum SavingsPriority {
  low,
  medium,
  high;

  String get label => switch (this) {
        SavingsPriority.low => 'Low',
        SavingsPriority.medium => 'Medium',
        SavingsPriority.high => 'High',
      };

  int get dueSoonDays => switch (this) {
        SavingsPriority.high => 14,
        SavingsPriority.medium => 7,
        SavingsPriority.low => 3,
      };

  String get storageValue => name;

  static SavingsPriority fromStorage(String? value) {
    return SavingsPriority.values.firstWhere(
      (priority) => priority.storageValue == value,
      orElse: () => SavingsPriority.medium,
    );
  }
}

enum ReminderFrequency {
  none,
  daily,
  weekly,
  monthly;

  String get label => switch (this) {
        ReminderFrequency.none => 'No reminder',
        ReminderFrequency.daily => 'Daily',
        ReminderFrequency.weekly => 'Weekly',
        ReminderFrequency.monthly => 'Monthly',
      };

  String get storageValue => name;

  static ReminderFrequency fromStorage(String? value) {
    return ReminderFrequency.values.firstWhere(
      (frequency) => frequency.storageValue == value,
      orElse: () => ReminderFrequency.none,
    );
  }
}

enum GoalType {
  oneTime,
  cyclic,
  limitedCycle,
  fund,
  habit;

  String get label => switch (this) {
        GoalType.oneTime => 'One-time',
        GoalType.cyclic => 'Repeating',
        GoalType.limitedCycle => 'EMI / Limited',
        GoalType.fund => 'Fund',
        GoalType.habit => 'Habit',
      };

  String get storageValue => name;

  static GoalType fromStorage(String? value) {
    return GoalType.values.firstWhere(
      (type) => type.storageValue == value,
      orElse: () => GoalType.oneTime,
    );
  }
}

enum CycleScheduleType {
  daysBased,
  monthly;

  String get label => switch (this) {
        CycleScheduleType.daysBased => 'Every X days',
        CycleScheduleType.monthly => 'Monthly',
      };

  String get storageValue => name;

  static CycleScheduleType fromStorage(String? value) {
    return CycleScheduleType.values.firstWhere(
      (type) => type.storageValue == value,
      orElse: () => CycleScheduleType.daysBased,
    );
  }
}

enum CycleResetMode {
  whenTargetReached,
  whenCycleEnds;

  String get label => switch (this) {
        CycleResetMode.whenTargetReached => 'When target reached',
        CycleResetMode.whenCycleEnds => 'On cycle end date',
      };

  String get storageValue => name;

  static CycleResetMode fromStorage(String? value) {
    return CycleResetMode.values.firstWhere(
      (mode) => mode.storageValue == value,
      orElse: () => CycleResetMode.whenCycleEnds,
    );
  }
}

enum PlannedFrequency {
  none,
  daily,
  weekly,
  monthly;

  String get label => switch (this) {
        PlannedFrequency.none => 'No plan',
        PlannedFrequency.daily => 'Daily',
        PlannedFrequency.weekly => 'Weekly',
        PlannedFrequency.monthly => 'Monthly',
      };

  String get storageValue => name;

  static PlannedFrequency fromStorage(String? value) {
    return PlannedFrequency.values.firstWhere(
      (frequency) => frequency.storageValue == value,
      orElse: () => PlannedFrequency.none,
    );
  }
}

enum GoalIcon {
  flag,
  travel,
  education,
  emergency,
  investment,
  shopping,
  vehicle,
  gift,
  health,
  home,
  cycle,
  subscription,
  gold,
  food,
  pet,
  other;

  String get label => switch (this) {
        GoalIcon.flag => 'Goal',
        GoalIcon.travel => 'Travel',
        GoalIcon.education => 'Education',
        GoalIcon.emergency => 'Emergency',
        GoalIcon.investment => 'Investment',
        GoalIcon.shopping => 'Shopping',
        GoalIcon.vehicle => 'Vehicle',
        GoalIcon.gift => 'Gift',
        GoalIcon.health => 'Health',
        GoalIcon.home => 'Home',
        GoalIcon.cycle => 'Cycle',
        GoalIcon.subscription => 'Subscription',
        GoalIcon.gold => 'Gold',
        GoalIcon.food => 'Food',
        GoalIcon.pet => 'Pet',
        GoalIcon.other => 'Other',
      };

  String get storageValue => name;

  static GoalIcon fromStorage(String? value) {
    return GoalIcon.values.firstWhere(
      (icon) => icon.storageValue == value,
      orElse: () => GoalIcon.flag,
    );
  }
}

enum GoalStatus {
  active,
  onTrack,
  behind,
  needsAttention,
  dueSoon,
  almostComplete,
  completed,
  archived,
  cycleReady,
  cycleDue,
  fundHealthy,
  fundNeedsRefill,
  habitActive;
}

class SavingsPurpose {
  SavingsPurpose({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.colorValue,
    required this.reminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
    required this.entries,
    this.category = SavingsCategory.other,
    this.priority = SavingsPriority.medium,
    this.reminderFrequency = ReminderFrequency.daily,
    this.deadline,
    this.isArchived = false,
    this.goalType = GoalType.oneTime,
    this.goalIcon = GoalIcon.flag,
    this.plannedAmount = 0,
    this.plannedFrequency = PlannedFrequency.none,
    this.cycleLengthDays = 30,
    this.currentCycleNumber = 1,
    this.completedCycles = 0,
    this.totalCycles = 0,
    this.cycleResetMode = CycleResetMode.whenCycleEnds,
    this.scheduleType = CycleScheduleType.daysBased,
    this.dueDayOfMonth = 1,
    DateTime? scheduleStartDate,
    DateTime? cycleStartDate,
    DateTime? createdAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        scheduleStartDate = scheduleStartDate ?? cycleStartDate ?? createdAt ?? DateTime.now(),
        cycleStartDate = cycleStartDate ?? scheduleStartDate ?? createdAt ?? DateTime.now();

  final String id;
  String name;
  double targetAmount;
  int colorValue;
  SavingsCategory category;
  SavingsPriority priority;
  ReminderFrequency reminderFrequency;
  DateTime? deadline;
  bool isArchived;
  DateTime createdAt;
  bool reminderEnabled;
  int reminderHour;
  int reminderMinute;
  GoalType goalType;
  GoalIcon goalIcon;
  double plannedAmount;
  PlannedFrequency plannedFrequency;
  int cycleLengthDays;
  DateTime cycleStartDate;
  int currentCycleNumber;
  int completedCycles;
  int totalCycles;
  CycleResetMode cycleResetMode;
  CycleScheduleType scheduleType;
  DateTime scheduleStartDate;
  int dueDayOfMonth;
  final List<SavingsEntry> entries;

  bool get isCyclic => goalType == GoalType.cyclic;
  bool get isLimitedCycle => goalType == GoalType.limitedCycle;
  bool get isRecurring => isCyclic || isLimitedCycle;
  bool get isFund => goalType == GoalType.fund;
  bool get isHabit => goalType == GoalType.habit;

  double get totalSaved => entries.fold<double>(0, (sum, entry) => sum + entry.signedAmount);

  double get totalContributions => entries
      .where((entry) => entry.type == SavingsEntryType.saving)
      .fold<double>(0, (sum, entry) => sum + entry.amount);

  double get totalWithdrawn => entries
      .where((entry) => entry.type == SavingsEntryType.withdrawal)
      .fold<double>(0, (sum, entry) => sum + entry.amount);

  double get currentCycleContributions => entries
      .where((entry) => entry.cycleNumber == currentCycleNumber && entry.type == SavingsEntryType.saving)
      .fold<double>(0, (sum, entry) => sum + entry.amount);

  double get currentCycleWithdrawn => entries
      .where((entry) => entry.cycleNumber == currentCycleNumber && entry.type == SavingsEntryType.withdrawal)
      .fold<double>(0, (sum, entry) => sum + entry.amount);

  double get currentCycleSaved => currentCycleContributions;

  DateTime? get dueDate {
    if (isRecurring) return currentCycleEnd;
    return deadline;
  }

  DateTime get currentCycleEnd {
    if (scheduleType == CycleScheduleType.monthly) {
      return _monthlyDueDate(currentCycleNumber);
    }
    return cycleStartDate.add(Duration(days: cycleLengthDays));
  }

  DateTime get currentCycleStart {
    if (scheduleType == CycleScheduleType.monthly) {
      if (currentCycleNumber <= 1) return scheduleStartDate;
      return _monthlyDueDate(currentCycleNumber - 1).add(const Duration(days: 1));
    }
    return cycleStartDate;
  }

  DateTime _monthlyDueDate(int cycleNumber) {
    final base = DateTime(scheduleStartDate.year, scheduleStartDate.month + cycleNumber - 1, 1);
    final lastDay = DateTime(base.year, base.month + 1, 0).day;
    final day = dueDayOfMonth.clamp(1, lastDay).toInt();
    return DateTime(base.year, base.month, day);
  }

  int get currentCycleDaysLeft {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(currentCycleEnd.year, currentCycleEnd.month, currentCycleEnd.day);
    return end.difference(today).inDays.clamp(0, 9999).toInt();
  }

  int cycleNumberForDate(DateTime date) {
    if (!isRecurring) return 1;
    final cleanDate = DateTime(date.year, date.month, date.day);

    if (scheduleType == CycleScheduleType.monthly) {
      final start = DateTime(scheduleStartDate.year, scheduleStartDate.month, 1);
      var months = (cleanDate.year - start.year) * 12 + cleanDate.month - start.month;
      if (months < 0) months = 0;
      var cycle = months + 1;
      final due = _monthlyDueDate(cycle);
      if (cleanDate.isAfter(due)) cycle += 1;
      if (isLimitedCycle && totalCycles > 0) return cycle.clamp(1, totalCycles).toInt();
      return cycle;
    }

    final anchor = DateTime(scheduleStartDate.year, scheduleStartDate.month, scheduleStartDate.day);
    final diff = cleanDate.difference(anchor).inDays;
    final cycle = diff < 0 ? 1 : (diff ~/ cycleLengthDays) + 1;
    if (isLimitedCycle && totalCycles > 0) return cycle.clamp(1, totalCycles).toInt();
    return cycle;
  }

  void syncCycleWithDate([DateTime? date]) {
    if (!isRecurring || cycleResetMode == CycleResetMode.whenTargetReached) return;
    final cycle = cycleNumberForDate(date ?? DateTime.now());
    if (cycle > currentCycleNumber) {
      currentCycleNumber = cycle;
      cycleStartDate = scheduleType == CycleScheduleType.monthly
          ? (cycle <= 1
              ? scheduleStartDate
              : _monthlyDueDate(cycle - 1).add(const Duration(days: 1)))
          : DateTime(scheduleStartDate.year, scheduleStartDate.month, scheduleStartDate.day)
              .add(Duration(days: (cycle - 1) * cycleLengthDays));
      if (isLimitedCycle && totalCycles > 0) {
        completedCycles = (cycle - 1).clamp(0, totalCycles).toInt();
      }
    }
  }

  double get activeSaved {
    if (isRecurring) return currentCycleContributions;
    if (isHabit) return totalContributions;
    return totalSaved;
  }

  double get progress {
    if (isHabit && plannedAmount > 0) return todaySaved / plannedAmount;
    return targetAmount <= 0 ? 0 : activeSaved / targetAmount;
  }

  double get todaySaved {
    final now = DateTime.now();
    return entries
        .where((entry) => entry.type == SavingsEntryType.saving && entry.date.year == now.year && entry.date.month == now.month && entry.date.day == now.day)
        .fold<double>(0, (sum, entry) => sum + entry.amount);
  }

  double get remainingAmount => targetAmount <= 0 ? 0 : (targetAmount - activeSaved).clamp(0.0, double.infinity).toDouble();

  int? get remainingDays {
    if (isRecurring) return currentCycleDaysLeft;
    if (deadline == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(deadline!.year, deadline!.month, deadline!.day);
    return end.difference(today).inDays.clamp(0, 99999).toInt();
  }

  double get requiredDailySaving {
    if (isHabit) return plannedFrequency == PlannedFrequency.daily ? plannedAmount : plannedDailyAmount;
    final days = remainingDays;
    if (days == null || days <= 0 || remainingAmount <= 0) return 0;
    return remainingAmount / days;
  }

  double get plannedDailyAmount => switch (plannedFrequency) {
        PlannedFrequency.daily => plannedAmount,
        PlannedFrequency.weekly => plannedAmount / 7,
        PlannedFrequency.monthly => plannedAmount / 30,
        PlannedFrequency.none => 0,
      };

  double get actualDailyPace {
    final start = isRecurring ? cycleStartDate : createdAt;
    final now = DateTime.now();
    final days = DateTime(now.year, now.month, now.day).difference(DateTime(start.year, start.month, start.day)).inDays + 1;
    return days <= 0 ? activeSaved : activeSaved / days;
  }

  bool get cycleTargetReached => isRecurring && targetAmount > 0 && currentCycleContributions >= targetAmount;

  bool get isCompleted {
    if (isArchived) return false;
    if (isLimitedCycle) return totalCycles > 0 && completedCycles >= totalCycles;
    if (isCyclic || isHabit || isFund) return false;
    return targetAmount > 0 && activeSaved >= targetAmount;
  }

  GoalStatus get status {
    if (isArchived) return GoalStatus.archived;
    if (isCompleted) return GoalStatus.completed;
    if (isHabit) return GoalStatus.habitActive;
    if (isFund) return targetAmount > 0 && totalSaved >= targetAmount ? GoalStatus.fundHealthy : GoalStatus.fundNeedsRefill;
    if (isRecurring && cycleTargetReached) return GoalStatus.cycleReady;
    if ((remainingDays ?? 9999) == 0 && !cycleTargetReached) return GoalStatus.cycleDue;
    if (progress >= 0.75 && progress < 1) return GoalStatus.almostComplete;
    if ((remainingDays ?? 9999) <= priority.dueSoonDays && !cycleTargetReached) return GoalStatus.dueSoon;
    if (healthLabel == 'Behind plan') return GoalStatus.behind;
    if (healthLabel == 'Needs attention' || healthLabel == 'Need saving plan') return GoalStatus.needsAttention;
    if (healthLabel == 'On track') return GoalStatus.onTrack;
    return GoalStatus.active;
  }

  String get statusLabel {
    if (isArchived) return 'Archived';
    if (isLimitedCycle) return isCompleted ? 'EMI complete' : 'Payment $currentCycleNumber of ${totalCycles <= 0 ? '?' : totalCycles}';
    if (isCyclic) return cycleTargetReached ? 'Ready for cycle' : 'Cycle $currentCycleNumber • $currentCycleDaysLeft days left';
    if (isFund) return targetAmount > 0 && totalSaved >= targetAmount ? 'Fund healthy' : 'Needs refill';
    if (isHabit) return 'Habit active';
    if (isCompleted) return 'Completed';
    if (deadline == null || targetAmount <= 0) return 'Active';
    final days = remainingDays ?? 0;
    if (days == 0) return 'Due today';
    return '$days days left';
  }

  String get healthLabel {
    if (isArchived) return 'Archived';
    if (isCompleted) return 'Completed';
    if (isHabit) return todaySaved >= plannedDailyAmount && plannedDailyAmount > 0 ? 'Habit done today' : 'Keep streak alive';
    if (isFund) return targetAmount > 0 && totalSaved >= targetAmount ? 'Fund healthy' : 'Needs refill';
    if (isRecurring && cycleTargetReached) return isLimitedCycle ? 'Payment ready' : 'Cycle ready';
    if (targetAmount <= 0) return 'Open goal';
    if (remainingDays == null) return 'No deadline';
    final required = requiredDailySaving;
    if (plannedAmount <= 0 || plannedFrequency == PlannedFrequency.none) return required > 0 ? 'Need saving plan' : 'On track';
    if (actualDailyPace >= required) return 'On track';
    final dailyPlan = plannedDailyAmount;
    if (dailyPlan >= required) return 'On track';
    if (dailyPlan >= required * 0.75 || actualDailyPace >= required * 0.75) return 'Needs attention';
    return 'Behind plan';
  }

  int get notificationId {
    final numericId = int.tryParse(id) ?? id.codeUnits.fold<int>(0, (sum, unit) => sum + unit * 31);
    final safeId = numericId.abs() % 2147480000;
    return safeId == 0 ? 1 : safeId;
  }

  void addEntry(SavingsEntry entry) {
    entries.add(entry);
    entries.sort((a, b) => b.date.compareTo(a.date));
  }

  void deleteEntry(String entryId) {
    entries.removeWhere((entry) => entry.id == entryId);
  }

  bool get shouldAdvanceOnTargetReached => isRecurring && (isLimitedCycle || cycleResetMode == CycleResetMode.whenTargetReached);

  void completeCurrentCycle(DateTime completedAt) {
    if (!isRecurring) return;
    if (isLimitedCycle && totalCycles > 0 && completedCycles >= totalCycles) return;
    completedCycles += 1;
    if (isLimitedCycle && totalCycles > 0 && completedCycles >= totalCycles) return;
    currentCycleNumber += 1;
    cycleStartDate = DateTime(completedAt.year, completedAt.month, completedAt.day);
  }

  void updateReminder({required bool enabled, required int hour, required int minute, required ReminderFrequency frequency}) {
    reminderEnabled = enabled;
    reminderHour = hour;
    reminderMinute = minute;
    reminderFrequency = frequency;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'targetAmount': targetAmount,
        'colorValue': colorValue,
        'category': category.storageValue,
        'priority': priority.storageValue,
        'reminderFrequency': reminderFrequency.storageValue,
        'deadline': deadline?.toIso8601String(),
        'isArchived': isArchived,
        'createdAt': createdAt.toIso8601String(),
        'reminderEnabled': reminderEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'goalType': goalType.storageValue,
        'goalIcon': goalIcon.storageValue,
        'plannedAmount': plannedAmount,
        'plannedFrequency': plannedFrequency.storageValue,
        'cycleLengthDays': cycleLengthDays,
        'cycleStartDate': cycleStartDate.toIso8601String(),
        'currentCycleNumber': currentCycleNumber,
        'completedCycles': completedCycles,
        'totalCycles': totalCycles,
        'cycleResetMode': cycleResetMode.storageValue,
        'scheduleType': scheduleType.storageValue,
        'scheduleStartDate': scheduleStartDate.toIso8601String(),
        'dueDayOfMonth': dueDayOfMonth,
        'entries': entries.map((entry) => entry.toJson()).toList(),
      };

  factory SavingsPurpose.fromJson(Map<String, dynamic> json) {
    final reminderEnabled = json['reminderEnabled'] as bool? ?? false;
    final storedFrequency = json['reminderFrequency'] as String?;
    final reminderFrequency = storedFrequency == null && reminderEnabled ? ReminderFrequency.daily : ReminderFrequency.fromStorage(storedFrequency);
    final createdAt = json['createdAt'] == null ? DateTime.now() : DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now();

    final goalType = GoalType.fromStorage(json['goalType'] as String?);
    final defaultResetMode = goalType == GoalType.limitedCycle
        ? CycleResetMode.whenTargetReached
        : CycleResetMode.whenCycleEnds;

    return SavingsPurpose(
      id: json['id'] as String,
      name: json['name'] as String,
      targetAmount: (json['targetAmount'] as num).toDouble(),
      colorValue: json['colorValue'] as int,
      category: SavingsCategory.fromStorage(json['category'] as String?),
      priority: SavingsPriority.fromStorage(json['priority'] as String?),
      reminderFrequency: reminderFrequency,
      deadline: json['deadline'] == null ? null : DateTime.tryParse(json['deadline'] as String),
      isArchived: json['isArchived'] as bool? ?? false,
      createdAt: createdAt,
      reminderEnabled: reminderEnabled,
      reminderHour: json['reminderHour'] as int? ?? 20,
      reminderMinute: json['reminderMinute'] as int? ?? 0,
      goalType: goalType,
      goalIcon: GoalIcon.fromStorage(json['goalIcon'] as String?),
      plannedAmount: (json['plannedAmount'] as num?)?.toDouble() ?? 0,
      plannedFrequency: PlannedFrequency.fromStorage(json['plannedFrequency'] as String?),
      cycleLengthDays: json['cycleLengthDays'] as int? ?? 30,
      scheduleType: CycleScheduleType.fromStorage(json['scheduleType'] as String?),
      scheduleStartDate: json['scheduleStartDate'] == null
          ? (json['cycleStartDate'] == null ? createdAt : DateTime.tryParse(json['cycleStartDate'] as String) ?? createdAt)
          : DateTime.tryParse(json['scheduleStartDate'] as String) ?? createdAt,
      dueDayOfMonth: json['dueDayOfMonth'] as int? ?? createdAt.day,
      cycleStartDate: json['cycleStartDate'] == null ? createdAt : DateTime.tryParse(json['cycleStartDate'] as String) ?? createdAt,
      currentCycleNumber: json['currentCycleNumber'] as int? ?? 1,
      completedCycles: json['completedCycles'] as int? ?? 0,
      totalCycles: json['totalCycles'] as int? ?? 0,
      cycleResetMode: json['cycleResetMode'] == null
          ? defaultResetMode
          : CycleResetMode.fromStorage(json['cycleResetMode'] as String?),
      entries: (json['entries'] as List<dynamic>? ?? []).map((entry) => SavingsEntry.fromJson(entry as Map<String, dynamic>)).toList()
        ..sort((a, b) => b.date.compareTo(a.date)),
    )..syncCycleWithDate();
  }
}
