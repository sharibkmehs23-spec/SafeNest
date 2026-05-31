import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/services/storage_service.dart';
import '../models/savings_purpose.dart';
import '../widgets/glass_card.dart';
import '../widgets/pin_setup_sheet.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({
    super.key,
    required this.purposes,
    required this.settings,
    required this.onSettingsChanged,
    required this.onImportBackup,
    required this.onResetAllData,
  });

  final List<SavingsPurpose> purposes;
  final AppSettingsData settings;
  final ValueChanged<AppSettingsData> onSettingsChanged;
  final ValueChanged<BackupBundle> onImportBackup;
  final VoidCallback onResetAllData;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Text('Menu', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text(
          'Settings, privacy, backup and future premium controls.',
          style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 18),
        const GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppConstants.appName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              SizedBox(height: 6),
              Text(
                AppConstants.appTagline,
                style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 6),
              Text(
                'Balanced personal savings planner with local storage, PIN lock, cyclic goals and reminders.',
                style: TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SwitchTile(
          icon: Icons.visibility_off_outlined,
          title: 'Hide balances',
          subtitle: 'Show ₹•••• instead of actual amounts',
          value: settings.hideBalances,
          onChanged: (value) => onSettingsChanged(settings.copyWith(hideBalances: value)),
        ),
        _SwitchTile(
          icon: Icons.dark_mode_outlined,
          title: 'Dark mode',
          subtitle: 'Use premium dark theme',
          value: settings.darkMode,
          onChanged: (value) => onSettingsChanged(settings.copyWith(darkMode: value)),
        ),
        _MenuTile(
          icon: Icons.pin_outlined,
          title: settings.pinEnabled ? 'Change PIN' : 'Enable PIN lock',
          subtitle: settings.pinEnabled ? 'Update your 4-digit app PIN' : 'Protect app with a 4-digit PIN',
          onTap: () => showPinSetupSheet(
            context: context,
            onPinSet: (pin) => onSettingsChanged(
              settings.copyWith(pinEnabled: true, pinCode: pin, autoLockEnabled: true),
            ),
          ),
        ),
        if (settings.pinEnabled)
          _SwitchTile(
            icon: Icons.lock_clock_outlined,
            title: 'Auto-lock app',
            subtitle: 'Lock when app goes to background',
            value: settings.autoLockEnabled,
            onChanged: (value) => onSettingsChanged(settings.copyWith(autoLockEnabled: value)),
          ),
        if (settings.pinEnabled)
          _MenuTile(
            icon: Icons.lock_open_outlined,
            title: 'Disable PIN lock',
            subtitle: 'Remove PIN protection from this device',
            onTap: () => _confirmDisablePin(context),
          ),
        _MenuTile(
          icon: Icons.file_download_outlined,
          title: 'Export backup',
          subtitle: 'Copy JSON backup to clipboard',
          onTap: () => _exportBackup(context),
        ),
        _MenuTile(
          icon: Icons.table_chart_outlined,
          title: 'Export CSV report',
          subtitle: 'Copy transactions report for Excel/Sheets',
          onTap: () => _exportCsv(context),
        ),
        _MenuTile(
          icon: Icons.file_upload_outlined,
          title: 'Import backup',
          subtitle: 'Paste JSON backup to restore data',
          onTap: () => _showImportDialog(context),
        ),
        _MenuTile(
          icon: Icons.delete_forever_outlined,
          title: 'Reset all data',
          subtitle: 'Delete local goals, entries and settings',
          onTap: () => _confirmReset(context),
        ),
        _MenuTile(
          icon: Icons.currency_rupee_rounded,
          title: 'Currency',
          subtitle: 'Indian Rupee ₹',
          onTap: () => _showInfo(
            context,
            'Currency',
            'Currency is currently fixed to Indian Rupees. Multi-currency support can be added later.',
          ),
        ),
        _MenuTile(
          icon: Icons.notifications_active_outlined,
          title: 'Notification settings',
          subtitle: 'Daily, weekly and monthly reminders per goal',
          onTap: () => _showInfo(
            context,
            'Notifications',
            'Open any goal and tap Edit on the reminder card to change when notifications are sent.',
          ),
        ),
        _MenuTile(
          icon: Icons.fingerprint_outlined,
          title: 'Biometric unlock',
          subtitle: 'Coming later: fingerprint / face unlock',
          onTap: () => _showInfo(
            context,
            'Coming soon',
            'PIN lock is available now. Fingerprint or face unlock can be added later with native setup.',
          ),
        ),
        _MenuTile(
          icon: Icons.info_outline,
          title: 'About',
          subtitle: 'Timezone: ${AppConstants.localTimeZone}',
          onTap: () => _showInfo(
            context,
            'About',
            '${AppConstants.appName} helps you record purpose-wise savings, cyclic goals, reminders and reports while keeping your plan private.',
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDisablePin(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disable PIN lock?'),
        content: const Text('Your app will open without asking for a PIN.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton.tonal(onPressed: () => Navigator.pop(context, true), child: const Text('Disable')),
        ],
      ),
    );
    if (confirm == true) {
      onSettingsChanged(settings.copyWith(pinEnabled: false, pinCode: ''));
    }
  }

  Future<void> _exportBackup(BuildContext context) async {
    final backup = StorageService.instance.createBackupJson(
      purposes: purposes,
      settings: settings,
    );
    await Clipboard.setData(ClipboardData(text: backup));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup copied to clipboard')),
      );
    }
  }

  Future<void> _exportCsv(BuildContext context) async {
    final csv = StorageService.instance.createCsvReport(purposes);
    await Clipboard.setData(ClipboardData(text: csv));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('CSV report copied to clipboard')),
      );
    }
  }

  Future<void> _showImportDialog(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import backup'),
        content: TextField(
          controller: controller,
          minLines: 5,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: 'Paste backup JSON here',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (result == null || result.trim().isEmpty) return;

    try {
      final bundle = StorageService.instance.parseBackupJson(result.trim());
      onImportBackup(bundle);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup imported successfully')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        _showInfo(context, 'Import failed', 'Invalid backup JSON. Please check and try again.');
      }
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all data?'),
        content: const Text('This will delete all goals and entries from this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton.tonal(onPressed: () => Navigator.pop(context, true), child: const Text('Reset')),
        ],
      ),
    );

    if (confirm == true) {
      onResetAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All data reset')),
        );
      }
    }
  }

  static void _showInfo(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        borderRadius: 22,
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Icon(icon, color: AppColors.primary),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          subtitle: Text(subtitle, style: const TextStyle(color: AppColors.muted)),
          value: value,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        borderRadius: 22,
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
