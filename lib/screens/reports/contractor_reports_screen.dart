import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../data/mock_data.dart';
import '../../models/report.dart';
import '../../models/site_report.dart';
import '../../models/user.dart';
import '../../state/app_state.dart';

class ContractorReportsScreen extends StatelessWidget {
  const ContractorReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final role = appState.selectedRole;

    if (role != UserRole.contractor) {
      return const Scaffold(
        body: Center(
          child: Text('This workspace is available to contractors only.'),
        ),
      );
    }

    final myReports = appState.reports
        .where(
          (report) => report.submittedBy == 'Charlie Contractor',
    )
        .toList()
      ..sort(
            (a, b) {
          final aDate = a.submittedAt ?? a.createdAt;
          final bDate = b.submittedAt ?? b.createdAt;
          return bDate.compareTo(aDate);
        },
      );

    final siteReports = appState.mySiteReports
      ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
    final needsRevision = myReports.where(_needsRevision).toList();

    return Scaffold(
      backgroundColor: MMSColors.background,
      appBar: AppBar(
        title: const Text('My Reports'),
        backgroundColor: MMSColors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future<void>.delayed(
              const Duration(milliseconds: 250),
            );
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
            children: [
              _buildHeader(
                context,
                reportCount: myReports.length + siteReports.length,
                revisionCount: needsRevision.length,
              ),
              const SizedBox(height: 18),
              if (needsRevision.isNotEmpty) ...[
                _RevisionAlert(
                  count: needsRevision.length,
                ),
                const SizedBox(height: 18),
              ],
              if (myReports.isEmpty && siteReports.isEmpty)
                const _EmptyState()
              else ...[
                if (siteReports.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Geo-Tagged Site Reports',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: MMSColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  ...siteReports.map(
                    (report) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _GeoTaggedSiteReportCard(report: report),
                    ),
                  ),
                ],
                ...myReports.map(
                      (report) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _ContractorReportCard(
                      report: report,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, {
        required int reportCount,
        required int revisionCount,
      }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: MMSColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MMSColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CONTRACTOR WORKSPACE',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: MMSColors.navy,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'My Reports',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: MMSColors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Track every report you have submitted for your project.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: MMSColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _HeaderMetric(
                icon: Icons.description_outlined,
                label: 'MY REPORTS',
                value: reportCount.toString(),
              ),
              if (revisionCount > 0)
                _HeaderMetric(
                  icon: Icons.replay_rounded,
                  label: 'NEEDS REVISION',
                  value: revisionCount.toString(),
                  danger: true,
                ),
            ],
          ),
        ],
      ),
    );
  }

  static bool _needsRevision(Report report) {
    return report.status == ReportStatus.contractorRevision ||
        report.status == ReportStatus.engineerRevision;
  }
}

class _GeoTaggedSiteReportCard extends StatelessWidget {
  const _GeoTaggedSiteReportCard({required this.report});

  final SiteReport report;

  @override
  Widget build(BuildContext context) {
    final matchingProjects =
        MockData.projects.where((project) => project.id == report.projectId);
    final projectName = matchingProjects.isEmpty
        ? 'Project ${report.projectId}'
        : matchingProjects.first.name;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MMSColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MMSColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  File(report.photoPath),
                  width: 82,
                  height: 82,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 82,
                    height: 82,
                    color: MMSColors.ice,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: MMSColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      projectName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: MMSColors.ice,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: MMSColors.navy,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Geo-tagged',
                            style: TextStyle(
                              color: MMSColors.navy,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      report.status,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: MMSColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (report.description?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Text(
              report.description!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: MMSColors.textSecondary,
                    height: 1.4,
                  ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.my_location_outlined,
                size: 16,
                color: MMSColors.navy,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: SelectableText(
                  '${report.latitude.toStringAsFixed(6)}, '
                  '${report.longitude.toStringAsFixed(6)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: MMSColors.textPrimary,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.schedule_outlined,
                size: 16,
                color: MMSColors.textSecondary,
              ),
              const SizedBox(width: 7),
              Text(
                _formatDateTime(report.capturedAt),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: MMSColors.textSecondary,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final local = date.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.day.toString().padLeft(2, '0')} '
        '${months[local.month - 1]} ${local.year} • '
        '$hour:$minute ${local.hour < 12 ? 'AM' : 'PM'}';
  }
}

class _HeaderMetric extends StatelessWidget {
  const _HeaderMetric({
    required this.icon,
    required this.label,
    required this.value,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: danger
            ? MMSColors.danger.withValues(alpha: 0.07)
            : MMSColors.ice,
        borderRadius: BorderRadius.circular(12),
        border: danger
            ? Border.all(
          color: MMSColors.danger.withValues(alpha: 0.18),
        )
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: danger ? MMSColors.danger : MMSColors.navy,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: MMSColors.textSecondary,
              fontWeight: FontWeight.w700,
              letterSpacing: .7,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: danger ? MMSColors.danger : MMSColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _RevisionAlert extends StatelessWidget {
  const _RevisionAlert({
    required this.count,
  });

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MMSColors.danger.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: MMSColors.danger.withValues(alpha: .25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: MMSColors.danger.withValues(alpha: .12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.replay_rounded,
              size: 19,
              color: MMSColors.danger,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count report${count == 1 ? '' : 's'} needs revision',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: MMSColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Open the report to review the feedback and resubmit it to the Engineer.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: MMSColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContractorReportCard extends StatelessWidget {
  const _ContractorReportCard({
    required this.report,
  });

  final Report report;

  bool get isRevision {
    return report.status == ReportStatus.contractorRevision ||
        report.status == ReportStatus.engineerRevision;
  }

  @override
  Widget build(BuildContext context) {
    final photo = report.photos.isNotEmpty ? report.photos.first : null;

    return Material(
      color: MMSColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openReport(context),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isRevision
                  ? MMSColors.danger.withValues(alpha: .35)
                  : MMSColors.border,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ReportThumbnail(photo: photo),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildTitleSection(context),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  report.description.isNotEmpty
                      ? report.description
                      : report.content,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: MMSColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                _buildMeta(context),
                if (isRevision &&
                    report.feedback != null &&
                    report.feedback!.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildFeedback(context),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openReport(context),
                    icon: Icon(
                      isRevision
                          ? Icons.replay_rounded
                          : Icons.arrow_forward_rounded,
                      size: 17,
                    ),
                    label: Text(
                      isRevision ? 'Review & Resubmit' : 'View Report',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      isRevision ? MMSColors.danger : MMSColors.navy,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          report.id,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: MMSColors.textSecondary,
            fontWeight: FontWeight.w700,
            letterSpacing: .5,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          report.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: MMSColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        _StatusChip(status: report.status),
      ],
    );
  }

  Widget _buildMeta(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: [
        if (report.location.isNotEmpty)
          _MetaItem(
            icon: Icons.location_on_outlined,
            text: report.location,
          ),
        _MetaItem(
          icon: Icons.schedule_outlined,
          text: _formatDate(
            report.submittedAt ?? report.createdAt,
          ),
        ),
      ],
    );
  }

  Widget _buildFeedback(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MMSColors.danger.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: MMSColors.danger.withValues(alpha: .2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.replay_rounded,
            size: 16,
            color: MMSColors.danger,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Feedback',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: MMSColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  report.feedback!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: MMSColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openReport(BuildContext context) {
    Navigator.pushNamed(
      context,
      '/reports/${report.id}',
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();

    return '$day/$month/$year';
  }
}

class _ReportThumbnail extends StatelessWidget {
  const _ReportThumbnail({
    required this.photo,
  });

  final ReportPhoto? photo;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: MMSColors.ice,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: MMSColors.border,
        ),
      ),
      child: photo != null && photo!.url.isNotEmpty
          ? Image.network(
        photo!.url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) {
          return const Icon(
            Icons.image_not_supported_outlined,
            color: MMSColors.textSecondary,
          );
        },
        loadingBuilder: (
            context,
            child,
            progress,
            ) {
          if (progress == null) {
            return child;
          }

          return const Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            ),
          );
        },
      )
          : const Icon(
        Icons.photo_outlined,
        color: MMSColors.textSecondary,
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.status,
  });

  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final presentation = _statusPresentation(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: presentation.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        presentation.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: presentation.foreground,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  _StatusPresentation _statusPresentation(
      ReportStatus status,
      ) {
    switch (status) {
      case ReportStatus.engineerReview:
        return const _StatusPresentation(
          label: 'Engineer Review',
          background: Color(0xFFFFF4D6),
          foreground: MMSColors.textPrimary,
        );

      case ReportStatus.builderReview:
        return const _StatusPresentation(
          label: 'Builder Review',
          background: MMSColors.ice,
          foreground: MMSColors.navy,
        );

      case ReportStatus.contractorRevision:
        return const _StatusPresentation(
          label: 'Needs Revision',
          background: Color(0xFFFDECEC),
          foreground: MMSColors.danger,
        );

      case ReportStatus.engineerRevision:
        return const _StatusPresentation(
          label: 'Engineer Revision',
          background: Color(0xFFFDECEC),
          foreground: MMSColors.danger,
        );

      case ReportStatus.readyToPublish:
        return const _StatusPresentation(
          label: 'Ready to Publish',
          background: Color(0xFFEAF6EE),
          foreground: MMSColors.success,
        );

      case ReportStatus.published:
        return const _StatusPresentation(
          label: 'Published',
          background: Color(0xFFEAF6EE),
          foreground: MMSColors.success,
        );

      case ReportStatus.approved:
        return const _StatusPresentation(
          label: 'Approved',
          background: Color(0xFFEAF6EE),
          foreground: MMSColors.success,
        );

      case ReportStatus.withdrawn:
        return const _StatusPresentation(
          label: 'Withdrawn',
          background: Color(0xFFFDECEC),
          foreground: MMSColors.danger,
        );
    }
  }
}

class _StatusPresentation {
  const _StatusPresentation({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 15,
          color: MMSColors.textSecondary,
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: MMSColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 42,
      ),
      decoration: BoxDecoration(
        color: MMSColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: MMSColors.border,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: MMSColors.ice,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.description_outlined,
              color: MMSColors.navy,
              size: 25,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'No reports yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: MMSColors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Reports submitted through the field workflow will appear here.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: MMSColors.textSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}