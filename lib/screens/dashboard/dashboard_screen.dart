import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../data/mock_data.dart';
import '../../data/navigation_data.dart';
import '../../models/project.dart';
import '../../models/report.dart';
import '../../models/user.dart';
import '../../state/app_state.dart';
import '../../widgets/dashboard/metric_card.dart';

class DashboardScreen extends StatelessWidget {
  final UserRole role;

  const DashboardScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final projects = _projectsForRole(context);
    final reports = _reportsForRole(context, projects);
    final isContractor = role == UserRole.contractor;

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = constraints.maxWidth < 360 ? 12.0 : 18.0;
        final sectionGap = isContractor ? 20.0 : 28.0;
        final contentMaxWidth = constraints.maxWidth > 600
            ? 600.0
            : double.infinity;

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: contentMaxWidth),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                isContractor ? 16 : 20,
                horizontalPadding,
                28,
              ),
              children: [
                _buildHeader(context),
                SizedBox(height: isContractor ? 16 : 20),
                _buildQuickActions(context),
                SizedBox(height: isContractor ? 20 : 24),
                _buildMetricsGrid(context, projects, reports),
                SizedBox(height: sectionGap),
                _buildProjectsSection(context, projects),
                SizedBox(height: sectionGap),
                _buildActivitySection(context, reports),
                if (role == UserRole.projectManager) ...[
                  const SizedBox(height: 28),
                  _buildMonitoringSection(context, reports),
                ],
                if (role == UserRole.viewer) ...[
                  const SizedBox(height: 28),
                  _buildViewerUpdatesSection(context, reports),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back,',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: MMSColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _displayName(),
          style: theme.textTheme.headlineSmall?.copyWith(
            color: MMSColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _dashboardSubtitle(),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: MMSColors.textSecondary,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  String _displayName() {
    switch (role) {
      case UserRole.builder:
        return 'John Builder';
      case UserRole.engineer:
        return 'Alice Engineer';
      case UserRole.contractor:
        return 'Charlie Contractor';
      case UserRole.projectManager:
        return 'Bob Manager';
      case UserRole.viewer:
        return 'David Viewer';
    }
  }

  String _dashboardSubtitle() {
    switch (role) {
      case UserRole.builder:
        return 'Overview of your projects, reviews and reports.';
      case UserRole.engineer:
        return 'Review project activity and reports requiring attention.';
      case UserRole.contractor:
        return 'View your projects and submitted reports.';
      case UserRole.projectManager:
        return 'Monitor projects, planning and team activity.';
      case UserRole.viewer:
        return 'View project information, planning and published updates.';
    }
  }

  // ============================================================
  // QUICK ACTIONS
  // ============================================================

  Widget _buildQuickActions(BuildContext context) {
    final actions = <_DashboardAction>[
      const _DashboardAction(
        label: 'Projects',
        icon: Icons.assignment_outlined,
        route: NavigationData.projects,
      ),
    ];

    switch (role) {
      case UserRole.builder:
        actions.addAll([
          const _DashboardAction(
            label: 'Resources',
            icon: Icons.inventory_2_outlined,
            route: NavigationData.resources,
          ),
          const _DashboardAction(
            label: 'Builder Review',
            icon: Icons.rate_review_outlined,
            route: NavigationData.builderReview,
          ),
          const _DashboardAction(
            label: 'Reports',
            icon: Icons.description_outlined,
            route: NavigationData.reports,
          ),
          const _DashboardAction(
            label: 'Team',
            icon: Icons.groups_outlined,
            route: NavigationData.team,
          ),
        ]);
        break;

      case UserRole.engineer:
        actions.addAll([
          const _DashboardAction(
            label: 'Engineer Review',
            icon: Icons.engineering_outlined,
            route: NavigationData.engineerReview,
          ),
          const _DashboardAction(
            label: 'Reports',
            icon: Icons.description_outlined,
            route: NavigationData.reports,
          ),
        ]);
        break;

      case UserRole.contractor:
        actions.add(
          const _DashboardAction(
            label: 'My Reports',
            icon: Icons.history_edu_outlined,
            route: NavigationData.contractorReports,
          ),
        );
        actions.add(
          const _DashboardAction(
            label: 'Capture Site Report',
            icon: Icons.camera_alt_outlined,
            route: NavigationData.geoTaggedReport,
            requiresProjectSelection: true,
            prominent: true,
          ),
        );
        break;

      case UserRole.projectManager:
        actions.addAll([
          const _DashboardAction(
            label: 'Planning',
            icon: Icons.event_note_outlined,
            route: NavigationData.planning,
          ),
          const _DashboardAction(
            label: 'Team',
            icon: Icons.group_outlined,
            route: NavigationData.team,
          ),
          const _DashboardAction(
            label: 'Reports',
            icon: Icons.description_outlined,
            route: NavigationData.reports,
          ),
        ]);
        break;

      case UserRole.viewer:
        actions.addAll([
          const _DashboardAction(
            label: 'Project Overview',
            icon: Icons.view_timeline_outlined,
            route: NavigationData.planning,
          ),
          const _DashboardAction(
            label: 'Reports',
            icon: Icons.description_outlined,
            route: NavigationData.reports,
          ),
        ]);
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick actions',
          style: TextStyle(
            color: MMSColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 12.0;
            final cardWidth = (constraints.maxWidth - spacing) / 2;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: actions.map((action) {
                return SizedBox(
                  width: action.prominent ? constraints.maxWidth : cardWidth,
                  height: 88,
                  child: _QuickActionCard(
                    action: action,
                    onTap: () {
                      if (action.requiresProjectSelection) {
                        _selectProjectForSiteReport(context);
                        return;
                      }
                      Navigator.pushNamed(context, action.route);
                    },
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Future<void> _selectProjectForSiteReport(BuildContext context) async {
    final projects = _projectsForRole(context);

    if (projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No assigned projects are available for a site report.',
          ),
        ),
      );
      return;
    }

    final appState = context.read<AppState>();
    if (projects.length == 1) {
      appState.selectProject(projects.single);
      Navigator.pushNamed(context, NavigationData.geoTaggedReport);
      return;
    }

    final project = await showModalBottomSheet<Project>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Select a project',
                style: Theme.of(sheetContext).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            for (final project in projects)
              ListTile(
                leading: const Icon(
                  Icons.business_outlined,
                  color: MMSColors.navy,
                ),
                title: Text(project.name),
                subtitle: Text(project.location),
                onTap: () => Navigator.pop(sheetContext, project),
              ),
          ],
        ),
      ),
    );

    if (project == null || !context.mounted) return;
    appState.selectProject(project);
    Navigator.pushNamed(context, NavigationData.geoTaggedReport);
  }

  // ============================================================
  // METRICS
  // ============================================================

  Widget _buildMetricsGrid(
    BuildContext context,
    List<Project> projects,
    List<Report> reports,
  ) {
    final metrics = _buildMetrics(projects: projects, reports: reports);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: role == UserRole.contractor ? 136 : null,
        childAspectRatio: metrics.length <= 3 ? 1.55 : 1.45,
      ),
      itemBuilder: (context, index) {
        final metric = metrics[index];

        return MetricCard(
          title: metric.title,
          value: metric.value,
          icon: metric.icon,
          color: metric.color,
        );
      },
    );
  }

  List<_DashboardMetric> _buildMetrics({
    required List<Project> projects,
    required List<Report> reports,
  }) {
    final engineerReviewCount = reports
        .where((report) => report.status == ReportStatus.engineerReview)
        .length;

    final builderReviewCount = reports
        .where((report) => report.status == ReportStatus.builderReview)
        .length;

    final readyToPublishCount = reports
        .where((report) => report.status == ReportStatus.readyToPublish)
        .length;

    final publishedCount = reports
        .where((report) => report.status == ReportStatus.published)
        .length;

    final approvedCount = reports
        .where((report) => report.status == ReportStatus.approved)
        .length;

    final revisionCount = reports
        .where(
          (report) =>
              report.status == ReportStatus.contractorRevision ||
              report.status == ReportStatus.engineerRevision,
        )
        .length;

    final pendingCount =
        engineerReviewCount + builderReviewCount + readyToPublishCount;

    switch (role) {
      case UserRole.builder:
        return [
          _DashboardMetric(
            title: 'Projects',
            value: projects.length.toString(),
            icon: Icons.assignment_outlined,
            color: MMSColors.navy,
          ),
          _DashboardMetric(
            title: 'Pending Review',
            value: pendingCount.toString(),
            icon: Icons.pending_actions_outlined,
            color: MMSColors.warning,
          ),
          _DashboardMetric(
            title: 'Published',
            value: publishedCount.toString(),
            icon: Icons.public_outlined,
            color: MMSColors.success,
          ),
          _DashboardMetric(
            title: 'Reports',
            value: reports.length.toString(),
            icon: Icons.description_outlined,
            color: MMSColors.navy,
          ),
        ];

      case UserRole.engineer:
        return [
          _DashboardMetric(
            title: 'Projects',
            value: projects.length.toString(),
            icon: Icons.assignment_outlined,
            color: MMSColors.navy,
          ),
          _DashboardMetric(
            title: 'Review Queue',
            value: engineerReviewCount.toString(),
            icon: Icons.pending_actions_outlined,
            color: MMSColors.warning,
          ),
          _DashboardMetric(
            title: 'Reviewed',
            value: (builderReviewCount + approvedCount).toString(),
            icon: Icons.rate_review_outlined,
            color: MMSColors.navy,
          ),
          _DashboardMetric(
            title: 'Published',
            value: publishedCount.toString(),
            icon: Icons.public_outlined,
            color: MMSColors.success,
          ),
        ];

      case UserRole.contractor:
        final underReviewCount = reports
            .where(
              (report) =>
                  report.status == ReportStatus.engineerReview ||
                  report.status == ReportStatus.builderReview,
            )
            .length;

        return [
          _DashboardMetric(
            title: 'Projects',
            value: projects.length.toString(),
            icon: Icons.assignment_outlined,
            color: MMSColors.navy,
          ),
          _DashboardMetric(
            title: 'My Reports',
            value: reports.length.toString(),
            icon: Icons.description_outlined,
            color: MMSColors.navy,
          ),
          _DashboardMetric(
            title: 'In Review',
            value: underReviewCount.toString(),
            icon: Icons.pending_actions_outlined,
            color: MMSColors.warning,
          ),
          _DashboardMetric(
            title: 'Revisions',
            value: revisionCount.toString(),
            icon: Icons.replay_outlined,
            color: MMSColors.danger,
          ),
        ];

      case UserRole.projectManager:
        return [
          _DashboardMetric(
            title: 'Projects',
            value: projects.length.toString(),
            icon: Icons.assignment_outlined,
            color: MMSColors.navy,
          ),
          _DashboardMetric(
            title: 'Team',
            value: _teamCount(projects).toString(),
            icon: Icons.group_outlined,
            color: MMSColors.navy,
          ),
          _DashboardMetric(
            title: 'Reports',
            value: reports.length.toString(),
            icon: Icons.description_outlined,
            color: MMSColors.navy,
          ),
          _DashboardMetric(
            title: 'Awaiting Action',
            value: pendingCount.toString(),
            icon: Icons.pending_actions_outlined,
            color: MMSColors.warning,
          ),
        ];

      case UserRole.viewer:
        return [
          _DashboardMetric(
            title: 'Projects',
            value: projects.length.toString(),
            icon: Icons.assignment_outlined,
            color: MMSColors.navy,
          ),
          _DashboardMetric(
            title: 'Published Updates',
            value: publishedCount.toString(),
            icon: Icons.public_outlined,
            color: MMSColors.success,
          ),
          _DashboardMetric(
            title: 'Reports',
            value: publishedCount.toString(),
            icon: Icons.description_outlined,
            color: MMSColors.navy,
          ),
        ];
    }
  }

  // ============================================================
  // PROJECTS
  // ============================================================

  Widget _buildProjectsSection(BuildContext context, List<Project> projects) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          'Active Projects',
          actionLabel: 'View all',
          onAction: () {
            Navigator.pushNamed(context, NavigationData.projects);
          },
        ),
        const SizedBox(height: 4),
        if (projects.isEmpty)
          const _EmptySection(
            icon: Icons.assignment_outlined,
            message: 'No projects are currently assigned.',
          )
        else
          ...projects
              .take(3)
              .map(
                (project) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: MMSColors.border),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: MMSColors.ice.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.business_outlined,
                        color: MMSColors.navy,
                      ),
                    ),
                    title: Text(
                      project.name,
                      style: const TextStyle(
                        color: MMSColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        project.location,
                        style: const TextStyle(color: MMSColors.textSecondary),
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: MMSColors.textSecondary,
                    ),
                    onTap: () {
                      context.read<AppState>().selectProject(project);

                      Navigator.pushNamed(context, NavigationData.projects);
                    },
                  ),
                ),
              ),
      ],
    );
  }

  // ============================================================
  // ACTIVITY
  // ============================================================

  Widget _buildActivitySection(BuildContext context, List<Report> reports) {
    final activityReports = [...reports]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final visibleReports = activityReports.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          role == UserRole.viewer ? 'Published Updates' : 'Recent Activity',
          actionLabel: 'View reports',
          onAction: () {
            Navigator.pushNamed(context, NavigationData.reports);
          },
        ),
        const SizedBox(height: 4),
        if (visibleReports.isEmpty)
          _EmptySection(
            icon: Icons.history_outlined,
            message: role == UserRole.viewer
                ? 'No published updates yet.'
                : 'No recent report activity.',
          )
        else
          ...visibleReports.map((report) => _activityCard(context, report)),
      ],
    );
  }

  Widget _activityCard(BuildContext context, Report report) {
    final isViewer = role == UserRole.viewer;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: MMSColors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: _getStatusIcon(report.status),
        title: Text(
          report.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: MMSColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(
            isViewer
                ? _viewerActivityText(report)
                : _statusLabel(report.status),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: MMSColors.textSecondary,
              height: 1.35,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: MMSColors.textSecondary,
        ),
        onTap: () {
          Navigator.pushNamed(context, '/reports/${report.id}');
        },
      ),
    );
  }

  String _viewerActivityText(Report report) {
    if (report.location.trim().isNotEmpty) {
      return '${report.location} • Published update';
    }

    return 'Published update';
  }

  // ============================================================
  // PROJECT MANAGER MONITORING
  // ============================================================

  Widget _buildMonitoringSection(BuildContext context, List<Report> reports) {
    final awaitingAction = reports.where(_requiresAction).length;

    final revisionCount = reports
        .where(
          (report) =>
              report.status == ReportStatus.contractorRevision ||
              report.status == ReportStatus.engineerRevision,
        )
        .length;

    final publishedCount = reports
        .where((report) => report.status == ReportStatus.published)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          'Project Monitoring',
          actionLabel: 'View reports',
          onAction: () {
            Navigator.pushNamed(context, NavigationData.reports);
          },
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MMSColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: MMSColors.border),
          ),
          child: Column(
            children: [
              _monitoringRow(
                icon: Icons.pending_actions_outlined,
                label: 'Awaiting action',
                value: '$awaitingAction',
              ),
              const Divider(height: 22, color: MMSColors.border),
              _monitoringRow(
                icon: Icons.replay_outlined,
                label: 'Reports requiring revision',
                value: '$revisionCount',
              ),
              const Divider(height: 22, color: MMSColors.border),
              _monitoringRow(
                icon: Icons.public_outlined,
                label: 'Published reports',
                value: '$publishedCount',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _monitoringRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 19, color: MMSColors.navy),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: MMSColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: MMSColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // VIEWER UPDATES
  // ============================================================

  Widget _buildViewerUpdatesSection(
    BuildContext context,
    List<Report> reports,
  ) {
    final publishedReports = reports
        .where((report) => report.status == ReportStatus.published)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          context,
          'Construction Updates',
          actionLabel: 'View all',
          onAction: () {
            Navigator.pushNamed(context, NavigationData.reports);
          },
        ),
        const SizedBox(height: 4),
        if (publishedReports.isEmpty)
          const _EmptySection(
            icon: Icons.public_outlined,
            message: 'No published construction updates yet.',
          )
        else
          ...publishedReports
              .take(3)
              .map((report) => _viewerUpdateCard(context, report)),
      ],
    );
  }

  Widget _viewerUpdateCard(BuildContext context, Report report) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: MMSColors.border),
      ),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, '/reports/${report.id}');
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildReportThumbnail(report),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F7EF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Published',
                        style: TextStyle(
                          color: MMSColors.success,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      report.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: MMSColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      report.location.trim().isEmpty
                          ? 'Construction update'
                          : report.location,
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
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: MMSColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportThumbnail(Report report) {
    if (report.photos.isEmpty) {
      return Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: MMSColors.ice.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: const Icon(
          Icons.photo_outlined,
          color: MMSColors.navy,
          size: 26,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        report.photos.first.url,
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 72,
            height: 72,
            color: MMSColors.ice.withValues(alpha: 0.5),
            alignment: Alignment.center,
            child: const Icon(
              Icons.broken_image_outlined,
              color: MMSColors.textSecondary,
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // HELPERS
  // ============================================================

  Widget _buildSectionHeader(
    BuildContext context,
    String title, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: MMSColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }

  List<Project> _projectsForRole(BuildContext context) {
    final appState = context.read<AppState>();

    final projectIds = appState.teamMembers
        .where((member) => member.role == role)
        .map((member) => member.projectId)
        .toSet();

    return MockData.projects
        .where((project) => projectIds.contains(project.id))
        .toList();
  }

  List<Report> _reportsForRole(BuildContext context, List<Project> projects) {
    final appState = context.read<AppState>();
    final projectIds = projects.map((project) => project.id).toSet();

    var reports = appState.reports
        .where((report) => projectIds.contains(report.projectId))
        .toList();

    switch (role) {
      case UserRole.contractor:
        reports = reports.where((report) => report.authorId == 'u3').toList();
        break;

      case UserRole.viewer:
        reports = reports
            .where((report) => report.status == ReportStatus.published)
            .toList();
        break;

      case UserRole.builder:
      case UserRole.engineer:
      case UserRole.projectManager:
        break;
    }

    reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return reports;
  }

  int _teamCount(List<Project> projects) {
    final projectIds = projects.map((project) => project.id).toSet();

    return MockData.teamMembers
        .where((member) => projectIds.contains(member.projectId))
        .length;
  }

  bool _requiresAction(Report report) {
    switch (report.status) {
      case ReportStatus.engineerReview:
      case ReportStatus.builderReview:
      case ReportStatus.readyToPublish:
        return true;

      case ReportStatus.approved:
      case ReportStatus.published:
      case ReportStatus.withdrawn:
      case ReportStatus.contractorRevision:
      case ReportStatus.engineerRevision:
        return false;
    }
  }

  Widget _getStatusIcon(ReportStatus status) {
    switch (status) {
      case ReportStatus.approved:
        return const Icon(Icons.check_circle_outline, color: MMSColors.success);

      case ReportStatus.published:
        return const Icon(Icons.public_outlined, color: MMSColors.success);

      case ReportStatus.withdrawn:
        return const Icon(
          Icons.visibility_off_outlined,
          color: MMSColors.danger,
        );

      case ReportStatus.contractorRevision:
      case ReportStatus.engineerRevision:
        return const Icon(Icons.replay_outlined, color: MMSColors.danger);

      case ReportStatus.engineerReview:
      case ReportStatus.builderReview:
      case ReportStatus.readyToPublish:
        return const Icon(
          Icons.pending_actions_outlined,
          color: MMSColors.warning,
        );
    }
  }

  String _statusLabel(ReportStatus status) {
    switch (status) {
      case ReportStatus.approved:
        return 'Approved';

      case ReportStatus.withdrawn:
        return 'Withdrawn';

      case ReportStatus.engineerReview:
        return 'Waiting for engineer review';

      case ReportStatus.builderReview:
        return 'Waiting for builder review';

      case ReportStatus.readyToPublish:
        return 'Ready to publish';

      case ReportStatus.published:
        return 'Published';

      case ReportStatus.contractorRevision:
        return 'Contractor revision required';

      case ReportStatus.engineerRevision:
        return 'Engineer revision required';
    }
  }
}

// ================================================================
// SUPPORTING TYPES
// ================================================================

class _DashboardMetric {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _DashboardMetric({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class _DashboardAction {
  final String label;
  final IconData icon;
  final String route;
  final bool requiresProjectSelection;
  final bool prominent;

  const _DashboardAction({
    required this.label,
    required this.icon,
    required this.route,
    this.requiresProjectSelection = false,
    this.prominent = false,
  });
}

class _QuickActionCard extends StatelessWidget {
  final _DashboardAction action;
  final VoidCallback onTap;

  const _QuickActionCard({required this.action, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: action.prominent ? MMSColors.ice : MMSColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: action.prominent ? MMSColors.navy : MMSColors.border,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(action.icon, size: 23, color: MMSColors.navy),
              const SizedBox(height: 6),
              Text(
                action.label,
                maxLines: 2,
                softWrap: true,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: MMSColors.textPrimary,
                  fontSize: 12,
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

class _EmptySection extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptySection({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: MMSColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MMSColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: MMSColors.textSecondary),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: MMSColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
