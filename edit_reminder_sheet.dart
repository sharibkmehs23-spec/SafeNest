import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../models/savings_callbacks.dart';
import '../models/savings_purpose.dart';
import 'premium_bottom_sheet_frame.dart';

Future<void> showReminderSheet({
  required BuildContext context,
  required SavingsPurpose purpose,
  required UpdateReminderCallback onUpdatePurposeReminder,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => EditReminderSheet(
      purpose: purpose,
      onUpdatePurposeReminder: onUpdatePurposeReminder,
    ),
  );
}

class EditReminderSheet extends StatefulWidget {
  const EditReminderSheet({
    super.key,
    required this.purpose,
    required this.onUpdatePurposeReminder,
  });

  final SavingsPurpose purpose;
  final UpdateReminderCallback onUpdatePurposeReminder;

  @override
  State<EditReminderSheet> createState() => _EditReminderSheetState();
}

class _EditReminderSheetState extends State<EditReminderSheet> {
  late bool _enabled;
  late TimeOfDay _time;
  late ReminderFrequency _frequency;

  @override
  void initState() {
    super.initState();
    _enabled = widget.purpose.reminderEnabled;
    _time = TimeOfDay(
      hour: widget.purpose.reminderHour,
      minute: widget.purpose.reminderMinute,
    );
    _frequency = widget.purpose.reminderFrequency == ReminderFrequency.none
        ? ReminderFrequency.daily
        : widget.purpose.reminderFrequency;
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) {
      setState(() {
        _time = picked;
        _enabled = true;
      });
    }
  }

  void _submit() {
    widget.onUpdatePurposeReminder(
      purposeId: widget.purpose.id,
      enabled: _enabled,
      hour: _time.hour,
      minute: _time.minute,
      frequency: _enabled ? _frequency : ReminderFrequency.none,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.purpose.colorValue);

    return PremiumBottomSheetFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(Icons.notifications_active_outlined, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Reminder notification',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.7,
                      ),
                    ),
                    Text(widget.purpose.name, style: const TextStyle(color: AppColors.muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              color: AppColors.mint.withOpacity(0.75),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white),
            ),
            child: SwitchListTile(
              value: _enabled,
              onChanged: (value) => setState(() => _enabled = value),
              title: const Text(
                'Enable reminder',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              subtitle: Text(
                _enabled
                    ? '${_frequency.label} at ${formatReminderTime(_time.hour, _time.minute)}'
                    : 'No notification will be sent',
              ),
            ),
          ),
          if (_enabled) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<ReminderFrequency>(
              value: _frequency,
              decoration: const InputDecoration(labelText: 'When to notify'),
              items: ReminderFrequency.values
                  .where((frequency) => frequency != ReminderFrequency.none)
                  .map(
                    (frequency) => DropdownMenuItem(
                      value: frequency,
                      child: Text(frequency.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _frequency = value);
              },
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.schedule_outlined),
              label: Text('Choose time: ${formatReminderTime(_time.hour, _time.minute)}'),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.notifications_active_outlined),
            label: const Text('Save Reminder'),
          ),
        ],
      ),
    );
  }
}
