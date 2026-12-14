import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/report.dart';
import '../../models/user.dart';
import '../../state/app_state.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({
    super.key,
    this.role,
  });

  final UserRole? role;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final currentRole = role ?? appState.selectedRole;

    if (currentRole == null) {
      return const Scaffold(
        body: SafeArea(
          child: Center(
            child: Text('No role selected.'),
          ),
        ),
      );
    }

    final reports = appState.reports;

    final visibleReports = _reportsForRole(
      currentRole,
      reports,
    );

    final engineerReviewCount = reports
        .where(
          (report) => report.status == ReportStatus.engineerReview,
    )
        .length;

    final builderReviewCount = reports
        .where(
          (report) => report.status == ReportStatus.builderReview,
    )
        .length;

    final publishedCount = reports
        .where(
          (report) => report.status == ReportStatus.published,
    )
        .length;

    final withdrawnReports = reports
        .where(
          (report) => report.status == ReportStatus.withdrawn,
    )
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _ReportsHeader(
                role: currentRole,
              ),
            ),

            SliverToBoxAdapter(
              child: _buildSummary(
                context,
                currentRole,
                reports,
                engineerReviewCount,
                builderReviewCount,
                publishedCount,
              ),
            ),

            if (currentRole == UserRole.viewer)
              const SliverToBoxAdapter(
                child: _ViewerNotice(),
              ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                16,
                8,
                16,
                24,
              ),
              sliver: visibleReports.isEmpty
                  ? SliverToBoxAdapter(
                child: _EmptyReports(
                  viewer: currentRole == UserRole.viewer,
                ),
              )
                  : SliverList.separated(
                itemCount: visibleReports.length,
                separatorBuilder: (context, index) =>
                const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final report = visibleReports[index];

                  return _ReportCard(
                    report: report,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/reports/${report.id}',
                      );
                    },
                  );
                },
              ),
            ),

            if (currentRole == UserRole.builder)
              SliverToBoxAdapter(
                child: _WithdrawnReportsSection(
                  reports: withdrawnReports,
                  onReportTap: (report) {
                    Navigator.pushNamed(
                      context,
                      '/reports/${report.id}',
                    );
                  },
                ),
              ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 24),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(
      BuildContext context,
      UserRole currentRole,
      List<Report> reports,
      int engineerReviewCount,
      int builderReviewCount,
      int publishedCount,
      ) {
    switch (currentRole) {
      case UserRole.engineer:
        return _SummaryGrid(
          items: [
            _SummaryItem(
              label: 'Waiting for Review',
              value: engineerReviewCount,
            ),
            _SummaryItem(
              label: 'Reviewed Reports',
              value: reports
                  .where(
                    (report) =>
                report.status != ReportStatus.engineerReview,
              )
                  .length,
            ),
            _SummaryItem(
              label: 'Published',
              value: publishedCount,
            ),
          ],
        );

      case UserRole.builder:
        return _SummaryGrid(
          items: [
            _SummaryItem(
              label: 'Waiting for Approval',
              value: builderReviewCount,
            ),
            _SummaryItem(
              label: 'Approved',
              value: reports
                  .where(
                    (report) =>
                report.status == ReportStatus.approved ||
                    report.status == ReportStatus.readyToPublish ||
                    report.status == ReportStatus.published,
              )
                  .length,
            ),
            _SummaryItem(
              label: 'Published',
              value: publishedCount,
            ),
            _SummaryItem(
              label: 'Withdrawn',
              value: reports
                  .where(
                    (report) => report.status == ReportStatus.withdrawn,
              )
                  .length,
            ),
          ],
        );

      case UserRole.contractor:
        return _SummaryGrid(
          items: [
            _SummaryItem(
              label: 'My Reports',
              value: reports.length,
            ),
            _SummaryItem(
              label: 'Under Review',
              value: reports
                  .where(
                    (report) =>
                report.status == ReportStatus.engineerReview ||
                    report.status == ReportStatus.builderReview,
              )
                  .length,
            ),
            _SummaryItem(
              label: 'Published',
              value: publishedCount,
            ),
          ],
        );

      case UserRole.projectManager:
        return _SummaryGrid(
          items: [
            _SummaryItem(
              label: 'Total Reports',
              value: reports.length,
            ),
            _SummaryItem(
              label: 'Awaiting Action',
              value: engineerReviewCount + builderReviewCount,
            ),
            _SummaryItem(
              label: 'Published',
              value: publishedCount,
            ),
          ],
        );

      case UserRole.viewer:
        return _SummaryGrid(
          items: [
            _SummaryItem(
              label: 'Published Updates',
              value: publishedCount,
            ),
            _SummaryItem(
              label: 'Project Progress',
              value: _projectProgress(context),
              suffix: '%',
            ),
          ],
        );
    }
  }

  int _projectProgress(BuildContext context) {

    return 68;
  }

  List<Report> _reportsForRole(
      UserRole currentRole,
      List<Report> reports,
      ) {
    switch (currentRole) {
      case UserRole.engineer:
        return reports
            .where(
              (report) =>
          report.status == ReportStatus.engineerReview ||
              report.status == ReportStatus.builderReview ||
              report.status == ReportStatus.approved ||
              report.status == ReportStatus.readyToPublish ||
              report.status == ReportStatus.published,
        )
            .toList();

      case UserRole.builder:
        return reports
            .where(
              (report) =>
          report.status == ReportStatus.builderReview ||
              report.status == ReportStatus.approved ||
              report.status == ReportStatus.readyToPublish ||
              report.status == ReportStatus.published,
        )
            .toList();

      case UserRole.contractor:
        return reports;

      case UserRole.projectManager:
        return reports;

      case UserRole.viewer:
        return reports
            .where(
              (report) => report.status == ReportStatus.published,
        )
            .toList();
    }
  }
}

class _ReportsHeader extends StatelessWidget {
  const _ReportsHeader({
    required this.role,
  });

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final content = _pageContent(role);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        20,
        16,
        8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            content.eyebrow,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Color(0xFF27345F),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content.description,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Color(0xFF68738A),
            ),
          ),
        ],
      ),
    );
  }

  _PageContent _pageContent(UserRole role) {
    switch (role) {
      case UserRole.engineer:
        return const _PageContent(
          eyebrow: 'ENGINEER WORKSPACE',
          title: 'Review Queue',
          description:
          'Review contractor submissions, construction proof and site evidence.',
        );

      case UserRole.builder:
        return const _PageContent(
          eyebrow: 'BUILDER WORKSPACE',
          title: 'Reports',
          description:
          'Review engineer-approved reports before publishing updates to viewers.',
        );

      case UserRole.contractor:
        return const _PageContent(
          eyebrow: 'CONTRACTOR WORKSPACE',
          title: 'My Reports',
          description:
          'Track your submitted reports, review feedback and resubmission status.',
        );

      case UserRole.projectManager:
        return const _PageContent(
          eyebrow: 'PROJECT MONITORING',
          title: 'Reports',
          description:
          'Monitor report progress, review queues and outstanding submissions.',
        );

      case UserRole.viewer:
        return const _PageContent(
          eyebrow: 'PROJECT UPDATES',
          title: 'Construction Updates',
          description:
          'View construction progress and published site updates.',
        );
    }
  }
}

class _PageContent {
  const _PageContent({
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final String eyebrow;
  final String title;
  final String description;
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({
    required this.items,
  });

  final List<_SummaryItem> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        12,
        16,
        8,
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate:
        const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 210,
          mainAxisExtent: 94,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemBuilder: (context, index) {
          return _SummaryCard(
            item: items[index],
          );
        },
      ),
    );
  }
}

class _SummaryItem {
  const _SummaryItem({
    required this.label,
    required this.value,
    this.suffix = '',
  });

  final String label;
  final int value;
  final String suffix;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.item,
  });

  final _SummaryItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFDCE2EE),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            item.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${item.value}${item.suffix}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E2761),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.report,
    required this.onTap,
  });

  final Report report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = _statusPresentation(report.status);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFDCE2EE),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F3FA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.description_outlined,
                      color: Color(0xFF1E2761),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'REPORT #${report.id.toUpperCase()}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: .6,
                            color: Color(0xFF68738A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          report.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF27345F),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(
                    label: status.label,
                    type: status.type,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                report.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: Color(0xFF68738A),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 15,
                    color: Color(0xFF68738A),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      'Submitted by ${report.authorId}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF68738A),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(report.createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF68738A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onTap,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(
                    Icons.chevron_right,
                    size: 18,
                  ),
                  label: const Text('View Report'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF1E2761),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

class _StatusPresentation {
  const _StatusPresentation({
    required this.label,
    required this.type,
  });

  final String label;
  final _StatusType type;
}

enum _StatusType {
  review,
  approved,
  declined,
}

_StatusPresentation _statusPresentation(
    ReportStatus status,
    ) {
  switch (status) {
    case ReportStatus.approved:
    case ReportStatus.readyToPublish:
      return const _StatusPresentation(
        label: 'Approved',
        type: _StatusType.approved,
      );

    case ReportStatus.published:
      return const _StatusPresentation(
        label: 'Published',
        type: _StatusType.approved,
      );

    case ReportStatus.contractorRevision:
    case ReportStatus.engineerRevision:
      return const _StatusPresentation(
        label: 'Declined',
        type: _StatusType.declined,
      );

    case ReportStatus.engineerReview:
      return const _StatusPresentation(
        label: 'Engineer Review',
        type: _StatusType.review,
      );

    case ReportStatus.builderReview:
      return const _StatusPresentation(
        label: 'Builder Review',
        type: _StatusType.review,
      );

    case ReportStatus.withdrawn:
      return const _StatusPresentation(
        label: 'Withdrawn',
        type: _StatusType.declined,
      );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.type,
  });

  final String label;
  final _StatusType type;

  @override
  Widget build(BuildContext context) {
    Color background;
    Color foreground;

    switch (type) {
      case _StatusType.approved:
        background = const Color(0xFFE8F5E9);
        foreground = const Color(0xFF2E7D32);
        break;

      case _StatusType.declined:
        background = const Color(0xFFFDECEC);
        foreground = const Color(0xFFB42318);
        break;

      case _StatusType.review:
        background = const Color(0xFFFFF5DF);
        foreground = const Color(0xFFB7791F);
        break;
    }

    return Container(
      constraints: const BoxConstraints(
        maxWidth: 118,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }
}

class _EmptyReports extends StatelessWidget {
  const _EmptyReports({
    required this.viewer,
  });

  final bool viewer;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFDCE2EE),
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.description_outlined,
            size: 32,
            color: Color(0xFF68738A),
          ),
          const SizedBox(height: 12),
          Text(
            viewer
                ? 'No published updates yet'
                : 'No reports available',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF27345F),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            viewer
                ? 'Published construction updates will appear here once they have completed the project approval process.'
                : 'There are currently no reports requiring your attention.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF68738A),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewerNotice extends StatelessWidget {
  const _ViewerNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        16,
        8,
        16,
        8,
      ),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF3FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFCADCFC),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.visibility_outlined,
            size: 18,
            color: Color(0xFF1E2761),
          ),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Only published construction updates are visible to viewers.',
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Color(0xFF27345F),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WithdrawnReportsSection extends StatelessWidget {
  const _WithdrawnReportsSection({
    required this.reports,
    required this.onReportTap,
  });

  final List<Report> reports;
  final ValueChanged<Report> onReportTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        0,
        16,
        32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Withdrawn Reports',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF27345F),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Reports removed from Viewer access',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF68738A),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F3FA),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${reports.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E2761),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (reports.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFDCE2EE),
                ),
              ),
              child: const Text(
                'No withdrawn reports yet.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF68738A),
                ),
              ),
            )
          else
            ...reports.map(
                  (report) => Padding(
                padding: const EdgeInsets.only(
                  bottom: 10,
                ),
                child: _WithdrawnReportCard(
                  report: report,
                  onTap: () => onReportTap(report),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WithdrawnReportCard extends StatelessWidget {
  const _WithdrawnReportCard({
    required this.report,
    required this.onTap,
  });

  final Report report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFDCE2EE),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDECEC),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.remove_circle_outline,
                  color: Color(0xFFB42318),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'REPORT #${report.id.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF68738A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      report.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF27345F),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Withdrawn from Viewer access',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFB42318),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFF68738A),
              ),
            ],
          ),
        ),
      ),
    );
  }
}