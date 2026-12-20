import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:atg_app/core/i18n.dart';
import 'package:atg_app/core/season.dart';
import 'package:atg_app/core/theme.dart';
import 'package:atg_app/screens/auth_screen.dart';

void main() {
  testWidgets('Kirish ekrani ko\'rinadi', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: buildTheme(false), home: const AuthScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Kirish'), findsWidgets);
    expect(find.text('Ro\'yxatdan o\'tish'), findsWidgets);
    expect(find.text('Telefon'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('+998'), findsOneWidget);
  });

  testWidgets('Har bir mavsum foni va uchqunlari chiziladi',
      (WidgetTester tester) async {
    for (final season in AppSeason.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            children: [
              SeasonBackground(season: season, dark: false),
              SeasonParticles(season: season, dark: false),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(season.localized(AppLang.uz)), findsNothing);
    }
    expect(tester.takeException(), isNull);
  });
}
