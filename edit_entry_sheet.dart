import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../models/savings_callbacks.dart';
import '../models/savings_entry.dart';
import '../models/savings_purpose.dart';
import 'premium_bottom_sheet_frame.dart';

Future<void> showEditEntrySheet({
  required BuildContext context,
  required SavingsPurpose purpose,
  required SavingsEntry entry,
  required UpdateEntryCallback onUpdateEntry,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => EditEntrySheet(
      purpose: purpose,
      entry: entry,
      onUpdateEntry: onUpdateEntry,
    ),
  );
}

class EditEntrySheet extends StatefulWidget {
  const EditEntrySheet({
    super.key,
    required this.purpose,
    required this.entry,
    required this.onUpdateEntry,
  });

  final SavingsPurpose purpose;
  final SavingsEntry entry;
  final UpdateEntryCallback onUpdateEntry;

  @override
  State<EditEntrySheet> createState() => _EditEntrySheetState();
}

class _EditEntrySheetState extends State<EditEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late DateTime _selectedDate;
  late SavingsEntryType _type;
  late SavingsSource _source;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.entry.amount.toStringAsFixed(widget.entry.amount % 1 == 0 ? 0 : 2),
    );
    _noteController = TextEditingController(text: widget.entry.note);
    _selectedDate = widget.entry.date;
    _type = widget.entry.type;
    _source = widget.entry.source;
  }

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
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final updated = SavingsEntry(
      id: widget.entry.id,
      amount: double.parse(_amountController.text.trim()),
      date: DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day),
      note: _noteController.text.trim(),
      type: _type,
      source: _source,
      cycleNumber: widget.entry.cycleNumber,
    );
    widget.onUpdateEntry(widget.purpose.id, widget.entry.id, updated);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.purpose.colorValue);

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
                  child: Icon(Icons.edit_outlined, color: color),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Edit transaction',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SegmentedButton<SavingsEntryType>(
              segments: const [
                ButtonSegment(value: SavingsEntryType.saving, icon: Icon(Icons.add), label: Text('Saving')),
                ButtonSegment(value: SavingsEntryType.withdrawal, icon: Icon(Icons.remove), label: Text('Withdraw')),
              ],
              selected: {_type},
              onSelectionChanged: (selection) => setState(() => _type = selection.first),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Amount', prefixText: '₹ '),
              validator: (value) {
                final amount = double.tryParse(value?.trim() ?? '');
                if (amount == null || amount <= 0) return 'Enter an amount greater than 0';
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<SavingsSource>(
              value: _source,
              decoration: const InputDecoration(labelText: 'Source'),
              items: SavingsSource.values
                  .map((source) => DropdownMenuItem(value: source, child: Text(source.label)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _source = value);
              },
            ),
            const SizedBox(height: 12),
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
              decoration: const InputDecoration(labelText: 'Note'),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check),
              label: const Text('Save Transaction'),
            ),
          ],
        ),
      ),
    );
  }
}
