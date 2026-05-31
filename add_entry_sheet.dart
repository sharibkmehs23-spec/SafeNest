import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../models/savings_callbacks.dart';
import '../models/savings_entry.dart';
import '../models/savings_purpose.dart';
import 'premium_bottom_sheet_frame.dart';

Future<void> showAddEntrySheet({
  required BuildContext context,
  required SavingsPurpose purpose,
  required AddEntryCallback onAddEntry,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => AddEntrySheet(
      purpose: purpose,
      onAddEntry: onAddEntry,
    ),
  );
}

class AddEntrySheet extends StatefulWidget {
  const AddEntrySheet({
    super.key,
    required this.purpose,
    required this.onAddEntry,
  });

  final SavingsPurpose purpose;
  final AddEntryCallback onAddEntry;

  @override
  State<AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<AddEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  SavingsEntryType _type = SavingsEntryType.saving;
  SavingsSource _source = SavingsSource.other;

  static const _quickAmounts = [50, 100, 250, 500, 1000, 2000];

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(DateTime.now().year - 10),
      lastDate: DateTime(DateTime.now().year + 1),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _setQuickAmount(int amount) {
    setState(() => _amountController.text = amount.toString());
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final entry = SavingsEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      amount: double.parse(_amountController.text.trim()),
      date: DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day),
      note: _noteController.text.trim(),
      type: _type,
      source: _source,
      cycleNumber: widget.purpose.currentCycleNumber,
    );

    widget.onAddEntry(widget.purpose.id, entry);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.purpose.colorValue);
    final isWithdrawal = _type == SavingsEntryType.withdrawal;

    return PremiumBottomSheetFrame(
      child: Form(
        key: _formKey,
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
                  child: Icon(
                    isWithdrawal ? Icons.remove_circle_outline : Icons.savings_outlined,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isWithdrawal ? 'Record withdrawal' : 'Record saving',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.7,
                        ),
                      ),
                      Text(
                        widget.purpose.isRecurring
                            ? '${widget.purpose.name} • ${widget.purpose.isLimitedCycle ? 'Payment' : 'Cycle'} ${widget.purpose.currentCycleNumber}'
                            : widget.purpose.name,
                        style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SegmentedButton<SavingsEntryType>(
              segments: const [
                ButtonSegment(
                  value: SavingsEntryType.saving,
                  icon: Icon(Icons.add),
                  label: Text('Saving'),
                ),
                ButtonSegment(
                  value: SavingsEntryType.withdrawal,
                  icon: Icon(Icons.remove),
                  label: Text('Withdraw'),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (selection) => setState(() => _type = selection.first),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amountController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isWithdrawal ? 'Amount withdrawn' : 'Amount saved',
                prefixText: '₹ ',
                helperText: isWithdrawal
                    ? 'Available: ${formatMoney(widget.purpose.totalSaved)}'
                    : widget.purpose.requiredDailySaving > 0
                        ? 'Suggested: ${formatMoney(widget.purpose.requiredDailySaving)}/day'
                        : null,
              ),
              validator: (value) {
                final amount = double.tryParse(value?.trim() ?? '');
                if (amount == null || amount <= 0) {
                  return 'Enter an amount greater than 0';
                }
                if (_type == SavingsEntryType.withdrawal &&
                    amount > widget.purpose.totalSaved) {
                  return 'Withdrawal is higher than current saved amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            const Text('Quick amount', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickAmounts.map((amount) {
                final selected = _amountController.text == amount.toString();
                return ChoiceChip(
                  label: Text('₹$amount'),
                  selected: selected,
                  onSelected: (_) => _setQuickAmount(amount),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            const Text('Source', style: TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SavingsSource.values.map((source) {
                return ChoiceChip(
                  label: Text(source.label),
                  selected: _source == source,
                  avatar: Icon(_sourceIcon(source), size: 18),
                  onSelected: (_) => setState(() => _source = source),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date',
                  suffixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(formatDate(_selectedDate)),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Note (optional)',
                hintText: isWithdrawal
                    ? 'Example: Used for service or purchase'
                    : 'Example: Skipped coffee, salary saving, gift money',
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _submit,
              icon: Icon(isWithdrawal ? Icons.remove_circle_outline : Icons.savings_outlined),
              label: Text(isWithdrawal ? 'Save Withdrawal' : 'Save Entry'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _sourceIcon(SavingsSource source) {
    return switch (source) {
      SavingsSource.cash => Icons.payments_outlined,
      SavingsSource.bank => Icons.account_balance_outlined,
      SavingsSource.upi => Icons.qr_code_2_outlined,
      SavingsSource.salary => Icons.work_outline,
      SavingsSource.gift => Icons.card_giftcard_outlined,
      SavingsSource.other => Icons.more_horiz,
    };
  }
}
