import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:optsam_fundus_pro/screens/home_shell.dart';
import 'package:optsam_fundus_pro/screens/welcome_screen.dart';
import 'package:optsam_fundus_pro/theme.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  Widget app(Widget home) {
    return MaterialApp(theme: buildAppTheme(), home: home);
  }

  testWidgets('welcome screen shows logo, CTA and disclaimer', (tester) async {
    await tester.pumpWidget(app(const WelcomeScreen()));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('Anza uchunguzi'), findsOneWidget);
    expect(find.text('Matokeo ni msaada wa uchunguzi, si utambuzi wa mwisho.'), findsOneWidget);
    expect(find.text('SW / EN'), findsOneWidget);
    expect(find.textContaining('Piga au pakia picha'), findsOneWidget);
  });

  testWidgets('welcome CTA navigates to home shell', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      routes: {
        '/': (_) => const WelcomeScreen(),
        '/home': (_) => const HomeShell(),
      },
    ));
    await tester.pump(const Duration(milliseconds: 700));

    await tester.tap(find.text('Anza uchunguzi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Chunguza'), findsOneWidget);
    expect(find.text('Matokeo'), findsOneWidget);
    expect(find.text('Historia'), findsOneWidget);
    expect(find.text('Zaidi'), findsOneWidget);
  });

  testWidgets('bottom navigation switches between all four tabs', (tester) async {
    await tester.pumpWidget(app(const HomeShell()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Screening tab content
    expect(find.text('Picha ya Retina'), findsOneWidget);

    await tester.tap(find.text('Matokeo'));
    await tester.pump();
    expect(find.text('Hakuna matokeo bado. Chagua picha kwenye kichupo cha Chunguza kisha uchanganue.'), findsOneWidget);

    await tester.tap(find.text('Historia'));
    await tester.pump();
    expect(find.text('Hakuna historia bado'), findsOneWidget);

    await tester.tap(find.text('Zaidi'));
    await tester.pump();
    expect(find.text('Dark mode'), findsOneWidget);
  });

  testWidgets('analyze button is enabled but shows error without image', (tester) async {
    await tester.pumpWidget(app(const HomeShell()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('Changanua picha'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Tafadhali chagua picha ya fundus kwanza.'), findsOneWidget);
  });
}
