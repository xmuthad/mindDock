import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mind_dock/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Settings Screen E2E Tests', () {
    testWidgets('Should navigate to settings and show all sections', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Dark Mode'), findsOneWidget);
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Statistics'), findsOneWidget);
      expect(find.text('Data'), findsOneWidget);
      expect(find.text('About'), findsOneWidget);
    });

    testWidgets('Should toggle dark mode', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      final darkModeSwitch = find.widgetWithText(SwitchListTile, 'Dark Mode');
      expect(darkModeSwitch, findsOneWidget);

      await tester.tap(darkModeSwitch);
      await tester.pumpAndSettle();
    });

    testWidgets('Should navigate to statistics screen', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Statistics'));
      await tester.pumpAndSettle();

      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Trend'), findsOneWidget);
      expect(find.text('By Source'), findsOneWidget);
      expect(find.text('By Content Type'), findsOneWidget);
    });
  });

  group('Navigation E2E Tests', () {
    testWidgets('Should switch between all tabs', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.favorite_outline));
      await tester.pumpAndSettle();
      expect(find.text('Favorites'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.home_outlined));
      await tester.pumpAndSettle();
      expect(find.text('MindDock'), findsOneWidget);
    });

    testWidgets('Bottom nav should highlight correct tab', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      final bottomNav = find.byType(BottomNavigationBar);
      expect(bottomNav, findsOneWidget);
    });
  });

  group('App Bar E2E Tests', () {
    testWidgets('Home screen should show app bar with title', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      final appBar = find.byType(AppBar);
      expect(appBar, findsWidgets);

      expect(find.text('MindDock'), findsOneWidget);
    });

    testWidgets('Home screen should have search and import buttons', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byIcon(Icons.file_upload), findsOneWidget);
    });
  });

  group('Add Collection Flow E2E Tests', () {
    testWidgets('Should open and close add collection sheet', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.text('Add Collection'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.text('Add Collection'), findsNothing);
    });

    testWidgets('Add collection sheet should show source options', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.text('Source'), findsOneWidget);
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Content'), findsOneWidget);
    });
  });
}
