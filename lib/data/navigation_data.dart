import 'package:flutter/material.dart';

import '../models/user.dart';

class NavDestination {
  final String route;
  final String label;
  final IconData icon;

  const NavDestination({
    required this.route,
    required this.label,
    required this.icon,
  });
}

class NavigationData {
  // ============================================================
  // MAIN ROUTES
  // ============================================================

  static const String dashboard = '/dashboard';
  static const String planning = '/planning';
  static const String team = '/team';
  static const String projects = '/projects';
  static const String resources = '/resources';
  static const String reports = '/reports';

  // ============================================================
  // WORKFLOW ROUTES
  // ============================================================

  static const String engineerReview = '/engineer-review';
  static const String builderReview = '/builder-review';
  static const String contractorReports = '/contractor-reports';
  static const String geoTaggedReport = '/geo-tagged-report';

  // ============================================================
  // CURRENT WEB PLACEHOLDER ROUTES
  // ============================================================

  static const String queries = '/queries';
  static const String notifications = '/notifications';
  static const String audit = '/audit';
  static const String settings = '/settings';

  // ============================================================
  // ROLE NAVIGATION
  // ============================================================

  static List<NavDestination> getDestinationsForRole(UserRole role) {
    switch (role) {
      case UserRole.builder:
        return const [
          NavDestination(
            route: dashboard,
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
          ),
          NavDestination(
            route: planning,
            label: 'Planning',
            icon: Icons.event_note_outlined,
          ),
          NavDestination(
            route: team,
            label: 'Team',
            icon: Icons.group_outlined,
          ),
          NavDestination(
            route: projects,
            label: 'Projects',
            icon: Icons.assignment_outlined,
          ),
          NavDestination(
            route: resources,
            label: 'Resources',
            icon: Icons.inventory_2_outlined,
          ),
          NavDestination(
            route: builderReview,
            label: 'Builder Review',
            icon: Icons.rate_review_outlined,
          ),
          NavDestination(
            route: reports,
            label: 'Reports',
            icon: Icons.description_outlined,
          ),
          NavDestination(
            route: queries,
            label: 'Queries',
            icon: Icons.question_answer_outlined,
          ),
        ];

      case UserRole.engineer:
        return const [
          NavDestination(
            route: dashboard,
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
          ),
          NavDestination(
            route: planning,
            label: 'Planning',
            icon: Icons.event_note_outlined,
          ),
          NavDestination(
            route: resources,
            label: 'Resources',
            icon: Icons.inventory_2_outlined,
          ),
          NavDestination(
            route: engineerReview,
            label: 'Engineer Review',
            icon: Icons.engineering_outlined,
          ),
          NavDestination(
            route: reports,
            label: 'Reports',
            icon: Icons.description_outlined,
          ),
          NavDestination(
            route: queries,
            label: 'Queries',
            icon: Icons.question_answer_outlined,
          ),
        ];

      case UserRole.contractor:
        return const [
          NavDestination(
            route: dashboard,
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
          ),
          NavDestination(
            route: projects,
            label: 'Projects',
            icon: Icons.assignment_outlined,
          ),
          NavDestination(
            route: resources,
            label: 'Resources',
            icon: Icons.inventory_2_outlined,
          ),
          NavDestination(
            route: contractorReports,
            label: 'My Reports',
            icon: Icons.history_edu_outlined,
          ),
          NavDestination(
            route: queries,
            label: 'Queries',
            icon: Icons.question_answer_outlined,
          ),
        ];

      case UserRole.projectManager:
        return const [
          NavDestination(
            route: dashboard,
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
          ),
          NavDestination(
            route: planning,
            label: 'Planning',
            icon: Icons.event_note_outlined,
          ),
          NavDestination(
            route: team,
            label: 'Team',
            icon: Icons.group_outlined,
          ),
          NavDestination(
            route: projects,
            label: 'Projects',
            icon: Icons.assignment_outlined,
          ),
          NavDestination(
            route: resources,
            label: 'Resources',
            icon: Icons.inventory_2_outlined,
          ),
          NavDestination(
            route: reports,
            label: 'Reports',
            icon: Icons.description_outlined,
          ),
          NavDestination(
            route: queries,
            label: 'Queries',
            icon: Icons.question_answer_outlined,
          ),
        ];

      case UserRole.viewer:
        return const [
          NavDestination(
            route: dashboard,
            label: 'Dashboard',
            icon: Icons.dashboard_outlined,
          ),
          NavDestination(
            route: projects,
            label: 'Projects',
            icon: Icons.assignment_outlined,
          ),
          NavDestination(
            route: resources,
            label: 'Resources',
            icon: Icons.inventory_2_outlined,
          ),
          NavDestination(
            route: planning,
            label: 'Overview',
            icon: Icons.view_timeline_outlined,
          ),
          NavDestination(
            route: reports,
            label: 'Reports',
            icon: Icons.description_outlined,
          ),
          NavDestination(
            route: queries,
            label: 'Queries',
            icon: Icons.question_answer_outlined,
          ),
        ];
    }
  }

  // ============================================================
  // SECONDARY / GLOBAL NAVIGATION
  // ============================================================

  static List<NavDestination> getSecondaryDestinations() {
    return const [
      NavDestination(
        route: notifications,
        label: 'Notifications',
        icon: Icons.notifications_outlined,
      ),
      NavDestination(
        route: audit,
        label: 'Audit',
        icon: Icons.history_outlined,
      ),
      NavDestination(
        route: settings,
        label: 'Settings',
        icon: Icons.settings_outlined,
      ),
    ];
  }
}
