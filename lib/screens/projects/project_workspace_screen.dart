import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../models/project.dart';
import '../../models/report.dart';
import '../../models/user.dart';
import '../../state/app_state.dart';

class ProjectWorkspaceScreen extends StatelessWidget {
  const ProjectWorkspaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final project = appState.selectedProject;
    final role = appState.selectedRole;

    if (project == null) {
      return Scaffold(
        backgroundColor: MMSColors.background,
        appBar: AppBar(
          title: const Text('Project Workspace'),
        ),
        body: SafeArea(
          child: _buildProjectNotFound(context),
        ),
      );
    }

    final reports = _visibleReportsForRole(
      appState,
      project.id,
      role,
    );

    final team = appState.teamMembersForProject(project.id);

    return Scaffold(
      backgroundColor: MMSColors.background,
      appBar: AppBar(
        title: const Text('Project Workspace'),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () async {
            await Future<void>.delayed(
              const Duration(milliseconds: 250),
            );
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              _buildProjectHeader(
                project,
                reports,
                team.length,
              ),
              const SizedBox(height: 16),
              _buildSummary(
                reports,
                team.length,
                role,
              ),
              const SizedBox(height: 20),
              _buildProjectDetails(
                project,
                role,
              ),
              const SizedBox(height: 20),
              _buildReportsOverview(
                context,
                reports,
                role,
              ),
              const SizedBox(height: 20),
              _buildTeamOverview(
                context,
                team.length,
                role,
              ),
              const SizedBox(height: 20),
              _buildQuickActions(
                context,
                role,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // PROJECT REPORT VISIBILITY
  // ============================================================

  List<Report> _visibleReportsForRole(
      AppState appState,
      String projectId,
      UserRole? role,
      ) {
    final reports = appState.reportsForProject(projectId);

    if (role == UserRole.viewer) {
      return reports
          .where(
            (report) => report.status == ReportStatus.published,
      )
          .toList();
    }

    return reports;
  }

  // ============================================================
  // PROJECT HEADER
  // ============================================================

  Widget _buildProjectHeader(
      Project project,
      List<Report> reports,
      int teamCount,
      ) {
    final publishedCount = reports
        .where(
          (report) => report.status == ReportStatus.published,
    )
        .length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: MMSColors.navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.business_outlined,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const Spacer(),
              _headerBadge(
                icon: Icons.article_outlined,
                label: '$publishedCount published',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            project.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 17,
                color: Colors.white70,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  project.location,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          if (project.description.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              project.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              _headerStat(
                Icons.description_outlined,
                '${reports.length}',
                'Reports',
              ),
              const SizedBox(width: 18),
              _headerStat(
                Icons.groups_outlined,
                '$teamCount',
                'Team',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerBadge({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: Colors.white70,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerStat(
      IconData icon,
      String value,
      String label,
      ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.white70,
        ),
        const SizedBox(width: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SUMMARY
  // ============================================================

  Widget _buildSummary(
      List<Report> reports,
      int teamCount,
      UserRole? role,
      ) {
    final pendingCount = reports.where(_isPendingReport).length;

    final publishedCount = reports
        .where(
          (report) => report.status == ReportStatus.published,
    )
        .length;

    final withdrawnCount = role == UserRole.viewer
        ? 0
        : reports
        .where(
          (report) => report.status == ReportStatus.withdrawn,
    )
        .length;

    if (role == UserRole.viewer) {
      return Row(
        children: [
          Expanded(
            child: _summaryCard(
              icon: Icons.description_outlined,
              value: '${reports.length}',
              label: 'Updates',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _summaryCard(
              icon: Icons.public_outlined,
              value: '$publishedCount',
              label: 'Published',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _summaryCard(
              icon: Icons.groups_outlined,
              value: '$teamCount',
              label: 'Team',
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            icon: Icons.description_outlined,
            value: '${reports.length}',
            label: 'Reports',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard(
            icon: Icons.schedule_outlined,
            value: '$pendingCount',
            label: 'Pending',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard(
            icon: Icons.public_outlined,
            value: '$publishedCount',
            label: 'Published',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard(
            icon: Icons.groups_outlined,
            value: '$teamCount',
            label: 'Team',
          ),
        ),
        if (withdrawnCount > 0) ...[
          const SizedBox(width: 8),
          Expanded(
            child: _summaryCard(
              icon: Icons.visibility_off_outlined,
              value: '$withdrawnCount',
              label: 'Withdrawn',
            ),
          ),
        ],
      ],
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 88,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: MMSColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: MMSColors.border,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 18,
            color: MMSColors.navy,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: MMSColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: MMSColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PROJECT DETAILS
  // ============================================================

  Widget _buildProjectDetails(
      Project project,
      UserRole? role,
      ) {
    return _sectionCard(
      title: 'Project Details',
      icon: Icons.info_outline,
      child: Column(
        children: [
          _infoRow(
            Icons.location_on_outlined,
            'Location',
            project.location,
          ),
          const SizedBox(height: 14),
          _infoRow(
            Icons.description_outlined,
            'Description',
            project.description,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // REPORTS OVERVIEW
  // ============================================================

  Widget _buildReportsOverview(
      BuildContext context,
      List<Report> reports,
      UserRole? role,
      ) {
    final recentReports = [...reports]
      ..sort(
            (a, b) => b.createdAt.compareTo(a.createdAt),
      );

    final visibleReports = recentReports.take(3).toList();

    return _sectionCard(
      title: role == UserRole.viewer ? 'Construction Updates' : 'Reports',
      icon: Icons.description_outlined,
      trailing: TextButton(
        onPressed: () {
          Navigator.pushNamed(
            context,
            '/reports',
          );
        },
        child: const Text('View All'),
      ),
      child: reports.isEmpty
          ? _emptyState(
        icon: Icons.description_outlined,
        title: role == UserRole.viewer
            ? 'No updates yet'
            : 'No reports yet',
        description: role == UserRole.viewer
            ? 'Published construction updates for this project will appear here.'
            : 'Reports submitted for this project will appear here.',
      )
          : Column(
        children: [
          for (var index = 0;
          index < visibleReports.length;
          index++) ...[
            _reportPreviewTile(
              context,
              visibleReports[index],
              role,
            ),
            if (index < visibleReports.length - 1)
              const Divider(
                height: 18,
                color: MMSColors.border,
              ),
          ],
        ],
      ),
    );
  }

  Widget _reportPreviewTile(
      BuildContext context,
      Report report,
      UserRole? role,
      ) {
    final status = _statusPresentation(report.status);

    final canOpen = role != UserRole.viewer ||
        report.status == ReportStatus.published;

    return InkWell(
      onTap: canOpen
          ? () {
        Navigator.pushNamed(
          context,
          '/reports/${report.id}',
        );
      }
          : null,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 4,
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: status.backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(
                status.icon,
                size: 20,
                color: status.foregroundColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: MMSColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    role == UserRole.viewer
                        ? 'Construction Update'
                        : '${report.id} • ${status.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: MMSColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              canOpen
                  ? Icons.chevron_right
                  : Icons.lock_outline,
              size: 19,
              color: MMSColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // TEAM OVERVIEW
  // ============================================================

  Widget _buildTeamOverview(
      BuildContext context,
      int teamCount,
      UserRole? role,
      ) {
    final canOpenTeam = role == UserRole.builder ||
        role == UserRole.projectManager;

    return _sectionCard(
      title: 'Project Team',
      icon: Icons.groups_outlined,
      trailing: canOpenTeam
          ? TextButton(
        onPressed: () {
          Navigator.pushNamed(
            context,
            '/team',
          );
        },
        child: const Text('Manage'),
      )
          : null,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: MMSColors.ice.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.groups_outlined,
              color: MMSColors.navy,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              teamCount == 0
                  ? 'No team members assigned to this project.'
                  : '$teamCount team member${teamCount == 1 ? '' : 's'} assigned to this project.',
              style: const TextStyle(
                color: MMSColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // QUICK ACTIONS
  // ============================================================

  Widget _buildQuickActions(
      BuildContext context,
      UserRole? role,
      ) {
    final actions = <_WorkspaceAction>[
      const _WorkspaceAction(
        title: 'View Reports',
        description:
        'Review project reports and reporting activity.',
        icon: Icons.description_outlined,
        route: '/reports',
      ),
    ];

    switch (role) {
      case UserRole.builder:
        actions.add(
          const _WorkspaceAction(
            title: 'Builder Review',
            description:
            'Review reports awaiting builder action.',
            icon: Icons.fact_check_outlined,
            route: '/builder-review',
          ),
        );
        actions.add(
          const _WorkspaceAction(
            title: 'Team',
            description:
            'Manage the people assigned to this project.',
            icon: Icons.groups_outlined,
            route: '/team',
          ),
        );
        break;

      case UserRole.engineer:
        actions.add(
          const _WorkspaceAction(
            title: 'Engineer Review',
            description:
            'Review contractor submissions and site evidence.',
            icon: Icons.rate_review_outlined,
            route: '/engineer-review',
          ),
        );
        break;

      case UserRole.contractor:
        actions.add(
          const _WorkspaceAction(
            title: 'Add Site Report',
            description:
                'Capture a site photo with its current GPS location.',
            icon: Icons.add_a_photo_outlined,
            route: '/geo-tagged-report',
          ),
        );
        actions.add(
          const _WorkspaceAction(
            title: 'My Reports',
            description:
            'Track submitted reports and required revisions.',
            icon: Icons.upload_file_outlined,
            route: '/contractor-reports',
          ),
        );
        break;

      case UserRole.projectManager:
        actions.add(
          const _WorkspaceAction(
            title: 'Planning',
            description:
            'Monitor project planning and delivery activity.',
            icon: Icons.calendar_month_outlined,
            route: '/planning',
          ),
        );
        actions.add(
          const _WorkspaceAction(
            title: 'Team',
            description:
            'View and manage the project team.',
            icon: Icons.groups_outlined,
            route: '/team',
          ),
        );
        break;

      case UserRole.viewer:
        actions.add(
          const _WorkspaceAction(
            title: 'Planning',
            description:
            'View available project planning information.',
            icon: Icons.calendar_month_outlined,
            route: '/planning',
          ),
        );
        break;

      case null:
        break;
    }

    return _sectionCard(
      title: 'Quick Actions',
      icon: Icons.flash_on_outlined,
      child: Column(
        children: [
          for (var index = 0; index < actions.length; index++) ...[
            _buildActionTile(
              context,
              actions[index],
            ),
            if (index < actions.length - 1)
              const Divider(
                height: 1,
                color: MMSColors.border,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionTile(
      BuildContext context,
      _WorkspaceAction action,
      ) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          action.route,
        );
      },
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 4,
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: MMSColors.ice.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: Icon(
                action.icon,
                color: MMSColors.navy,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    action.title,
                    style: const TextStyle(
                      color: MMSColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    action.description,
                    style: const TextStyle(
                      color: MMSColors.textSecondary,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right,
              color: MMSColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SHARED UI
  // ============================================================

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MMSColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: MMSColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: MMSColors.navy,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: MMSColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _infoRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 19,
          color: MMSColors.textSecondary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: MMSColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value.trim().isEmpty ? 'Not provided' : value,
                style: const TextStyle(
                  color: MMSColors.textPrimary,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 34,
            color: MMSColors.textSecondary,
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: MMSColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: MMSColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectNotFound(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.business_outlined,
              size: 48,
              color: MMSColors.textSecondary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Project Not Found',
              style: TextStyle(
                color: MMSColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Select a project from My Projects to open its workspace.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: MMSColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to Projects'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // STATUS
  // ============================================================

  _StatusPresentation _statusPresentation(
      ReportStatus status,
      ) {
    switch (status) {
      case ReportStatus.engineerReview:
        return const _StatusPresentation(
          label: 'Engineer Review',
          icon: Icons.rate_review_outlined,
          foregroundColor: MMSColors.warning,
          backgroundColor: Color(0xFFFFF4D8),
        );

      case ReportStatus.builderReview:
        return const _StatusPresentation(
          label: 'Builder Review',
          icon: Icons.fact_check_outlined,
          foregroundColor: MMSColors.navy,
          backgroundColor: MMSColors.ice,
        );

      case ReportStatus.approved:
        return const _StatusPresentation(
          label: 'Approved',
          icon: Icons.check_circle_outline,
          foregroundColor: MMSColors.success,
          backgroundColor: Color(0xFFE8F7EF),
        );

      case ReportStatus.readyToPublish:
        return const _StatusPresentation(
          label: 'Ready to Publish',
          icon: Icons.publish_outlined,
          foregroundColor: MMSColors.navy,
          backgroundColor: MMSColors.ice,
        );

      case ReportStatus.published:
        return const _StatusPresentation(
          label: 'Published',
          icon: Icons.public_outlined,
          foregroundColor: MMSColors.success,
          backgroundColor: Color(0xFFE8F7EF),
        );

      case ReportStatus.withdrawn:
        return const _StatusPresentation(
          label: 'Withdrawn',
          icon: Icons.visibility_off_outlined,
          foregroundColor: MMSColors.danger,
          backgroundColor: Color(0xFFFCEBEC),
        );

      case ReportStatus.contractorRevision:
        return const _StatusPresentation(
          label: 'Contractor Revision',
          icon: Icons.edit_note_outlined,
          foregroundColor: MMSColors.danger,
          backgroundColor: Color(0xFFFCEBEC),
        );

      case ReportStatus.engineerRevision:
        return const _StatusPresentation(
          label: 'Engineer Revision',
          icon: Icons.replay_outlined,
          foregroundColor: MMSColors.danger,
          backgroundColor: Color(0xFFFCEBEC),
        );
    }
  }

  bool _isPendingReport(Report report) {
    switch (report.status) {
      case ReportStatus.engineerReview:
      case ReportStatus.builderReview:
      case ReportStatus.contractorRevision:
      case ReportStatus.engineerRevision:
      case ReportStatus.readyToPublish:
        return true;

      case ReportStatus.approved:
      case ReportStatus.published:
      case ReportStatus.withdrawn:
        return false;
    }
  }
}

// ============================================================
// SUPPORTING CLASSES
// ============================================================

class _WorkspaceAction {
  final String title;
  final String description;
  final IconData icon;
  final String route;

  const _WorkspaceAction({
    required this.title,
    required this.description,
    required this.icon,
    required this.route,
  });
}

class _StatusPresentation {
  final String label;
  final IconData icon;
  final Color foregroundColor;
  final Color backgroundColor;

  const _StatusPresentation({
    required this.label,
    required this.icon,
    required this.foregroundColor,
    required this.backgroundColor,
  });
}