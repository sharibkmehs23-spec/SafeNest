import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../data/services/notification_service.dart';
import '../data/services/storage_service.dart';
import '../features/savings/models/savings_entry.dart';
import '../features/savings/models/savings_purpose.dart';
import '../features/savings/screens/home_screen.dart';
import '../features/savings/screens/lock_screen.dart';
import '../features/savings/screens/onboarding_screen.dart';

class DailySavingsApp extends StatefulWidget {
  const DailySavingsApp({super.key});

  @override
  State<DailySavingsApp> createState() => _DailySavingsAppState();
}

class _DailySavingsAppState extends State<DailySavingsApp> with WidgetsBindingObserver {
  final _storage = StorageService.instance;
  final _notifications = NotificationService.instance;

  List<SavingsPurpose> _purposes = [];
  AppSettingsData _settings = const AppSettingsData(
    hideBalances: false,
    darkMode: false,
    onboardingDone: false,
  );
  bool _isLoading = true;
  bool _isUnlocked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadApp();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      if (_settings.pinEnabled && _settings.autoLockEnabled) {
        setState(() => _isUnlocked = false);
      }
    }
  }

  Future<void> _loadApp() async {
    final loadedPurposes = await _storage.loadPurposes();
    final loadedSettings = await _storage.loadSettings();

    if (!mounted) return;
    setState(() {
      _purposes = loadedPurposes;
      _settings = loadedSettings;
      _isUnlocked = !loadedSettings.pinEnabled;
      _isLoading = false;
    });

    _notifications.syncAllReminders(loadedPurposes);
  }

  Future<void> _persistPurposes() => _storage.savePurposes(_purposes);
  Future<void> _persistSettings() => _storage.saveSettings(_settings);

  void _addPurpose({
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
  }) {
    final purpose = SavingsPurpose(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      targetAmount: targetAmount,
      colorValue: colorValue,
      reminderEnabled: reminderEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      category: category,
      priority: priority,
      reminderFrequency: reminderFrequency,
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
      entries: [],
    );

    setState(() => _purposes = [purpose, ..._purposes]);
    _persistPurposes();
    _notifications.syncPurposeReminder(purpose);
  }

  void _updatePurpose({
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
    SavingsPurpose? updated;
    setState(() {
      final purpose = _purposes.firstWhere((item) => item.id == purposeId);
      purpose.name = name;
      purpose.targetAmount = targetAmount;
      purpose.colorValue = colorValue;
      purpose.category = category;
      purpose.priority = priority;
      purpose.deadline = deadline;
      purpose.goalType = goalType;
      purpose.goalIcon = goalIcon;
      purpose.plannedAmount = plannedAmount;
      purpose.plannedFrequency = plannedFrequency;
      purpose.cycleLengthDays = cycleLengthDays;
      purpose.totalCycles = totalCycles;
      purpose.cycleResetMode = cycleResetMode;
      purpose.scheduleType = scheduleType;
      purpose.scheduleStartDate = scheduleStartDate;
      purpose.dueDayOfMonth = dueDayOfMonth;
      updated = purpose;
    });
    _persistPurposes();
    if (updated != null) _notifications.syncPurposeReminder(updated!);
  }

  void _archivePurpose(String purposeId, bool archived) {
    SavingsPurpose? updated;
    setState(() {
      final purpose = _purposes.firstWhere((item) => item.id == purposeId);
      purpose.isArchived = archived;
      updated = purpose;
    });
    _persistPurposes();
    if (updated != null) _notifications.syncPurposeReminder(updated!);
  }

  void _deletePurpose(String purposeId) {
    SavingsPurpose? purposeToDelete;
    for (final purpose in _purposes) {
      if (purpose.id == purposeId) {
        purposeToDelete = purpose;
        break;
      }
    }

    if (purposeToDelete != null) {
      _notifications.cancelPurposeReminder(purposeToDelete);
    }

    setState(() {
      _purposes.removeWhere((purpose) => purpose.id == purposeId);
    });
    _persistPurposes();
  }

  void _addEntry(String purposeId, SavingsEntry entry) {
    SavingsPurpose? goalReachedPurpose;

    setState(() {
      final purpose = _purposes.firstWhere((item) => item.id == purposeId);
      purpose.syncCycleWithDate(entry.date);
      final entryCycle = purpose.cycleResetMode == CycleResetMode.whenTargetReached
          ? purpose.currentCycleNumber
          : purpose.cycleNumberForDate(entry.date);
      final previousTotal = purpose.activeSaved;
      final entryForCycle = entry.copyWith(cycleNumber: entryCycle);
      purpose.addEntry(entryForCycle);

      final reachedTarget = entry.type == SavingsEntryType.saving &&
          purpose.targetAmount > 0 &&
          previousTotal < purpose.targetAmount &&
          purpose.activeSaved >= purpose.targetAmount;

      if (reachedTarget) {
        goalReachedPurpose = purpose;
        if (purpose.shouldAdvanceOnTargetReached) {
          purpose.completeCurrentCycle(entry.date);
        }
      }
    });

    _persistPurposes();

    if (goalReachedPurpose != null) {
      _notifications.showGoalReached(goalReachedPurpose!);
      _notifications.syncPurposeReminder(goalReachedPurpose!);
    }
  }

  void _updateEntry(String purposeId, String entryId, SavingsEntry updatedEntry) {
    SavingsPurpose? completedPurpose;
    setState(() {
      final purpose = _purposes.firstWhere((item) => item.id == purposeId);
      final index = purpose.entries.indexWhere((entry) => entry.id == entryId);
      if (index == -1) return;
      purpose.entries[index] = updatedEntry;
      purpose.entries.sort((a, b) => b.date.compareTo(a.date));
      if (purpose.shouldAdvanceOnTargetReached &&
          purpose.targetAmount > 0 &&
          purpose.currentCycleSaved >= purpose.targetAmount) {
        completedPurpose = purpose;
        purpose.completeCurrentCycle(updatedEntry.date);
      }
    });
    _persistPurposes();
    if (completedPurpose != null) {
      _notifications.showGoalReached(completedPurpose!);
      _notifications.syncPurposeReminder(completedPurpose!);
    }
  }

  void _deleteEntry(String purposeId, String entryId) {
    setState(() {
      final purpose = _purposes.firstWhere((item) => item.id == purposeId);
      purpose.deleteEntry(entryId);
    });
    _persistPurposes();
  }

  void _updatePurposeReminder({
    required String purposeId,
    required bool enabled,
    required int hour,
    required int minute,
    required ReminderFrequency frequency,
  }) {
    SavingsPurpose? updatedPurpose;

    setState(() {
      final purpose = _purposes.firstWhere((item) => item.id == purposeId);
      purpose.updateReminder(
        enabled: enabled,
        hour: hour,
        minute: minute,
        frequency: frequency,
      );
      updatedPurpose = purpose;
    });

    _persistPurposes();

    if (updatedPurpose != null) {
      _notifications.syncPurposeReminder(updatedPurpose!);
    }
  }

  void _updateSettings(AppSettingsData settings) {
    setState(() {
      _settings = settings;
      if (!settings.pinEnabled) _isUnlocked = true;
    });
    _persistSettings();
  }

  void _unlockApp() {
    setState(() => _isUnlocked = true);
  }

  void _finishOnboarding() {
    _updateSettings(_settings.copyWith(onboardingDone: true));
  }

  void _importBackup(BackupBundle backup) {
    setState(() {
      _purposes = backup.purposes;
      _settings = backup.settings.copyWith(onboardingDone: true);
    });
    _persistPurposes();
    _persistSettings();
    _notifications.syncAllReminders(_purposes);
  }

  void _resetAllData() {
    final oldPurposes = [..._purposes];
    for (final purpose in oldPurposes) {
      _notifications.cancelPurposeReminder(purpose);
    }
    setState(() {
      _purposes = [];
      _settings = _settings.copyWith(onboardingDone: true);
    });
    _persistPurposes();
    _persistSettings();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: _isLoading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _settings.pinEnabled && !_isUnlocked
              ? LockScreen(
                  pinCode: _settings.pinCode,
                  onUnlocked: _unlockApp,
                )
              : _settings.onboardingDone
              ? HomeScreen(
                  isLoading: false,
                  purposes: _purposes,
                  settings: _settings,
                  onSettingsChanged: _updateSettings,
                  onImportBackup: _importBackup,
                  onResetAllData: _resetAllData,
                  onAddPurpose: _addPurpose,
                  onUpdatePurpose: _updatePurpose,
                  onArchivePurpose: _archivePurpose,
                  onAddEntry: _addEntry,
                  onUpdateEntry: _updateEntry,
                  onDeleteEntry: _deleteEntry,
                  onDeletePurpose: _deletePurpose,
                  onUpdatePurposeReminder: _updatePurposeReminder,
                )
              : OnboardingScreen(
                  onGetStarted: _finishOnboarding,
                ),
    );
  }
}
