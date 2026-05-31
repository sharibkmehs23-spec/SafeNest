import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/goal_icon_utils.dart';
import '../models/savings_callbacks.dart';
import '../models/savings_purpose.dart';

Future<void> showAddPurposeSheet(
  BuildContext context,
  AddPurposeCallback onAddPurpose,
) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (context) => Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('New purpose'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: AddPurposeSheet(onAddPurpose: onAddPurpose),
      ),
    ),
  );
}

class AddPurposeSheet extends StatefulWidget {
  const AddPurposeSheet({super.key, required this.onAddPurpose});

  final AddPurposeCallback onAddPurpose;

  @override
  State<AddPurposeSheet> createState() => _AddPurposeSheetState();
}

class _AddPurposeSheetState extends State<AddPurposeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  final _plannedController = TextEditingController();
  final _cycleDaysController = TextEditingController(text: '30');
  final _totalCyclesController = TextEditingController(text: '12');
  final _dueDayController = TextEditingController(text: '${DateTime.now().day}');

  int _selectedColorValue = AppConstants.purposeColorValues.first;
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  DateTime? _deadline;
  SavingsCategory _category = SavingsCategory.other;
  SavingsPriority _priority = SavingsPriority.medium;
  ReminderFrequency _frequency = ReminderFrequency.daily;
  GoalType _goalType = GoalType.oneTime;
  CycleResetMode _cycleResetMode = CycleResetMode.whenCycleEnds;
  CycleScheduleType _scheduleType = CycleScheduleType.daysBased;
  DateTime _scheduleStartDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  GoalIcon _goalIcon = GoalIcon.flag;
  PlannedFrequency _plannedFrequency = PlannedFrequency.none;

  bool get _usesCycleSchedule => _goalType == GoalType.cyclic || _goalType == GoalType.limitedCycle;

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

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(context: context, initialTime: _reminderTime);
    if (picked != null) {
      setState(() {
        _reminderTime = picked;
        _reminderEnabled = true;
      });
    }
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

  void _applyTemplate(_GoalTemplate template) {
    setState(() {
      _nameController.text = template.name;
      _category = template.category;
      _priority = template.priority;
      _goalType = template.goalType;
      _goalIcon = template.icon;
      _plannedFrequency = template.plannedFrequency;
      _cycleDaysController.text = '${template.cycleLengthDays}';
      _totalCyclesController.text = template.totalCycles > 0 ? '${template.totalCycles}' : '12';
      _cycleResetMode = template.cycleResetMode;
      _scheduleType = template.scheduleType;
      _dueDayController.text = template.dueDayOfMonth > 0 ? '${template.dueDayOfMonth}' : '${_scheduleStartDate.day}';
      if (template.targetAmount > 0) _targetController.text = template.targetAmount.toStringAsFixed(0);
      if (template.plannedAmount > 0) _plannedController.text = template.plannedAmount.toStringAsFixed(0);
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onAddPurpose(
      name: _nameController.text.trim(),
      targetAmount: double.tryParse(_targetController.text.trim()) ?? 0,
      colorValue: _selectedColorValue,
      reminderEnabled: _reminderEnabled,
      reminderHour: _reminderTime.hour,
      reminderMinute: _reminderTime.minute,
      category: _category,
      priority: _priority,
      reminderFrequency: _reminderEnabled ? _frequency : ReminderFrequency.none,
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
              const _FormIntro(
                title: 'Create saving purpose',
                subtitle: 'Create one-time, repeating, EMI, fund or habit goals with smart schedules.',
              ),
              const SizedBox(height: 18),
              const _SectionTitle('Quick templates'),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    final template = _goalTemplates[index];
                    return ActionChip(
                      avatar: Icon(iconForGoal(template.icon), size: 18),
                      label: Text(template.name),
                      onPressed: () => _applyTemplate(template),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemCount: _goalTemplates.length,
                ),
              ),
              const SizedBox(height: 22),
              const _SectionTitle('Basic details'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Purpose name', hintText: 'Cycle service, Trip, Phone EMI'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Enter a purpose name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _targetController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: _goalType == GoalType.habit ? 'Daily habit target (optional)' : 'Target amount',
                  prefixText: '₹ ',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final amount = double.tryParse(value.trim());
                  if (amount == null || amount < 0) return 'Enter a valid amount';
                  return null;
                },
              ),
              const SizedBox(height: 22),
              const _SectionTitle('Goal setup'),
              const SizedBox(height: 10),
              _dropdown<GoalType>('Goal type', _goalType, GoalType.values, (value) {
                setState(() {
                  _goalType = value;
                  if (_goalType == GoalType.limitedCycle) {
                    _scheduleType = CycleScheduleType.monthly;
                    _cycleResetMode = CycleResetMode.whenTargetReached;
                    if (_dueDayController.text.trim().isEmpty) _dueDayController.text = '5';
                  }
                });
              }),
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
                  TextFormField(
                    controller: _cycleDaysController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Cycle length in days', hintText: '20 or 30'),
                    validator: (value) {
                      if (!_usesCycleSchedule || _scheduleType != CycleScheduleType.daysBased) return null;
                      final days = int.tryParse(value?.trim() ?? '');
                      if (days == null || days <= 0) return 'Enter valid days';
                      return null;
                    },
                  )
                else
                  TextFormField(
                    controller: _dueDayController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Due day of month', hintText: '5'),
                    validator: (value) {
                      if (_scheduleType != CycleScheduleType.monthly) return null;
                      final day = int.tryParse(value?.trim() ?? '');
                      if (day == null || day < 1 || day > 31) return 'Enter day 1-31';
                      return null;
                    },
                  ),
                if (_goalType == GoalType.limitedCycle) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _totalCyclesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Total EMI/payments', hintText: '6, 12, 24'),
                    validator: (value) {
                      if (_goalType != GoalType.limitedCycle) return null;
                      final cycles = int.tryParse(value?.trim() ?? '');
                      if (cycles == null || cycles <= 0) return 'Enter valid total cycles';
                      return null;
                    },
                  ),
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
              TextFormField(
                controller: _plannedController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Planned saving', prefixText: '₹ '),
              ),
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
                  final isSelected = value == _selectedColorValue;
                  return InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: () => setState(() => _selectedColorValue = value),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: isSelected ? AppColors.ink : Colors.white, width: isSelected ? 3 : 2),
                      ),
                      child: isSelected ? const Icon(Icons.check, color: Colors.white) : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              const _SectionTitle('Reminder'),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(color: AppColors.mint.withOpacity(0.75), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white)),
                child: Column(
                  children: [
                    SwitchListTile(
                      value: _reminderEnabled,
                      onChanged: (value) => setState(() => _reminderEnabled = value),
                      title: const Text('Notification reminder', style: TextStyle(fontWeight: FontWeight.w900)),
                      subtitle: Text(_reminderEnabled ? '${_frequency.label} at ${formatReminderTime(_reminderTime.hour, _reminderTime.minute)}' : 'Off'),
                    ),
                    if (_reminderEnabled)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          children: [
                            _dropdown<ReminderFrequency>('When to notify', _frequency, ReminderFrequency.values.where((f) => f != ReminderFrequency.none).toList(), (value) => setState(() => _frequency = value)),
                            const SizedBox(height: 10),
                            SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: _pickReminderTime, icon: const Icon(Icons.schedule_outlined), label: Text('Choose time: ${formatReminderTime(_reminderTime.hour, _reminderTime.minute)}'))),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              FilledButton.icon(onPressed: _submit, icon: const Icon(Icons.check), label: const Text('Create Purpose')),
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
    if (item is ReminderFrequency) return item.label;
    return item.toString();
  }
}

class _FormIntro extends StatelessWidget {
  const _FormIntro({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      Text(subtitle, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
    ]);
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

class _GoalTemplate {
  const _GoalTemplate({
    required this.name,
    required this.category,
    required this.icon,
    required this.goalType,
    required this.priority,
    this.targetAmount = 0,
    this.plannedAmount = 0,
    this.plannedFrequency = PlannedFrequency.none,
    this.cycleLengthDays = 30,
    this.totalCycles = 0,
    this.cycleResetMode = CycleResetMode.whenCycleEnds,
    this.scheduleType = CycleScheduleType.daysBased,
    this.dueDayOfMonth = 0,
  });

  final String name;
  final SavingsCategory category;
  final GoalIcon icon;
  final GoalType goalType;
  final SavingsPriority priority;
  final double targetAmount;
  final double plannedAmount;
  final PlannedFrequency plannedFrequency;
  final int cycleLengthDays;
  final int totalCycles;
  final CycleResetMode cycleResetMode;
  final CycleScheduleType scheduleType;
  final int dueDayOfMonth;
}

const _goalTemplates = [
  _GoalTemplate(name: 'Cycle service', category: SavingsCategory.vehicle, icon: GoalIcon.cycle, goalType: GoalType.cyclic, priority: SavingsPriority.medium, cycleLengthDays: 30),
  _GoalTemplate(name: 'Haircut', category: SavingsCategory.health, icon: GoalIcon.health, goalType: GoalType.cyclic, priority: SavingsPriority.low, cycleLengthDays: 30),
  _GoalTemplate(name: 'Groceries', category: SavingsCategory.home, icon: GoalIcon.food, goalType: GoalType.cyclic, priority: SavingsPriority.high, cycleLengthDays: 30),
  _GoalTemplate(name: 'Subscription', category: SavingsCategory.shopping, icon: GoalIcon.subscription, goalType: GoalType.cyclic, priority: SavingsPriority.medium, cycleLengthDays: 30),
  _GoalTemplate(name: 'Phone EMI', category: SavingsCategory.shopping, icon: GoalIcon.subscription, goalType: GoalType.limitedCycle, priority: SavingsPriority.high, cycleLengthDays: 30, totalCycles: 12, scheduleType: CycleScheduleType.monthly, dueDayOfMonth: 5),
  _GoalTemplate(name: 'Pet food', category: SavingsCategory.home, icon: GoalIcon.pet, goalType: GoalType.cyclic, priority: SavingsPriority.medium, cycleLengthDays: 20),
  _GoalTemplate(name: 'Medicine', category: SavingsCategory.health, icon: GoalIcon.health, goalType: GoalType.cyclic, priority: SavingsPriority.high, cycleLengthDays: 30),
  _GoalTemplate(name: 'Emergency fund', category: SavingsCategory.emergency, icon: GoalIcon.emergency, goalType: GoalType.fund, priority: SavingsPriority.high, plannedFrequency: PlannedFrequency.monthly),
  _GoalTemplate(name: 'Daily saving habit', category: SavingsCategory.investment, icon: GoalIcon.investment, goalType: GoalType.habit, priority: SavingsPriority.medium, plannedAmount: 100, plannedFrequency: PlannedFrequency.daily),
  _GoalTemplate(name: 'Trip', category: SavingsCategory.travel, icon: GoalIcon.travel, goalType: GoalType.oneTime, priority: SavingsPriority.medium),
  _GoalTemplate(name: 'Education', category: SavingsCategory.education, icon: GoalIcon.education, goalType: GoalType.oneTime, priority: SavingsPriority.high),
  _GoalTemplate(name: 'Gold', category: SavingsCategory.investment, icon: GoalIcon.gold, goalType: GoalType.oneTime, priority: SavingsPriority.medium),
  _GoalTemplate(name: 'Bike', category: SavingsCategory.vehicle, icon: GoalIcon.vehicle, goalType: GoalType.oneTime, priority: SavingsPriority.medium),
];
