import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/navigation_data.dart';
import '../models/user.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/reports/geo_tagged_report_screen.dart';
import '../screens/login_screen.dart';
import '../screens/planning/planning_screen.dart';
import '../screens/projects/project_workspace_screen.dart';
import '../screens/projects/projects_screen.dart';
import '../screens/queries/queries_screen.dart';
import '../screens/reports/contractor_reports_screen.dart';
import '../screens/reports/report_detail_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/resources/resources_screen.dart';
import '../screens/role_selection_screen.dart';
import '../screens/shell/app_shell.dart';
import '../screens/team/team_screen.dart';
import '../state/app_state.dart';

class LoginRouteArguments {
  const LoginRouteArguments({
    required this.role,
    this.startInSignUpMode = false,
  });

  final UserRole role;
  final bool startInSignUpMode;
}

class AppRoutes {
  static const String root = '/';
  static const String login = '/login';
  static const String projectWorkspace = '/project-workspace';
  static const String geoTaggedReport = NavigationData.geoTaggedReport;

  static const String settingsRoute = NavigationData.settings;

  static Widget _roleSelectionScreen(BuildContext context) {
    return RoleSelectionScreen(
      onRoleSelected: (selectedRole) =>
          _completeLogin(context, selectedRole, false),
      onSignUpSelected: (selectedRole) =>
          _openLogin(context, selectedRole, startInSignUpMode: true),
    );
  }

  static Future<void> _completeLogin(
    BuildContext context,
    UserRole selectedRole,
    bool rememberMe,
  ) async {
    await context.read<AppState>().login(
      role: selectedRole,
      rememberMe: rememberMe,
    );

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      NavigationData.dashboard,
      (_) => false,
    );
  }

  static Future<void> _openLogin(
    BuildContext context,
    UserRole selectedRole, {
    bool startInSignUpMode = false,
  }) async {
    await Navigator.pushNamed(
      context,
      login,
      arguments: LoginRouteArguments(
        role: selectedRole,
        startInSignUpMode: startInSignUpMode,
      ),
    );
  }

  // ============================================================
  // ROLE ACCESS
  // ============================================================

  static bool canAccessRoute(String? route, UserRole role) {
    if (route == null || route.isEmpty) {
      return false;
    }

    if (route == root || route == login) {
      return true;
    }

    // Report detail routes follow the same access as Reports.
    if (_isReportDetailRoute(route)) {
      return true;
    }

    switch (route) {
      case NavigationData.dashboard:
      case NavigationData.projects:
      case NavigationData.resources:
      case NavigationData.reports:
      case NavigationData.queries:
      case NavigationData.notifications:
      case NavigationData.audit:
      case NavigationData.settings:
      case projectWorkspace:
        return true;

      case NavigationData.planning:
        return role == UserRole.builder ||
            role == UserRole.engineer ||
            role == UserRole.projectManager ||
            role == UserRole.viewer;

      case NavigationData.team:
        return role == UserRole.builder || role == UserRole.projectManager;

      case NavigationData.engineerReview:
        return role == UserRole.engineer;

      case NavigationData.builderReview:
        return role == UserRole.builder;

      case NavigationData.contractorReports:
      case geoTaggedReport:
        return role == UserRole.contractor;

      default:
        return false;
    }
  }

  // ============================================================
  // ROUTE GENERATOR
  // ============================================================

  static Route<dynamic> onGenerateRoute(
    RouteSettings routeSettings,
    UserRole? role,
  ) {
    final routeName = routeSettings.name ?? root;

    // ----------------------------------------------------------
    // Role selection
    // ----------------------------------------------------------

    if (routeName == root) {
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (context) => _roleSelectionScreen(context),
      );
    }

    // ----------------------------------------------------------
    // Login
    // ----------------------------------------------------------

    if (routeName == login) {
      final arguments = routeSettings.arguments;
      final selectedRole = arguments is LoginRouteArguments
          ? arguments.role
          : arguments is UserRole
          ? arguments
          : null;
      final startInSignUpMode = arguments is LoginRouteArguments
          ? arguments.startInSignUpMode
          : false;
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (context) => _loginScreen(
          context,
          initialRole: selectedRole,
          startInSignUpMode: startInSignUpMode,
        ),
      );
    }

    // ----------------------------------------------------------
    // Authentication guard
    // ----------------------------------------------------------

    if (role == null) {
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (context) {
          return _authenticationRequiredScreen(context);
        },
      );
    }

    // ----------------------------------------------------------
    // Report detail
    //
    // /reports/r1
    // /reports/r2
    // /reports/r3
    // ----------------------------------------------------------

    final reportId = _reportIdFromPath(routeName);

    if (reportId != null) {
      if (!canAccessRoute(routeName, role)) {
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (context) {
            return _accessDeniedScreen(context);
          },
        );
      }

      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) {
          return ReportDetailScreen(reportId: reportId, role: role);
        },
      );
    }

    // ----------------------------------------------------------
    // Direct route access guard
    // ----------------------------------------------------------

    if (!canAccessRoute(routeName, role)) {
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (context) {
          return _accessDeniedScreen(context);
        },
      );
    }

    // ----------------------------------------------------------
    // Resolve screen
    // ----------------------------------------------------------

    Widget page;

    switch (routeName) {
      // ========================================================
      // DASHBOARD
      // ========================================================

      case NavigationData.dashboard:
        page = DashboardScreen(role: role);
        break;

      // ========================================================
      // PROJECTS
      // ========================================================

      case NavigationData.projects:
        page = const ProjectsScreen();
        break;

      case NavigationData.resources:
        page = const ResourcesScreen();
        break;

      case projectWorkspace:
        page = const ProjectWorkspaceScreen();
        break;

      case geoTaggedReport:
        page = const GeoTaggedSiteReportScreen();
        break;

      // ========================================================
      // PLANNING
      // ========================================================

      case NavigationData.planning:
        page = const PlanningScreen();
        break;

      // ========================================================
      // TEAM
      // ========================================================

      case NavigationData.team:
        page = const TeamScreen();
        break;

      // ========================================================
      // REPORTS
      // ========================================================

      case NavigationData.reports:
        page = ReportsScreen(role: role);
        break;

      // ========================================================
      // QUERIES
      // ========================================================

      case NavigationData.queries:
        page = const QueriesScreen();
        break;

      // ========================================================
      // NOTIFICATIONS
      // ========================================================

      case NavigationData.notifications:
        page = const _PlaceholderScreen(
          title: 'Notifications',
          icon: Icons.notifications_outlined,
          message: 'Notifications are coming next.',
        );
        break;

      // ========================================================
      // AUDIT
      // ========================================================

      case NavigationData.audit:
        page = const _PlaceholderScreen(
          title: 'Audit',
          icon: Icons.history_outlined,
          message: 'Audit activity is coming next.',
        );
        break;

      // ========================================================
      // SETTINGS
      // ========================================================

      case NavigationData.settings:
        page = const _PlaceholderScreen(
          title: 'Settings',
          icon: Icons.settings_outlined,
          message: 'Settings are coming next.',
        );
        break;

      // ========================================================
      // ROLE WORKFLOW ROUTES
      // ========================================================

      case NavigationData.engineerReview:
        page = const ReportsScreen(role: UserRole.engineer);
        break;

      case NavigationData.builderReview:
        page = const ReportsScreen(role: UserRole.builder);
        break;

      case NavigationData.contractorReports:
        page = const ContractorReportsScreen();
        break;

      // ========================================================
      // UNKNOWN
      // ========================================================

      default:
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (context) {
            return _pageNotFoundScreen(context);
          },
        );
    }

    // ----------------------------------------------------------
    // Mobile shell
    // ----------------------------------------------------------

    return MaterialPageRoute(
      settings: routeSettings,
      builder: (_) {
        return AppShell(role: role, currentRoute: routeName, child: page);
      },
    );
  }

  static Widget _loginScreen(
    BuildContext context, {
    UserRole? initialRole,
    bool startInSignUpMode = false,
  }) {
    return LoginScreen(
      initialRole: initialRole,
      startInSignUpMode: startInSignUpMode,
      onLogin: (selectedRole) => _completeLogin(context, selectedRole, false),
      onLoginWithRememberMe: (selectedRole, rememberMe) =>
          _completeLogin(context, selectedRole, rememberMe),
    );
  }

  // ============================================================
  // REPORT DETAIL HELPERS
  // ============================================================

  static bool _isReportDetailRoute(String route) {
    return _reportIdFromPath(route) != null;
  }

  static String? _reportIdFromPath(String route) {
    final uri = Uri.tryParse(route);

    if (uri == null) {
      return null;
    }

    final segments = uri.pathSegments;

    if (segments.length != 2) {
      return null;
    }

    if (segments.first != 'reports') {
      return null;
    }

    final id = segments.last.trim();

    if (id.isEmpty) {
      return null;
    }

    return id;
  }

  // ============================================================
  // AUTHENTICATION REQUIRED
  // ============================================================

  static Widget _authenticationRequiredScreen(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ManageMySite')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 56),
              const SizedBox(height: 16),
              const Text(
                'Please select a role and login first.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, root);
                },
                child: const Text('Go to Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ACCESS DENIED
  // ============================================================

  static Widget _accessDeniedScreen(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Access Denied')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 60),
              const SizedBox(height: 16),
              const Text(
                'You do not have permission to access this page.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(
                    context,
                    NavigationData.dashboard,
                  );
                },
                child: const Text('Go to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // PAGE NOT FOUND
  // ============================================================

  static Widget _pageNotFoundScreen(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.search_off, size: 56),
              const SizedBox(height: 16),
              const Text(
                'The page you requested could not be found.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(
                    context,
                    NavigationData.dashboard,
                  );
                },
                child: const Text('Back to Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================================================================
// PLACEHOLDER SCREEN
// ================================================================

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 56),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
