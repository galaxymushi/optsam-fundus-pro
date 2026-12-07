import 'package:flutter/material.dart';

import '../app_state.dart';
import '../settings_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  final AppState app;
  const SettingsScreen({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkModeNotifier,
      builder: (context, dark, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text('Zaidi', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Material(
                color: Colors.transparent,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: dark,
                  onChanged: (v) => darkModeNotifier.value = v,
                  title: Text('Dark mode', style: Theme.of(context).textTheme.titleMedium),
                  subtitle: Text('Washa mwonekano wa giza (Darkroom).',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkSoft)),
                  activeThumbColor: AppColors.teal,
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const OptsamLogo(size: 40),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('Kuhusu Optsam Fundus',
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      StatusPill(ready: app.apiReady),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Programu ya uchunguzi wa retina kwa kutumia akili ya Optsam Fundus (RetinaAI Pro API).',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Modeli: Optsam Fundus African DR Grader (ICDR 5-class). Matokeo ni msaada wa uchunguzi, si utambuzi wa mwisho.',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkFaint),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Historia', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Futa historia yote iliyohifadhiwa kwenye kifaa.',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkSoft),
                  ),
                  TextButton(
                    onPressed: () => _confirmClear(context),
                    child: const Text('Futa historia'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Toleo 1.0.0',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkFaint)),
          ],
        );
      },
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Futa historia yote?'),
        content: const Text('Uchunguzi wote uliohifadhiwa kwenye kifaa utaondolewa. Hatua hii haiwezi kutenduliwa.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Ghairi')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              Navigator.of(ctx).pop();
              app.clearHistory();
            },
            child: const Text('Futa historia'),
          ),
        ],
      ),
    );
  }
}
