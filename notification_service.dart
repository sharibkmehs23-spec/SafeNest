import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../core/constants/app_constants.dart';
import '../../features/savings/models/savings_purpose.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(AppConstants.localTimeZone));

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(settings);

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _isInitialized = true;
  }

  Future<void> syncPurposeReminder(SavingsPurpose purpose) async {
    await init();

    if (purpose.isCompleted ||
        purpose.isArchived ||
        !purpose.reminderEnabled ||
        purpose.reminderFrequency == ReminderFrequency.none) {
      await cancelPurposeReminder(purpose);
      return;
    }

    await _notifications.zonedSchedule(
      purpose.notificationId,
      '${purpose.reminderFrequency.label} savings reminder',
      _reminderBody(purpose),
      _nextReminderTime(purpose),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'savings_reminders',
          'Savings reminders',
          channelDescription: 'Reminders to record daily, weekly, or monthly savings.',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: _matchComponents(purpose.reminderFrequency),
    );
  }

  Future<void> syncAllReminders(List<SavingsPurpose> purposes) async {
    for (final purpose in purposes) {
      await syncPurposeReminder(purpose);
    }
  }

  Future<void> cancelPurposeReminder(SavingsPurpose purpose) async {
    await init();
    await _notifications.cancel(purpose.notificationId);
  }

  Future<void> showGoalReached(SavingsPurpose purpose) async {
    await init();

    await _notifications.show(
      purpose.notificationId + 100000,
      'Savings target reached 🎉',
      'You reached your target for ${purpose.name}. Great job!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'savings_milestones',
          'Savings milestones',
          channelDescription: 'Notifications when a savings target is reached.',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  DateTimeComponents _matchComponents(ReminderFrequency frequency) {
    return switch (frequency) {
      ReminderFrequency.daily => DateTimeComponents.time,
      ReminderFrequency.weekly => DateTimeComponents.dayOfWeekAndTime,
      ReminderFrequency.monthly => DateTimeComponents.dayOfMonthAndTime,
      ReminderFrequency.none => DateTimeComponents.time,
    };
  }

  String _reminderBody(SavingsPurpose purpose) {
    if (purpose.requiredDailySaving > 0) {
      return 'Save around ₹${purpose.requiredDailySaving.toStringAsFixed(0)} to stay on track for ${purpose.name}.';
    }
    return 'Remember to save for ${purpose.name}.';
  }

  tz.TZDateTime _nextReminderTime(SavingsPurpose purpose) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      purpose.reminderHour,
      purpose.reminderMinute,
    );

    if (purpose.reminderFrequency == ReminderFrequency.weekly) {
      while (scheduled.weekday != now.weekday || !scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      return scheduled;
    }

    if (purpose.reminderFrequency == ReminderFrequency.monthly) {
      final day = now.day.clamp(1, 28).toInt();
      scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        day,
        purpose.reminderHour,
        purpose.reminderMinute,
      );
      if (!scheduled.isAfter(now)) {
        scheduled = tz.TZDateTime(
          tz.local,
          now.month == 12 ? now.year + 1 : now.year,
          now.month == 12 ? 1 : now.month + 1,
          day,
          purpose.reminderHour,
          purpose.reminderMinute,
        );
      }
      return scheduled;
    }

    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    return scheduled;
  }
}
