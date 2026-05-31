import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import 'premium_bottom_sheet_frame.dart';

Future<void> showPinSetupSheet({
  required BuildContext context,
  required void Function(String pin) onPinSet,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => PinSetupSheet(onPinSet: onPinSet),
  );
}

class PinSetupSheet extends StatefulWidget {
  const PinSetupSheet({super.key, required this.onPinSet});

  final void Function(String pin) onPinSet;

  @override
  State<PinSetupSheet> createState() => _PinSetupSheetState();
}

class _PinSetupSheetState extends State<PinSetupSheet> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _save() {
    final pin = _pinController.text.trim();
    final confirm = _confirmController.text.trim();
    if (pin.length != 4 || int.tryParse(pin) == null) {
      setState(() => _error = 'PIN must be exactly 4 digits.');
      return;
    }
    if (pin != confirm) {
      setState(() => _error = 'PIN and confirmation do not match.');
      return;
    }
    widget.onPinSet(pin);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PremiumBottomSheetFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Set app PIN', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text(
            'Use a 4-digit PIN to protect your savings data.',
            style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _pinController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New PIN', counterText: ''),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirmController,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Confirm PIN', counterText: ''),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w800)),
          ],
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.lock_outline),
            label: const Text('Save PIN'),
          ),
        ],
      ),
    );
  }
}
