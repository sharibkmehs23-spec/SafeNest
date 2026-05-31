import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/premium_scaffold.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({
    super.key,
    required this.pinCode,
    required this.onUnlocked,
  });

  final String pinCode;
  final VoidCallback onUnlocked;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _input = '';
  String? _error;

  void _press(String value) {
    if (_input.length >= 4) return;
    setState(() {
      _input += value;
      _error = null;
    });

    if (_input.length == 4) {
      Future.delayed(const Duration(milliseconds: 120), () {
        if (!mounted) return;
        if (_input == widget.pinCode) {
          widget.onUnlocked();
        } else {
          setState(() {
            _input = '';
            _error = 'Wrong PIN. Try again.';
          });
        }
      });
    }
  }

  void _backspace() {
    if (_input.isEmpty) return;
    setState(() => _input = _input.substring(0, _input.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    return PremiumScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(Icons.lock_outline, color: AppColors.primary, size: 42),
              ),
              const SizedBox(height: 24),
              Text('Enter PIN', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text(
                'Unlock ${AppConstants.appName}',
                style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  4,
                  (index) => Container(
                    width: 16,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index < _input.length ? AppColors.primary : Colors.grey.withOpacity(0.28),
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(_error!, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w800)),
              ],
              const Spacer(),
              _PinPad(onPress: _press, onBackspace: _backspace),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinPad extends StatelessWidget {
  const _PinPad({required this.onPress, required this.onBackspace});

  final ValueChanged<String> onPress;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'back'];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: keys.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.35,
      ),
      itemBuilder: (context, index) {
        final key = keys[index];
        if (key.isEmpty) return const SizedBox.shrink();
        final isBack = key == 'back';
        return FilledButton.tonal(
          onPressed: isBack ? onBackspace : () => onPress(key),
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          ),
          child: isBack
              ? const Icon(Icons.backspace_outlined)
              : Text(key, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        );
      },
    );
  }
}
