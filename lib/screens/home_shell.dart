import 'package:flutter/material.dart';

import '../app_state.dart';
import 'history_screen.dart';
import 'results_screen.dart';
import 'screening_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  late final AppState _app;

  @override
  void initState() {
    super.initState();
    _app = AppState();
    _app.init();
  }

  @override
  void dispose() {
    _app.dispose();
    super.dispose();
  }

  void _goTab(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _app,
      builder: (context, _) {
        final pages = [
          ScreeningScreen(app: _app, onAnalyzed: () => _goTab(1)),
          ResultsScreen(app: _app, onNewScreening: () => _goTab(0)),
          HistoryScreen(app: _app),
          SettingsScreen(app: _app),
        ];

        return Scaffold(
          body: SafeArea(
            child: IndexedStack(
              index: _index,
              children: pages,
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _goTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.search_outlined),
                selectedIcon: Icon(Icons.search),
                label: 'Chunguza',
              ),
              NavigationDestination(
                icon: Icon(Icons.description_outlined),
                selectedIcon: Icon(Icons.description),
                label: 'Matokeo',
              ),
              NavigationDestination(
                icon: Icon(Icons.history_outlined),
                selectedIcon: Icon(Icons.history),
                label: 'Historia',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_outlined),
                selectedIcon: Icon(Icons.menu),
                label: 'Zaidi',
              ),
            ],
          ),
        );
      },
    );
  }
}
