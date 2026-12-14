import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manage_my_site/models/user.dart';
import 'package:manage_my_site/screens/dashboard/dashboard_screen.dart';
import 'package:manage_my_site/state/app_state.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('contractor dashboard fits mobile and tablet widths', (
    tester,
  ) async {
    final appState = AppState();
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final width in [320.0, 360.0, 430.0, 768.0]) {
      tester.view.physicalSize = Size(width, 700);

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: appState,
          child: const MaterialApp(
            home: Scaffold(body: DashboardScreen(role: UserRole.contractor)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Capture Site Report'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Viewport width: $width');
    }

    appState.dispose();
  });

  testWidgets(
    'contractor dashboard shows capture action and opens selected project report',
    (tester) async {
      final appState = AppState();
      var openedRoute = '';

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: appState,
          child: MaterialApp(
            onGenerateRoute: (settings) {
              openedRoute = settings.name ?? '';
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => Scaffold(body: Text(openedRoute)),
              );
            },
            home: const Scaffold(
              body: DashboardScreen(role: UserRole.contractor),
            ),
          ),
        ),
      );

      final action = find.text('Capture Site Report');
      await tester.ensureVisible(action);
      expect(action, findsOneWidget);

      await tester.tap(action);
      await tester.pumpAndSettle();

      expect(openedRoute, '/geo-tagged-report');
      expect(appState.selectedProject?.id, 'p2');

      appState.dispose();
    },
  );
}
