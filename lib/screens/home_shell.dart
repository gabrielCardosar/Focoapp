import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/responsive_scaffold.dart';
import 'pomodoro/pomodoro_screen.dart';
import 'notes/notebooks_screen.dart';
import 'flashcards/decks_screen.dart';
import 'reports/reports_screen.dart';

class HomeShell extends StatefulWidget {
  final String uid;
  const HomeShell({super.key, required this.uid});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  late final List<Widget> _pages = [
    PomodoroScreen(uid: widget.uid),
    NotebooksScreen(uid: widget.uid),
    DecksScreen(uid: widget.uid),
    ReportsScreen(uid: widget.uid),
  ];

  static const _titles = ['Pomodoro', 'Notas', 'Flashcards', 'Relatórios'];

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: _titles[_index],
      selectedIndex: _index,
      onDestinationSelected: (i) => setState(() => _index = i),
      destinations: const [
        ResponsiveDestination(icon: Icons.timer_outlined, selectedIcon: Icons.timer, label: 'Pomodoro'),
        ResponsiveDestination(icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book, label: 'Notas'),
        ResponsiveDestination(icon: Icons.style_outlined, selectedIcon: Icons.style, label: 'Flashcards'),
        ResponsiveDestination(icon: Icons.bar_chart_outlined, selectedIcon: Icons.bar_chart, label: 'Relatórios'),
      ],
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Sair',
          onPressed: () => AuthService().signOut(),
        ),
      ],
      body: IndexedStack(index: _index, children: _pages),
    );
  }
}
