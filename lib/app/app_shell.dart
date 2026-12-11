import 'package:flutter/material.dart';

import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';
import '../features/ai_teacher/ai_teacher_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/ielts/ielts_screen.dart';
import '../features/learning/learning_screen.dart';
import '../features/profile/profile_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({required this.state, super.key});

  final AppState state;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _openTab(int index) => setState(() => _selectedIndex = index);

  void _openAi() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AiTeacherScreen(state: widget.state),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(state: widget.state, onOpenTab: _openTab, onOpenAi: _openAi),
      LearningScreen(state: widget.state),
      IeltsScreen(state: widget.state),
      ProfileScreen(state: widget.state),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      floatingActionButton: _selectedIndex == 3
          ? null
          : FloatingActionButton.extended(
              onPressed: _openAi,
              backgroundColor: AppTheme.brand,
              foregroundColor: Colors.white,
              elevation: 6,
              icon: const Icon(Icons.auto_awesome_rounded, size: 19),
              label: const Text('AI ustoz', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _openTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), selectedIcon: Icon(Icons.grid_view_rounded), label: 'Bosh sahifa'),
          NavigationDestination(icon: Icon(Icons.menu_book_rounded), selectedIcon: Icon(Icons.menu_book_rounded), label: 'Darslar'),
          NavigationDestination(icon: Icon(Icons.headphones_rounded), selectedIcon: Icon(Icons.headphones_rounded), label: 'IELTS'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profil'),
        ],
      ),
    );
  }
}
