import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manage_my_site/app/routes.dart';
import 'package:manage_my_site/data/navigation_data.dart';
import 'package:manage_my_site/models/user.dart';
import 'package:manage_my_site/screens/login_screen.dart';
import 'package:manage_my_site/screens/role_selection_screen.dart';
import 'package:manage_my_site/services/storage_service.dart';
import 'package:manage_my_site/state/app_state.dart';
import 'package:provider/provider.dart';

class _TestStorageService extends StorageService {
  const _TestStorageService();

  @override
  Future<void> saveSession(UserRole role, {required bool rememberMe}) async {}
}

void main() {
  testWidgets(
    'login offers five roles without showing role descriptions or permissions',
    (tester) async {
      UserRole? loggedInRole;
      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(onLogin: (role) async => loggedInRole = role),
        ),
      );
      await tester.pumpAndSettle();

      final roleDropdown = find.descendant(
        of: find.byKey(const ValueKey('login-role-dropdown')),
        matching: find.byType(DropdownButton<UserRole>),
      );
      final dropdown = tester.widget<DropdownButton<UserRole>>(roleDropdown);
      expect(dropdown.items!.map((item) => item.value).toList(), [
        UserRole.builder,
        UserRole.engineer,
        UserRole.contractor,
        UserRole.projectManager,
        UserRole.viewer,
      ]);
      await tester.tap(find.byKey(const ValueKey('login-role-dropdown')));
      await tester.pumpAndSettle();
      for (final roleName in [
        'Builder',
        'Engineer',
        'Contractor',
        'Project Manager',
        'Viewer',
      ]) {
        expect(find.text(roleName), findsWidgets);
      }
      await tester.tap(find.text('Builder').last);
      await tester.pumpAndSettle();
      expect(find.text('Login as'), findsOneWidget);
      expect(find.text('Private-project decision-maker'), findsNothing);
      expect(find.text('Permissions'), findsNothing);
      expect(find.text('View project data and workflow records'), findsNothing);
      expect(
        find.text('Create/Submit project, planning and assignments'),
        findsNothing,
      );
      expect(find.text('Final Private approval'), findsNothing);
      expect(find.text('Decline back to Engineer'), findsNothing);
      expect(find.text('Project Type: Private'), findsNothing);
      expect(find.byType(Chip), findsNothing);
      expect(find.byType(GridView), findsNothing);

      await tester.tap(find.byKey(const ValueKey('login-role-dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Viewer').last);
      await tester.pumpAndSettle();

      expect(find.text('Viewer'), findsWidgets);
      expect(find.text('Available workflow areas'), findsNothing);
      expect(find.text('Project Type: Private'), findsNothing);
      expect(loggedInRole, isNull);
    },
  );

  testWidgets('login validates fields and passes the selected role to auth', (
    tester,
  ) async {
    UserRole? loggedInRole;
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          initialRole: null,
          onLogin: (role) async => loggedInRole = role,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
    expect(find.text('Select a role to continue.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('login-email')),
      'viewer@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password')),
      'ValidPass1!',
    );
    await tester.tap(find.byKey(const ValueKey('login-role-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Contractor').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
    await tester.tap(find.byKey(const ValueKey('login-submit')));
    await tester.pumpAndSettle();

    expect(loggedInRole, UserRole.contractor);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login layout fits compact phones and tablets', (tester) async {
    for (final width in [320.0, 390.0, 768.0]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 820);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpWidget(
        MaterialApp(home: LoginScreen(onLogin: (_) async {})),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Login as'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('login-submit')));
      expect(tester.takeException(), isNull, reason: 'Viewport width: $width');
    }
    tester.view.resetViewInsets();
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('role selection login avoids overflow with keyboard open', (
    tester,
  ) async {
    for (final width in [320.0, 390.0, 768.0]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 820);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpWidget(
        MaterialApp(
          home: RoleSelectionScreen(
            onRoleSelected: (_) async {},
            onSignUpSelected: (_) async {},
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(
        find.byKey(const ValueKey('role-selection-email')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('role-selection-password')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('role-selection-submit')),
      );
      expect(tester.takeException(), isNull, reason: 'Viewport width: $width');
    }
    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetViewInsets();
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  test('Builder retains its existing workflow route access', () {
    expect(
      AppRoutes.canAccessRoute(NavigationData.projects, UserRole.builder),
      isTrue,
    );
    expect(
      AppRoutes.canAccessRoute(NavigationData.planning, UserRole.builder),
      isTrue,
    );
    expect(
      AppRoutes.canAccessRoute(NavigationData.builderReview, UserRole.builder),
      isTrue,
    );
    expect(
      AppRoutes.canAccessRoute(NavigationData.reports, UserRole.builder),
      isTrue,
    );
    expect(
      AppRoutes.canAccessRoute(NavigationData.team, UserRole.builder),
      isTrue,
    );
    expect(
      NavigationData.getDestinationsForRole(UserRole.builder)
          .map((destination) => destination.route),
      containsAll([
        NavigationData.projects,
        NavigationData.resources,
        NavigationData.planning,
        NavigationData.builderReview,
        NavigationData.reports,
        NavigationData.team,
      ]),
    );
  });

  testWidgets('selected role reaches the existing login and dashboard flow', (
    tester,
  ) async {
    final appState = AppState(storageService: const _TestStorageService());
    addTearDown(appState.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: appState,
        child: MaterialApp(
          initialRoute: AppRoutes.root,
          onGenerateRoute: (settings) =>
              AppRoutes.onGenerateRoute(settings, appState.selectedRole),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Select a role'), findsNothing);
    expect(find.byType(GridView), findsNothing);
    expect(find.byKey(const ValueKey('role-selection-email')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('role-selection-password')),
      findsOneWidget,
    );
    expect(find.text('Select a role'), findsNothing);

    final roleDropdown = tester.widget<DropdownButton<UserRole>>(
      find.descendant(
        of: find.byKey(const ValueKey('role-selection-dropdown')),
        matching: find.byType(DropdownButton<UserRole>),
      ),
    );
    expect(roleDropdown.items!.map((item) => item.value).toList(), [
      UserRole.builder,
      UserRole.engineer,
      UserRole.contractor,
      UserRole.projectManager,
      UserRole.viewer,
    ]);

    await tester.enterText(
      find.byKey(const ValueKey('role-selection-email')),
      'builder@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('role-selection-password')),
      'ValidPass1!',
    );

    await tester.tap(find.byKey(const ValueKey('role-selection-dropdown')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Builder').last);
    await tester.pump();
    expect(
      tester
          .widget<DropdownButton<UserRole>>(
            find.descendant(
              of: find.byKey(const ValueKey('role-selection-dropdown')),
              matching: find.byType(DropdownButton<UserRole>),
            ),
          )
          .value,
      UserRole.builder,
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('role-selection-submit')),
    );
    await tester.tap(find.byKey(const ValueKey('role-selection-submit')));
    await tester.pumpAndSettle();

    expect(appState.selectedRole, UserRole.builder);
    expect(find.text('John Builder'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sign up forwards the currently selected role', (tester) async {
    final appState = AppState(storageService: const _TestStorageService());
    addTearDown(appState.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: appState,
        child: MaterialApp(
          initialRoute: AppRoutes.root,
          onGenerateRoute: (settings) =>
              AppRoutes.onGenerateRoute(settings, appState.selectedRole),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byKey(const ValueKey('role-selection-dropdown')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Engineer').last);
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const ValueKey('role-selection-sign-up')),
    );
    await tester.tap(find.byKey(const ValueKey('role-selection-sign-up')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('CREATE DEMO ACCOUNT'), findsOneWidget);
    final signupDropdown = tester.widget<DropdownButton<UserRole>>(
      find.descendant(
        of: find.byKey(const ValueKey('login-role-dropdown')),
        matching: find.byType(DropdownButton<UserRole>),
      ),
    );
    expect(signupDropdown.value, UserRole.engineer);
    expect(tester.takeException(), isNull);
  });
}
