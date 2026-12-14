import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../data/mock_data.dart';

import '../../models/project.dart';
import '../../models/report.dart';
import '../../models/user.dart';
import '../../state/app_state.dart';
import '../../widgets/project_card.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final role = appState.selectedRole;
    final projects = _projectsForRole(appState, role);

    return Scaffold(
      backgroundColor: MMSColors.background,
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
          children: [
            _buildHeader(context, role),
            const SizedBox(height: 20),
            _buildPortfolioSummary(
              appState,
              projects,
              role,
            ),
            const SizedBox(height: 24),
            _buildProjectsSection(
              context,
              appState,
              projects,
              role,
            ),
          ],
        ),
      ),
      floatingActionButton: role == UserRole.builder
          ? FloatingActionButton.extended(
        onPressed: () {
          _showProjectCreationMessage(context);
        },
        icon: const Icon(Icons.add),
        label: const Text('New Project'),
      )
          : null,
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader(
      BuildContext context,
      UserRole? role,
      ) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My Projects',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: MMSColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _subtitleForRole(role),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: MMSColors.textSecondary,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  String _subtitleForRole(UserRole? role) {
    switch (role) {
      case UserRole.builder:
        return 'Manage the projects you are responsible for.';
      case UserRole.engineer:
        return 'View projects assigned to your engineering work.';
      case UserRole.contractor:
        return 'View projects assigned to your work.';
      case UserRole.projectManager:
        return 'Monitor your project portfolio and activity.';
      case UserRole.viewer:
        return 'View available project information and updates.';
      case null:
        return 'View available projects.';
    }
  }

  // ============================================================
  // PORTFOLIO SUMMARY
  // ============================================================

  Widget _buildPortfolioSummary(
      AppState appState,
      List<Project> projects,
      UserRole? role,
      ) {
    final visibleReports = _visibleReportsForRole(
      appState,
      projects,
      role,
    );

    final totalReports = visibleReports.length;

    final publishedReports = visibleReports
        .where(
          (report) => report.status == ReportStatus.published,
    )
        .length;

    if (role == UserRole.viewer) {
      return Row(
        children: [
          Expanded(
            child: _summaryCard(
              icon: Icons.business_outlined,
              value: '${projects.length}',
              label: 'Projects',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _summaryCard(
              icon: Icons.public_outlined,
              value: '$publishedReports',
              label: 'Updates',
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            icon: Icons.business_outlined,
            value: '${projects.length}',
            label: 'Projects',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            icon: Icons.description_outlined,
            value: '$totalReports',
            label: 'Reports',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            icon: Icons.public_outlined,
            value: '$publishedReports',
            label: 'Published',
          ),
        ),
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
        horizontal: 10,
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
            size: 20,
            color: MMSColors.navy,
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              color: MMSColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: MMSColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PROJECT LIST
  // ============================================================

  Widget _buildProjectsSection(
      BuildContext context,
      AppState appState,
      List<Project> projects,
      UserRole? role,
      ) {
    if (projects.isEmpty) {
      return _buildEmptyState(role);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Projects',
                style: TextStyle(
                  color: MMSColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${projects.length} total',
              style: const TextStyle(
                color: MMSColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...projects.map(
              (project) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _buildProjectCard(
              context,
              appState,
              project,
              role,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProjectCard(
      BuildContext context,
      AppState appState,
      Project project,
      UserRole? role,
      ) {
    final reports = _reportsForProject(
      appState,
      project.id,
      role,
    );

    final publishedCount = reports
        .where(
          (report) => report.status == ReportStatus.published,
    )
        .length;

    final pendingCount = reports.where(_isPendingReport).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProjectCard(
          project: project,
          onTap: () {
            appState.selectProject(project);

            Navigator.pushNamed(
              context,
                '/project-workspace'
            );
          },
        ),
        const SizedBox(height: 8),
        _buildProjectActivityStrip(
          role: role,
          reportCount: reports.length,
          publishedCount: publishedCount,
          pendingCount: pendingCount,
        ),
      ],
    );
  }

  Widget _buildProjectActivityStrip({
    required UserRole? role,
    required int reportCount,
    required int publishedCount,
    required int pendingCount,
  }) {
    final isViewer = role == UserRole.viewer;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: MMSColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: MMSColors.border,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _activityItem(
              icon: Icons.description_outlined,
              value: '$reportCount',
              label: 'Reports',
            ),
          ),
          _verticalDivider(),
          Expanded(
            child: _activityItem(
              icon: Icons.public_outlined,
              value: '$publishedCount',
              label: isViewer ? 'Updates' : 'Published',
            ),
          ),
          if (!isViewer) ...[
            _verticalDivider(),
            Expanded(
              child: _activityItem(
                icon: Icons.schedule_outlined,
                value: '$pendingCount',
                label: 'Pending',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _activityItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 15,
          color: MMSColors.textSecondary,
        ),
        const SizedBox(width: 5),
        Text(
          value,
          style: const TextStyle(
            color: MMSColors.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: MMSColors.textSecondary,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 24,
      color: MMSColors.border,
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState(UserRole? role) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 34),
      decoration: BoxDecoration(
        color: MMSColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: MMSColors.border,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: MMSColors.ice.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.business_outlined,
              size: 30,
              color: MMSColors.navy,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No projects available',
            style: TextStyle(
              color: MMSColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _emptyMessageForRole(role),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: MMSColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  String _emptyMessageForRole(UserRole? role) {
    switch (role) {
      case UserRole.builder:
        return 'Projects you manage will appear here.';
      case UserRole.engineer:
        return 'Projects assigned to your engineering work will appear here.';
      case UserRole.contractor:
        return 'Projects assigned to your work will appear here.';
      case UserRole.projectManager:
        return 'Projects in your portfolio will appear here.';
      case UserRole.viewer:
        return 'Projects available for viewing will appear here.';
      case null:
        return 'There are no projects available right now.';
    }
  }

  // ============================================================
  // ROLE / MEMBERSHIP FILTER
  // ============================================================

  List<Project> _projectsForRole(
      AppState appState,
      UserRole? role,
      ) {
    if (role == null) {
      return const [];
    }

    final projectIds = appState.teamMembers
        .where(
          (member) => member.role == role,
    )
        .map(
          (member) => member.projectId,
    )
        .toSet();

    return MockData.projects
        .where(
          (project) => projectIds.contains(project.id),
    )
        .toList();
  }

  // ============================================================
  // REPORT VISIBILITY
  // ============================================================

  List<Report> _reportsForProject(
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

  List<Report> _visibleReportsForRole(
      AppState appState,
      List<Project> projects,
      UserRole? role,
      ) {
    final reports = <Report>[];

    for (final project in projects) {
      reports.addAll(
        _reportsForProject(
          appState,
          project.id,
          role,
        ),
      );
    }

    return reports;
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

  // ============================================================
  // PROJECT CREATION PLACEHOLDER
  // ============================================================

  void _showProjectCreationMessage(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: MMSColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              20,
              20,
              24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: MMSColors.ice.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.add_business_outlined,
                        color: MMSColors.navy,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Create New Project',
                        style: TextStyle(
                          color: MMSColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Project creation is not connected to a backend yet. '
                      'The current demo uses the existing project data.',
                  style: TextStyle(
                    color: MMSColors.textSecondary,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}