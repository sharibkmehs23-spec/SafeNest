import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../features/savings/models/savings_purpose.dart';

class AppSettingsData {
  const AppSettingsData({
    required this.hideBalances,
    required this.darkMode,
    required this.onboardingDone,
    this.pinEnabled = false,
    this.pinCode = '',
    this.autoLockEnabled = true,
  });

  final bool hideBalances;
  final bool darkMode;
  final bool onboardingDone;
  final bool pinEnabled;
  final String pinCode;
  final bool autoLockEnabled;

  AppSettingsData copyWith({
    bool? hideBalances,
    bool? darkMode,
    bool? onboardingDone,
    bool? pinEnabled,
    String? pinCode,
    bool? autoLockEnabled,
  }) {
    return AppSettingsData(
      hideBalances: hideBalances ?? this.hideBalances,
      darkMode: darkMode ?? this.darkMode,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      pinCode: pinCode ?? this.pinCode,
      autoLockEnabled: autoLockEnabled ?? this.autoLockEnabled,
    );
  }
}

class BackupBundle {
  BackupBundle({required this.purposes, required this.settings});

  final List<SavingsPurpose> purposes;
  final AppSettingsData settings;
}

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  static const _hideBalancesKey = 'settings_hide_balances_v1';
  static const _darkModeKey = 'settings_dark_mode_v1';
  static const _onboardingDoneKey = 'settings_onboarding_done_v1';
  static const _pinEnabledKey = 'settings_pin_enabled_v1';
  static const _pinCodeKey = 'settings_pin_code_v1';
  static const _autoLockEnabledKey = 'settings_auto_lock_enabled_v1';

  Future<List<SavingsPurpose>> loadPurposes() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(AppConstants.storageKey);

    if (saved == null || saved.trim().isEmpty) return [];

    try {
      final decoded = jsonDecode(saved) as List<dynamic>;
      return decoded
          .map((item) => SavingsPurpose.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> savePurposes(List<SavingsPurpose> purposes) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      purposes.map((purpose) => purpose.toJson()).toList(),
    );
    await prefs.setString(AppConstants.storageKey, encoded);
  }

  Future<AppSettingsData> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettingsData(
      hideBalances: prefs.getBool(_hideBalancesKey) ?? false,
      darkMode: prefs.getBool(_darkModeKey) ?? false,
      onboardingDone: prefs.getBool(_onboardingDoneKey) ?? false,
      pinEnabled: prefs.getBool(_pinEnabledKey) ?? false,
      pinCode: prefs.getString(_pinCodeKey) ?? '',
      autoLockEnabled: prefs.getBool(_autoLockEnabledKey) ?? true,
    );
  }

  Future<void> saveSettings(AppSettingsData settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hideBalancesKey, settings.hideBalances);
    await prefs.setBool(_darkModeKey, settings.darkMode);
    await prefs.setBool(_onboardingDoneKey, settings.onboardingDone);
    await prefs.setBool(_pinEnabledKey, settings.pinEnabled);
    await prefs.setString(_pinCodeKey, settings.pinCode);
    await prefs.setBool(_autoLockEnabledKey, settings.autoLockEnabled);
  }

  String createBackupJson({
    required List<SavingsPurpose> purposes,
    required AppSettingsData settings,
  }) {
    final data = {
      'version': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': {
        'hideBalances': settings.hideBalances,
        'darkMode': settings.darkMode,
        'onboardingDone': settings.onboardingDone,
        'pinEnabled': settings.pinEnabled,
        'pinCode': settings.pinCode,
        'autoLockEnabled': settings.autoLockEnabled,
      },
      'purposes': purposes.map((purpose) => purpose.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  String createCsvReport(List<SavingsPurpose> purposes) {
    final buffer = StringBuffer();
    buffer.writeln('Date,Goal,Type,Amount,Source,Category,Cycle,Note');
    for (final purpose in purposes) {
      for (final entry in purpose.entries) {
        final safeNote = entry.note.replaceAll(',', ' ');
        buffer.writeln([
          entry.date.toIso8601String().split('T').first,
          purpose.name.replaceAll(',', ' '),
          entry.type.label,
          entry.signedAmount.toStringAsFixed(2),
          entry.source.label,
          purpose.category.label,
          entry.cycleNumber,
          safeNote,
        ].join(','));
      }
    }
    return buffer.toString();
  }

  BackupBundle parseBackupJson(String rawJson) {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final purposeList = decoded['purposes'] as List<dynamic>?;
    if (purposeList == null) {
      throw const FormatException('Backup does not contain purposes.');
    }

    final settingsJson = decoded['settings'] as Map<String, dynamic>? ?? {};
    final settings = AppSettingsData(
      hideBalances: settingsJson['hideBalances'] as bool? ?? false,
      darkMode: settingsJson['darkMode'] as bool? ?? false,
      onboardingDone: settingsJson['onboardingDone'] as bool? ?? true,
      pinEnabled: settingsJson['pinEnabled'] as bool? ?? false,
      pinCode: settingsJson['pinCode'] as String? ?? '',
      autoLockEnabled: settingsJson['autoLockEnabled'] as bool? ?? true,
    );

    final purposes = purposeList
        .map((item) => SavingsPurpose.fromJson(item as Map<String, dynamic>))
        .toList();

    return BackupBundle(purposes: purposes, settings: settings);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.storageKey);
    await prefs.remove(_hideBalancesKey);
    await prefs.remove(_darkModeKey);
    await prefs.remove(_onboardingDoneKey);
    await prefs.remove(_pinEnabledKey);
    await prefs.remove(_pinCodeKey);
    await prefs.remove(_autoLockEnabledKey);
  }
}
