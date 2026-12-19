import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'add_entry_screen.dart';
import 'analysis_screen.dart';
import 'entries_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// The main scaffold: bottom navigation and the four tabs.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  static const _tabs = [
    HomeScreen(),
    EntriesScreen(),
    AnalysisScreen(),
    ProfileScreen(),
  ];

  int _index = 0;

  bool get _canAddEntry =>
      _tabs[_index] is HomeScreen || _tabs[_index] is EntriesScreen;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: _tabs[_index]),
    floatingActionButton: _canAddEntry
        ? FloatingActionButton.extended(
            backgroundColor: AppColors.green,
            foregroundColor: Colors.white,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const AddEntryScreen()),
            ),
            icon: const Icon(Icons.add),
            label: const Text('إضافة عملية'),
          )
        : null,
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (index) => setState(() => _index = index),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'الرئيسية',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: 'العمليات',
        ),
        NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights),
          label: 'التحليل',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'حسابي',
        ),
      ],
    ),
  );
}
