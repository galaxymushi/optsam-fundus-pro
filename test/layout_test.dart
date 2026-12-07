import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:optsam_fundus_pro/app_state.dart';
import 'package:optsam_fundus_pro/models.dart';
import 'package:optsam_fundus_pro/screens/history_screen.dart';
import 'package:optsam_fundus_pro/screens/home_shell.dart';
import 'package:optsam_fundus_pro/screens/results_screen.dart';
import 'package:optsam_fundus_pro/screens/settings_screen.dart';
import 'package:optsam_fundus_pro/screens/welcome_screen.dart';
import 'package:optsam_fundus_pro/theme.dart';

/// Common Android phone sizes (logical pixels) plus a small legacy phone.
const phoneSizes = <String, Size>{
  'small 360x640': Size(360, 640),
  'typical 390x844': Size(390, 844),
  'large 412x915': Size(412, 915),
};

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpAt(WidgetTester tester, Widget home, Size size, {ThemeData? theme}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: theme ?? buildAppTheme(), home: home));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final ex = tester.takeException();
    if (ex != null) debugPrint('CAPTURED: $ex');
    expect(ex, isNull, reason: 'Layout overflow or render error at $size');
  }

  for (final entry in phoneSizes.entries) {
    testWidgets('welcome fits (${entry.key})', (tester) async {
      await pumpAt(tester, const WelcomeScreen(), entry.value);
    });

    testWidgets('home shell fits (${entry.key})', (tester) async {
      await pumpAt(tester, const HomeShell(), entry.value);
    });
  }

  testWidgets('welcome fits in dark theme', (tester) async {
    await pumpAt(tester, const WelcomeScreen(), const Size(390, 844), theme: buildDarkTheme());
  });

  testWidgets('home shell fits in dark theme', (tester) async {
    await pumpAt(tester, const HomeShell(), const Size(390, 844), theme: buildDarkTheme());
  });

  testWidgets('results rejection state fits', (tester) async {
    final app = AppState();
    app.latestResult = AnalyzeResult.fromJson({
      'status': 'rejected',
      'rejection_reasons': [
        'The image does not appear to be a retinal fundus photograph: central region lacks the hemoglobin red-orange spectrum.',
      ],
      'disclaimer': 'RetinaAI Pro is a research prototype.',
    });
    await pumpAt(
      tester,
      Scaffold(body: ResultsScreen(app: app, onNewScreening: () {})),
      const Size(390, 844),
    );
  });

  testWidgets('results success state fits', (tester) async {
    final app = AppState();
    app.latestResult = AnalyzeResult.fromJson({
      'status': 'ok',
      'prediction': {
        'label_id': 2,
        'label': 'Moderate NPDR',
        'confidence': 0.86,
        'probabilities': {'0': 0.06, '1': 0.08, '2': 0.86, '3': 0.0, '4': 0.0},
        'clinical': {
          'anatomy': {'eye_laterality': 'Left Eye'},
          'biomarkers': {'referable_probability': 0.91},
          'urgency': 'Moderate',
        },
      },
      'quality': {
        'checks': [
          {'name': 'Resolution', 'status': 'pass', 'detail': 'Good'},
        ],
      },
      'disclaimer': 'Research prototype.',
    });
    await pumpAt(
      tester,
      Scaffold(body: ResultsScreen(app: app, onNewScreening: () {})),
      const Size(390, 844),
    );
  });

  testWidgets('history with entries fits', (tester) async {
    final app = AppState();
    app.history = [
      HistoryEntry(
        id: '1',
        fileName: 'retina_left_eye.jpg',
        imagePath: '/nonexistent/retina.jpg',
        date: DateTime(2026, 12, 7, 9, 42),
        labelId: 2,
        label: 'Moderate NPDR',
        confidence: 0.86,
      ),
      HistoryEntry(
        id: '2',
        fileName: 'retina_right_eye.jpg',
        imagePath: '/nonexistent/retina2.jpg',
        date: DateTime(2026, 12, 6, 16, 10),
        labelId: 0,
        label: 'No DR',
        confidence: 0.94,
      ),
    ];
    await pumpAt(tester, Scaffold(body: HistoryScreen(app: app)), const Size(390, 844));
  });

  testWidgets('settings fits', (tester) async {
    final app = AppState();
    await pumpAt(tester, Scaffold(body: SettingsScreen(app: app)), const Size(390, 844));
  });
}
