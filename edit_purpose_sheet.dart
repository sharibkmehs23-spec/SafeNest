import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/goal_icon_utils.dart';
import '../models/savings_callbacks.dart';
import '../models/savings_purpose.dart';

Future<void> showEditPurposeSheet({
  required BuildContext context,
  required SavingsPurpose purpose,
  required UpdatePurposeCallback onUpdatePurpose,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) => Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Edit purpose'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: EditPurposeSheet(purpose: purpose, onUpdatePurpose: onUpdatePurpose),
      ),
    ),
  );
}

class EditPurposeSheet extends StatefulWidget {
  const EditPurposeSheet({super.key, required this.purpose, required this.onUpdatePurpose});

  final SavingsPurpose purpose;
  final UpdatePurposeCallback onUpdatePurpose;

  @override
  State<EditPurposeSheet> createState() => _EditPurposeSheetState();
}

class _EditPurposeSheetState extends State<EditPurposeSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final TextEditingController _plannedController;
  late final TextEditingController _cycleDaysController;
  late final TextEditingController _totalCyclesController;
  late final TextEditingController _dueDayController;

  late int _selectedColorValue;
  late SavingsCategory _category;
  late SavingsPriority _priority;
  late GoalType _goalType;
  late CycleResetMode _cycleResetMode;
  late CycleScheduleType _scheduleType;
  late DateTime _scheduleStartDate;
  late GoalIcon _goalIcon;
  late PlannedFrequency _plannedFrequency;
  DateTime? _deadline;

  bool get _usesCycleSchedule => _goalType == GoalType.cyclic || _goalType == GoalType.limitedCycle;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.purpose.name);
    _targetController = TextEditingController(text: _amountText(widget.purpose.targetAmount));
    _plannedController = TextEditingController(text: _amountText(widget.purpose.plannedAmount));
    _cycleDaysController = TextEditingController(text: '${widget.purpose.cycleLengthDays}');
    _totalCyclesController = TextEditingController(text: widget.purpose.totalCycles > 0 ? '${widget.purpose.totalCycles}' : '12');
    _dueDayController = TextEditingController(text: '${widget.purpose.dueDayOfMonth}');
    _selectedColorValue = widget.purpose.colorValue;
    _category = widget.purpose.category;
    _priority = widget.purpose.priority;
    _goalType = widget.purpose.goalType;
    _goalIcon = widget.purpose.goalIcon;
    _plannedFrequency = widget.purpose.plannedFrequency;
    _cycleResetMode = widget.purpose.cycleResetMode;
    _scheduleType = widget.purpose.scheduleType;
    _scheduleStartDate = widget.purpose.scheduleStartDate;
    _deadline = widget.purpose.deadline;
  }

  String _amountText(double amount) => amount == 0 ? '' : amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2);

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _plannedController.dispose();
    _cycleDaysController.dispose();
    _totalCyclesController.dispose();
    _dueDayController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now.add(const Duration(days: 30)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _pickScheduleStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _scheduleStartDate,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) {
      setState(() {
        _scheduleStartDate = DateTime(picked.year, picked.month, picked.day);
        _dueDayController.text = '${picked.day}';
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onUpdatePurpose(
      purposeId: widget.purpose.id,
      name: _nameController.text.trim(),
      targetAmount: double.tryParse(_targetController.text.trim()) ?? 0,
      colorValue: _selectedColorValue,
      category: _category,
      priority: _priority,
      deadline: _usesCycleSchedule ? null : _deadline,
      goalType: _goalType,
      goalIcon: _goalIcon,
      plannedAmount: double.tryParse(_plannedController.text.trim()) ?? 0,
      plannedFrequency: _plannedFrequency,
      cycleLengthDays: int.tryParse(_cycleDaysController.text.trim()) ?? 30,
      totalCycles: _goalType == GoalType.limitedCycle ? (int.tryParse(_totalCyclesController.text.trim()) ?? 12) : 0,
      cycleResetMode: _goalType == GoalType.limitedCycle ? CycleResetMode.whenTargetReached : _cycleResetMode,
      scheduleType: _usesCycleSchedule ? _scheduleType : CycleScheduleType.daysBased,
      scheduleStartDate: _scheduleStartDate,
      dueDayOfMonth: int.tryParse(_dueDayController.text.trim()) ?? _scheduleStartDate.day,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('Basic details'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Purpose name'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Enter a purpose name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _targetController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Target amount', prefixText: '₹ '),
              ),
              const SizedBox(height: 22),
              const _SectionTitle('Goal setup'),
              const SizedBox(height: 10),
              _dropdown<GoalType>('Goal type', _goalType, GoalType.values, (value) => setState(() => _goalType = value)),
              const SizedBox(height: 12),
              _dropdown<GoalIcon>('Icon', _goalIcon, GoalIcon.values, (value) => setState(() => _goalIcon = value)),
              const SizedBox(height: 12),
              _dropdown<SavingsCategory>('Category', _category, SavingsCategory.values, (value) => setState(() => _category = value)),
              const SizedBox(height: 12),
              _dropdown<SavingsPriority>('Priority', _priority, SavingsPriority.values, (value) => setState(() => _priority = value)),
              const SizedBox(height: 22),
              const _SectionTitle('Schedule'),
              const SizedBox(height: 10),
              if (_usesCycleSchedule) ...[
                _dropdown<CycleScheduleType>('Schedule type', _scheduleType, CycleScheduleType.values, (value) => setState(() => _scheduleType = value)),
                const SizedBox(height: 12),
                _DateSelector(label: 'Start date', date: _scheduleStartDate, onTap: _pickScheduleStartDate),
                const SizedBox(height: 12),
                if (_scheduleType == CycleScheduleType.daysBased)
                  TextFormField(controller: _cycleDaysController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Cycle length in days'))
                else
                  TextFormField(controller: _dueDayController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Due day of month')),
                if (_goalType == GoalType.limitedCycle) ...[
                  const SizedBox(height: 12),
                  TextFormField(controller: _totalCyclesController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total EMI/payments')),
                ],
                if (_goalType == GoalType.cyclic) ...[
                  const SizedBox(height: 12),
                  _dropdown<CycleResetMode>('Cycle reset', _cycleResetMode, CycleResetMode.values, (value) => setState(() => _cycleResetMode = value)),
                ],
              ] else
                _DateSelector(label: _goalType == GoalType.fund ? 'Review date (optional)' : 'Deadline (optional)', date: _deadline, onTap: _pickDeadline),
              const SizedBox(height: 22),
              const _SectionTitle('Plan'),
              const SizedBox(height: 10),
              TextFormField(controller: _plannedController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Planned saving', prefixText: '₹ ')),
              const SizedBox(height: 12),
              _dropdown<PlannedFrequency>('Plan frequency', _plannedFrequency, PlannedFrequency.values, (value) => setState(() => _plannedFrequency = value)),
              const SizedBox(height: 22),
              const _SectionTitle('Style'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: AppConstants.purposeColorValues.map((value) {
                  final color = Color(value);
                  final selected = value == _selectedColorValue;
                  return InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: () => setState(() => _selectedColorValue = value),
                    child: Container(width: 42, height: 42, decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: selected ? AppColors.ink : Colors.white, width: selected ? 3 : 2)), child: selected ? const Icon(Icons.check, color: Colors.white) : null),
                  );
                }).toList(),
              ),
              const SizedBox(height: 26),
              FilledButton.icon(onPressed: _submit, icon: const Icon(Icons.check), label: const Text('Save Changes')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dropdown<T>(String label, T value, List<T> values, ValueChanged<T> onChanged) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: values.map((item) => DropdownMenuItem<T>(value: item, child: Text(_labelFor(item), overflow: TextOverflow.ellipsis))).toList(),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }

  String _labelFor(dynamic item) {
    if (item is GoalType) return item.label;
    if (item is GoalIcon) return item.label;
    if (item is SavingsCategory) return item.label;
    if (item is SavingsPriority) return item.label;
    if (item is CycleScheduleType) return item.label;
    if (item is CycleResetMode) return item.label;
    if (item is PlannedFrequency) return item.label;
    return item.toString();
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16));
}

class _DateSelector extends StatelessWidget {
  const _DateSelector({required this.label, required this.date, required this.onTap});
  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.event_outlined)),
        child: Text(date == null ? 'No date selected' : formatDate(date!)),
      ),
    );
  }
}
