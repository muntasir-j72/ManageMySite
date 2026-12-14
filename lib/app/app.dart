import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/navigation_data.dart';
import '../models/user.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/role_selection_screen.dart';
import '../screens/shell/app_shell.dart';
import '../state/app_state.dart';
import '../widgets/manage_my_site_logo.dart';
import 'routes.dart';
import 'theme.dart';

class ManageMySiteApp extends StatefulWidget {
  const ManageMySiteApp({super.key});

  @override
  State<ManageMySiteApp> createState() => _ManageMySiteAppState();
}

class _ManageMySiteAppState extends State<ManageMySiteApp> {
  late final AppState _appState;

  bool _showLaunchScreen = true;

  @override
  void initState() {
    super.initState();

    _appState = AppState();
    _appState.addListener(_onAppStateChanged);

    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final launchTimer = Stopwatch()..start();
    await _appState.init();

    const minimumLaunchDuration = Duration(seconds: 2);
    final remainingLaunchTime = minimumLaunchDuration - launchTimer.elapsed;
    if (remainingLaunchTime > Duration.zero) {
      await Future<void>.delayed(remainingLaunchTime);
    }

    if (!mounted) return;

    setState(() {
      _showLaunchScreen = false;
    });
  }

  void _onAppStateChanged() {
    if (!mounted) return;

    setState(() {});
  }

  @override
  void dispose() {
    _appState.removeListener(_onAppStateChanged);
    _appState.dispose();

    super.dispose();
  }

  // ============================================================
  // APP
  // ============================================================

  @override
  Widget build(BuildContext context) {
    if (_showLaunchScreen || !_appState.isInitialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _LaunchScreen(),
      );
    }

    final role = _appState.selectedRole;

    return ChangeNotifierProvider<AppState>.value(
      value: _appState,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ManageMySite',
        theme: AppTheme.lightTheme,

        // Named routes used by AppShell and feature screens.
        onGenerateRoute: (settings) {
          return AppRoutes.onGenerateRoute(settings, _appState.selectedRole);
        },

        home: _buildHome(role),
      ),
    );
  }

  // ============================================================
  // HOME / AUTH FLOW
  // ============================================================

  Widget _buildHome(UserRole? role) {
    if (role == null) {
      return Builder(
        builder: (context) => RoleSelectionScreen(
          onRoleSelected: (selectedRole) async {
            await _appState.login(role: selectedRole, rememberMe: false);
            if (!context.mounted) return;
            await Navigator.pushNamedAndRemoveUntil(
              context,
              NavigationData.dashboard,
              (_) => false,
            );
          },
          onSignUpSelected: (selectedRole) async {
            await Navigator.pushNamed(
              context,
              AppRoutes.login,
              arguments: LoginRouteArguments(
                role: selectedRole,
                startInSignUpMode: true,
              ),
            );
          },
        ),
      );
    }

    return AppShell(
      role: role,
      currentRoute: NavigationData.dashboard,
      child: DashboardScreen(role: role),
    );
  }
}

class _LaunchScreen extends StatelessWidget {
  const _LaunchScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MMSColors.surface,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ManageMySiteLogo(size: 120),
              const SizedBox(height: 20),
              const Text(
                'ManageMySite',
                style: TextStyle(
                  color: MMSColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
