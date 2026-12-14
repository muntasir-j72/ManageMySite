import '../models/user.dart';

class AppAccessControl {
  static bool canAccessRoute(String? route, UserRole role) {
    if (route == null || route.isEmpty) {
      return false;
    }

    if (route == '/' || route == '/login') {
      return true;
    }

    final normalizedRoute = route.startsWith('/') ? route : '/$route';

    switch (normalizedRoute) {
      case '/dashboard':
      case '/projects':
      case '/reports':
      case '/queries':
      case '/notifications':
      case '/audit':
      case '/settings':
      case '/project-workspace':
        return true;
      case '/planning':
        return role == UserRole.builder ||
            role == UserRole.engineer ||
            role == UserRole.projectManager ||
            role == UserRole.viewer;
      case '/team':
        return role == UserRole.builder || role == UserRole.projectManager;
      case '/engineer-review':
        return role == UserRole.engineer;
      case '/builder-review':
        return role == UserRole.builder;
      case '/contractor-reports':
      case '/geo-tagged-report':
        return role == UserRole.contractor;
      default:
        return false;
    }
  }

  static bool canAccessProject(
    UserRole? role, {
    required String projectId,
    required String? assignedProjectId,
  }) {
    if (role == null || projectId.isEmpty) {
      return false;
    }

    if (assignedProjectId == null || assignedProjectId.isEmpty) {
      return false;
    }

    return projectId == assignedProjectId;
  }
}
