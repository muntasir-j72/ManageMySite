import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manage_my_site/app/routes.dart';
import 'package:manage_my_site/data/navigation_data.dart';
import 'package:manage_my_site/models/user.dart';
import 'package:manage_my_site/screens/dashboard/dashboard_screen.dart';
import 'package:manage_my_site/screens/shell/app_shell.dart';
import 'package:manage_my_site/services/storage_service.dart';
import 'package:manage_my_site/state/app_state.dart';
import 'package:provider/provider.dart';

class _TestStorageService extends StorageService {
  const _TestStorageService();

  @override
  Future<void> saveSession(UserRole role, {required bool rememberMe}) async {}
}

void main() {
  testWidgets('viewer can open and render the project overview', (
    tester,
  ) async {
    final appState = AppState(storageService: const _TestStorageService());
    await appState.login(role: UserRole.viewer, rememberMe: false);
    addTearDown(appState.dispose);

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: appState,
        child: MaterialApp(
          onGenerateRoute: (settings) =>
              AppRoutes.onGenerateRoute(settings, appState.selectedRole),
          home: AppShell(
            role: UserRole.viewer,
            currentRoute: NavigationData.dashboard,
            child: const DashboardScreen(role: UserRole.viewer),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();

    expect(find.text('Project Overview'), findsWidgets);
    expect(find.text('Project Milestones'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Project Timeline'), 300);
    await tester.pumpAndSettle();
    expect(find.text('Project Timeline'), findsOneWidget);
    expect(find.text('Roofing Progress'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
