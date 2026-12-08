import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme.dart';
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
          bottomNavigationBar: _BottomNav(index: _index, onTap: _goTab),
        );
      },
    );
  }
}

/// Custom four-item navigation bar that mirrors the approved mockup:
/// 76px tall, top hairline, 40x32 pill indicator and 10px labels.
class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.index, required this.onTap});

  static const _items = [
    (icon: Icons.search, label: 'Chunguza'),
    (icon: Icons.description_outlined, label: 'Matokeo'),
    (icon: Icons.history, label: 'Historia'),
    (icon: Icons.menu, label: 'Zaidi'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 14),
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: _NavItem(
                      icon: _items[i].icon,
                      label: _items[i].label,
                      active: i == index,
                      onTap: () => onTap(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.tealDark : AppColors.inkSoft;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 32,
              decoration: BoxDecoration(
                color: active ? AppColors.tealSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, size: 20, color: active ? AppColors.teal : color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
