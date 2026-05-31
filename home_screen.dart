import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/services/storage_service.dart';
import '../models/savings_callbacks.dart';
import '../models/savings_purpose.dart';
import '../widgets/add_purpose_sheet.dart';
import '../widgets/premium_scaffold.dart';
import 'calendar_screen.dart';
import 'dashboard_screen.dart';
import 'goals_screen.dart';
import 'insights_screen.dart';
import 'menu_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.isLoading,
    required this.purposes,
    required this.settings,
    required this.onSettingsChanged,
    required this.onImportBackup,
    required this.onResetAllData,
    required this.onAddPurpose,
    required this.onUpdatePurpose,
    required this.onArchivePurpose,
    required this.onAddEntry,
    required this.onUpdateEntry,
    required this.onDeleteEntry,
    required this.onDeletePurpose,
    required this.onUpdatePurposeReminder,
  });

  final bool isLoading;
  final List<SavingsPurpose> purposes;
  final AppSettingsData settings;
  final ValueChanged<AppSettingsData> onSettingsChanged;
  final ValueChanged<BackupBundle> onImportBackup;
  final VoidCallback onResetAllData;
  final AddPurposeCallback onAddPurpose;
  final UpdatePurposeCallback onUpdatePurpose;
  final ArchivePurposeCallback onArchivePurpose;
  final AddEntryCallback onAddEntry;
  final UpdateEntryCallback onUpdateEntry;
  final DeleteEntryCallback onDeleteEntry;
  final DeletePurposeCallback onDeletePurpose;
  final UpdateReminderCallback onUpdatePurposeReminder;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        purposes: widget.purposes,
        hideBalances: widget.settings.hideBalances,
        onAddPurpose: widget.onAddPurpose,
        onAddEntry: widget.onAddEntry,
        onUpdateEntry: widget.onUpdateEntry,
        onDeleteEntry: widget.onDeleteEntry,
        onDeletePurpose: widget.onDeletePurpose,
        onUpdatePurpose: widget.onUpdatePurpose,
        onArchivePurpose: widget.onArchivePurpose,
        onUpdatePurposeReminder: widget.onUpdatePurposeReminder,
      ),
      GoalsScreen(
        purposes: widget.purposes,
        hideBalances: widget.settings.hideBalances,
        onAddPurpose: widget.onAddPurpose,
        onAddEntry: widget.onAddEntry,
        onUpdateEntry: widget.onUpdateEntry,
        onDeleteEntry: widget.onDeleteEntry,
        onDeletePurpose: widget.onDeletePurpose,
        onUpdatePurpose: widget.onUpdatePurpose,
        onArchivePurpose: widget.onArchivePurpose,
        onUpdatePurposeReminder: widget.onUpdatePurposeReminder,
      ),
      CalendarScreen(
        purposes: widget.purposes,
        hideBalances: widget.settings.hideBalances,
      ),
      InsightsScreen(
        purposes: widget.purposes,
        hideBalances: widget.settings.hideBalances,
      ),
      MenuScreen(
        purposes: widget.purposes,
        settings: widget.settings,
        onSettingsChanged: widget.onSettingsChanged,
        onImportBackup: widget.onImportBackup,
        onResetAllData: widget.onResetAllData,
      ),
    ];

    return PremiumScaffold(
      floatingActionButton: _selectedIndex == 4
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showAddPurposeSheet(context, widget.onAddPurpose),
              icon: const Icon(Icons.add),
              label: const Text('New Purpose'),
            ),
      bottomNavigationBar: _PremiumNavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      ),
      body: SafeArea(
        child: widget.isLoading
            ? const Center(child: CircularProgressIndicator())
            : IndexedStack(index: _selectedIndex, children: pages),
      ),
    );
  }
}

class _PremiumNavigationBar extends StatelessWidget {
  const _PremiumNavigationBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withOpacity(0.92),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          backgroundColor: Colors.transparent,
          indicatorColor: AppColors.mint,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            NavigationDestination(icon: Icon(Icons.flag_outlined), selectedIcon: Icon(Icons.flag_rounded), label: 'Goals'),
            NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month_rounded), label: 'Calendar'),
            NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights_rounded), label: 'Insights'),
            NavigationDestination(icon: Icon(Icons.menu_rounded), selectedIcon: Icon(Icons.menu_open_rounded), label: 'Menu'),
          ],
        ),
      ),
    );
  }
}
