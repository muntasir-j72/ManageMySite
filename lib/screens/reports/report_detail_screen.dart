import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/report.dart';
import '../../models/user.dart';
import '../../state/app_state.dart';

class ReportDetailScreen extends StatefulWidget {
  const ReportDetailScreen({super.key, required this.reportId, this.role});

  final String reportId;
  final UserRole? role;

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  final TextEditingController _reviewController = TextEditingController();
  final TextEditingController _withdrawController = TextEditingController();

  bool _showWithdrawConfirmation = false;

  @override
  void dispose() {
    _reviewController.dispose();
    _withdrawController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final report = appState.getReport(widget.reportId);
    final role = widget.role ?? appState.selectedRole;

    if (report == null) {
      return _notFoundScreen(context);
    }

    if (role == null) {
      return const Scaffold(
        body: SafeArea(child: Center(child: Text('No role selected.'))),
      );
    }

    if (role == UserRole.viewer && report.status != ReportStatus.published) {
      return _viewerRestrictedScreen(context);
    }

    final canEngineerReview =
        role == UserRole.engineer &&
        report.status == ReportStatus.engineerReview;

    final canBuilderReview =
        role == UserRole.builder && report.status == ReportStatus.builderReview;

    final canPublish =
        role == UserRole.builder &&
        report.status == ReportStatus.readyToPublish;

    final canWithdraw =
        role == UserRole.builder && report.status == ReportStatus.published;

    final canRepublish =
        role == UserRole.builder && report.status == ReportStatus.withdrawn;

    final canContractorResubmit =
        role == UserRole.contractor &&
        (report.status == ReportStatus.contractorRevision ||
            report.status == ReportStatus.engineerRevision);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _BackButton(onPressed: () => Navigator.pop(context)),
            ),
            SliverToBoxAdapter(child: _ReportHeader(report: report)),
            SliverToBoxAdapter(child: _EvidencePanel(report: report)),
            SliverToBoxAdapter(child: _InformationAndTimeline(report: report)),

            if (canEngineerReview)
              SliverToBoxAdapter(
                child: _ReviewActionPanel(
                  title: 'Engineer Review',
                  eyebrow: 'ACTION REQUIRED',
                  description: 'Review the construction evidence before approving this contractor submission.',
                  approveLabel: 'Approve Report',
                  declineLabel: 'Decline Report',
                  feedbackController: _reviewController,
                  onApprove: () {
                    appState.approveReport(report.id);

                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                  onDecline: () {
                    final reason = _reviewController.text.trim();

                    if (reason.isEmpty) return;

                    appState.declineReport(report.id, reason: reason);

                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                ),
              ),

            if (canBuilderReview)
              SliverToBoxAdapter(
                child: _ReviewActionPanel(
                  title: 'Builder Approval',
                  eyebrow: 'ACTION REQUIRED',
                  description: 'This report has passed Engineer review and is ready for your final approval.',
                  approveLabel: 'Approve',
                  declineLabel: 'Return to Engineer',
                  feedbackController: _reviewController,
                  onApprove: () {
                    appState.builderApproveReport(report.id);

                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                  onDecline: () {
                    final reason = _reviewController.text.trim();

                    if (reason.isEmpty) return;

                    appState.builderDeclineReport(report.id, reason: reason);

                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                ),
              ),

            if (canPublish)
              SliverToBoxAdapter(
                child: _PublishPanel(
                  onPublish: () {
                    appState.publishReport(report.id);

                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                ),
              ),

            if (canWithdraw)
              SliverToBoxAdapter(
                child: _WithdrawPanel(
                  showConfirmation: _showWithdrawConfirmation,
                  reasonController: _withdrawController,
                  onStartConfirmation: () {
                    setState(() {
                      _showWithdrawConfirmation = true;
                    });
                  },
                  onCancel: () {
                    setState(() {
                      _showWithdrawConfirmation = false;
                    });
                  },
                  onConfirm: () {
                    final reason = _withdrawController.text.trim();

                    if (reason.isEmpty) return;

                    appState.withdrawReport(report.id, reason: reason);

                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                ),
              ),

            if (canRepublish)
              SliverToBoxAdapter(
                child: _RepublishPanel(
                  report: report,
                  onRepublish: () async {
                    final confirmed = await _confirmRepublish(context);

                    if (!confirmed || !context.mounted) {
                      return;
                    }

                    appState.republishReport(report.id);

                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                ),
              ),

            if (canContractorResubmit)
              SliverToBoxAdapter(
                child: _ContractorResubmitPanel(
                  report: report,
                  onResubmit: (data) {
                    appState.resubmitReport(
                      report.id,
                      title: data.title,
                      content: data.content,
                      location: data.location,
                      description: data.description,
                      photos: data.photos,
                    );

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Report resubmitted for Engineer review.',
                        ),
                      ),
                    );

                    Navigator.pop(context);
                  },
                ),
              ),

            if (role == UserRole.projectManager)
              SliverToBoxAdapter(child: _ProjectManagerPanel(report: report)),

            if (role == UserRole.viewer)
              SliverToBoxAdapter(child: _ViewerPanel(report: report)),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  Widget _notFoundScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'REPORT NOT FOUND',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: Color(0xFF68738A),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "We couldn't find this report.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF27345F),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to Reports'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _viewerRestrictedScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.visibility_off_outlined,
                  size: 52,
                  color: Color(0xFF68738A),
                ),
                const SizedBox(height: 16),
                const Text(
                  'UPDATE NOT PUBLISHED',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: Color(0xFF68738A),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'This construction update is not available to viewers yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF27345F),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to Updates'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmRepublish(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Republish Report'),
          content: const Text(
            'Are you sure you want to republish this report to viewers?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Republish'),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }
}

// -----------------------------------------------------------------------------
// Back navigation
// -----------------------------------------------------------------------------

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: onPressed,
          icon: const Icon(Icons.arrow_back, size: 17),
          label: const Text('Back to Reports'),
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF1E2761),
            padding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Header
// -----------------------------------------------------------------------------

class _ReportHeader extends StatelessWidget {
  const _ReportHeader({required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    final status = _statusPresentation(report.status);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'REPORT #${report.id.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .7,
                        color: Color(0xFF68738A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      report.title,
                      style: const TextStyle(
                        fontSize: 25,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF27345F),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _StatusBadge(label: status.label, type: status.type),
            ],
          ),
          if (report.location.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Color(0xFF68738A),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    report.location,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF68738A),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Site evidence
// -----------------------------------------------------------------------------

class _EvidencePanel extends StatelessWidget {
  const _EvidencePanel({required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PanelHeader(
            eyebrow: 'SITE EVIDENCE',
            title: 'Construction Evidence',
          ),
          const SizedBox(height: 14),
          if (report.photos.isEmpty)
            _EmptyEvidence(content: report.content)
          else
            _PhotoEvidence(photos: report.photos),
          if (report.description.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'DESCRIPTION',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: .8,
                color: Color(0xFF68738A),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              report.description,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF27345F),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyEvidence extends StatelessWidget {
  const _EmptyEvidence({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDCE2EE)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.photo_library_outlined,
            size: 34,
            color: Color(0xFF1E2761),
          ),
          const SizedBox(height: 10),
          const Text(
            'No photos attached',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF27345F),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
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

class _PhotoEvidence extends StatelessWidget {
  const _PhotoEvidence({required this.photos});

  final List<ReportPhoto> photos;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: photos.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final photo = photos[index];

              return GestureDetector(
                onTap: () => _openPhotoViewer(context, index),
                child: SizedBox(
                  width: 290,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _ReportImage(source: photo.url, fit: BoxFit.cover),
                        Positioned(
                          left: 10,
                          right: 10,
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: .62),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: _PhotoCaption(photo: photo, index: index),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (photos.length > 1) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${photos.length} photos • Tap a photo to view',
              style: const TextStyle(fontSize: 11, color: Color(0xFF68738A)),
            ),
          ),
        ],
      ],
    );
  }

  void _openPhotoViewer(BuildContext context, int initialIndex) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return _PhotoViewer(photos: photos, initialIndex: initialIndex);
      },
    );
  }
}

class _ReportImage extends StatelessWidget {
  const _ReportImage({required this.source, this.fit = BoxFit.cover});

  final String source;
  final BoxFit fit;

  bool get _isLocalFile {
    return source.startsWith('/') ||
        source.startsWith('file://') ||
        source.startsWith('content://');
  }

  String _resolvedLocalPath() {
    if (source.startsWith('file://')) {
      return Uri.parse(source).toFilePath();
    }

    if (source.startsWith('content://')) {
      final uri = Uri.parse(source);
      final decodedPath = uri.path;
      if (decodedPath.isNotEmpty) {
        return decodedPath;
      }
    }

    return source;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLocalFile) {
      final path = _resolvedLocalPath();

      if (path.isEmpty) {
        return _error();
      }

      final file = File(path);
      if (!file.existsSync()) {
        return _error();
      }

      return Image.file(
        file,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return _error();
        },
      );
    }

    return Image.network(
      source,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return _error();
      },
    );
  }

  Widget _error() {
    return Container(
      color: const Color(0xFFF0F3FA),
      alignment: Alignment.center,
      child: const Icon(
        Icons.broken_image_outlined,
        size: 40,
        color: Color(0xFF68738A),
      ),
    );
  }
}

class _PhotoCaption extends StatelessWidget {
  const _PhotoCaption({required this.photo, required this.index});

  final ReportPhoto photo;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          photo.label.trim().isEmpty ? 'Photo ${index + 1}' : photo.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (photo.geoLatitude != null && photo.geoLongitude != null) ...[
          const SizedBox(height: 3),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Colors.white,
                size: 13,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  '${photo.geoLatitude!.toStringAsFixed(5)}, '
                  '${photo.geoLongitude!.toStringAsFixed(5)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.photos, required this.initialIndex});

  final List<ReportPhoto> photos;
  final int initialIndex;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();

    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(8),
      child: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: widget.photos.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final photo = widget.photos[index];

                return InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Center(
                    child: _ReportImage(source: photo.url, fit: BoxFit.contain),
                  ),
                );
              },
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 12,
              child: Text(
                '${_currentIndex + 1} / ${widget.photos.length}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Information + workflow
// -----------------------------------------------------------------------------

class _InformationAndTimeline extends StatelessWidget {
  const _InformationAndTimeline({required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    final hasHistory =
        (report.feedback?.trim().isNotEmpty ?? false) ||
        (report.declineReason?.trim().isNotEmpty ?? false) ||
        (report.withdrawalReason?.trim().isNotEmpty ?? false) ||
        (report.withdrawnBy?.trim().isNotEmpty ?? false);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _PanelHeader(
                  eyebrow: 'REPORT DETAILS',
                  title: 'Work Information',
                ),
                const SizedBox(height: 18),
                _DetailRow(
                  icon: Icons.person_outline,
                  label: 'Submitted by',
                  value: report.submittedBy.trim().isEmpty
                      ? report.authorId
                      : report.submittedBy,
                ),
                const SizedBox(height: 14),
                _DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Submitted',
                  value: _formatDateTime(
                    report.submittedAt ?? report.createdAt,
                  ),
                ),
                if (report.location.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Site location',
                    value: report.location,
                  ),
                ],
                const SizedBox(height: 20),
                const Text(
                  'WORK DESCRIPTION',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .8,
                    color: Color(0xFF68738A),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  report.description.trim().isEmpty
                      ? report.content
                      : report.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Color(0xFF27345F),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _PanelHeader(
                  eyebrow: 'WORKFLOW',
                  title: 'Approval Timeline',
                ),
                const SizedBox(height: 18),
                _ReviewTimeline(status: report.status),
              ],
            ),
          ),
          if (hasHistory) ...[
            const SizedBox(height: 12),
            _ReportHistoryPanel(report: report),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Review actions
// -----------------------------------------------------------------------------

class _ReviewActionPanel extends StatefulWidget {
  const _ReviewActionPanel({
    required this.title,
    required this.eyebrow,
    required this.description,
    required this.approveLabel,
    required this.declineLabel,
    required this.feedbackController,
    required this.onApprove,
    required this.onDecline,
  });

  final String title;
  final String eyebrow;
  final String description;
  final String approveLabel;
  final String declineLabel;
  final TextEditingController feedbackController;
  final VoidCallback onApprove;
  final VoidCallback onDecline;

  @override
  State<_ReviewActionPanel> createState() => _ReviewActionPanelState();
}

class _ReviewActionPanelState extends State<_ReviewActionPanel> {
  @override
  void initState() {
    super.initState();
    widget.feedbackController.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.feedbackController.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasReason = widget.feedbackController.text.trim().isNotEmpty;

    return _Panel(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.rate_review_outlined,
            color: Color(0xFF1E2761),
            size: 25,
          ),
          const SizedBox(height: 10),
          Text(
            widget.eyebrow,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: Color(0xFF27345F),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.description,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'FEEDBACK / REVIEW NOTE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: .7,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 7),
          TextField(
            controller: widget.feedbackController,
            minLines: 4,
            maxLines: 7,
            decoration: const InputDecoration(
              hintText: 'Add feedback for the report...',
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Feedback is optional when approving. A reason is required when declining.',
            style: TextStyle(fontSize: 11, color: Color(0xFF68738A)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: widget.onApprove,
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: Text(widget.approveLabel),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: hasReason ? widget.onDecline : null,
                  icon: const Icon(Icons.cancel_outlined, size: 18),
                  label: Text(widget.declineLabel),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB42318),
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Publish
// -----------------------------------------------------------------------------

class _PublishPanel extends StatelessWidget {
  const _PublishPanel({required this.onPublish});

  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    return _ActionPanel(
      eyebrow: 'READY TO PUBLISH',
      title: 'Publish to Viewers',
      description: 'This report has received final Builder approval and is ready to be shared with project viewers.',
      buttonLabel: 'Publish to Viewers',
      icon: Icons.check_circle_outline,
      buttonColor: const Color(0xFF2E7D32),
      onPressed: onPublish,
    );
  }
}

// -----------------------------------------------------------------------------
// Withdraw
// -----------------------------------------------------------------------------

class _WithdrawPanel extends StatefulWidget {
  const _WithdrawPanel({
    required this.showConfirmation,
    required this.onStartConfirmation,
    required this.onCancel,
    required this.onConfirm,
    required this.reasonController,
  });

  final bool showConfirmation;
  final VoidCallback onStartConfirmation;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final TextEditingController reasonController;

  @override
  State<_WithdrawPanel> createState() => _WithdrawPanelState();
}

class _WithdrawPanelState extends State<_WithdrawPanel> {
  @override
  void initState() {
    super.initState();
    widget.reasonController.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.reasonController.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasReason = widget.reasonController.text.trim().isNotEmpty;

    return _Panel(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PUBLISHED UPDATE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Withdraw from Viewers',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: Color(0xFF27345F),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'This will remove the report from the Viewer’s published updates. The report and its history will remain available to the project team.',
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'REASON FOR WITHDRAWAL',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: .7,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 7),
          TextField(
            controller: widget.reasonController,
            minLines: 4,
            maxLines: 7,
            decoration: const InputDecoration(
              hintText: 'Explain why this report needs to be withdrawn...',
            ),
          ),
          const SizedBox(height: 16),
          if (!widget.showConfirmation)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: hasReason ? widget.onStartConfirmation : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB42318),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Withdraw from Viewers'),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Are you sure you want to withdraw this report?',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF27345F),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: widget.onConfirm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB42318),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(46),
                        ),
                        child: const Text('Confirm Withdrawal'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: widget.onCancel,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(46),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Republish
// -----------------------------------------------------------------------------

class _RepublishPanel extends StatelessWidget {
  const _RepublishPanel({required this.report, required this.onRepublish});

  final Report report;
  final VoidCallback onRepublish;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'WITHDRAWN REPORT',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Republish to Viewers',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: Color(0xFF27345F),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'This will make the report visible to project viewers again. Its previous withdrawal record will be retained.',
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF68738A),
            ),
          ),
          if (report.withdrawalReason != null &&
              report.withdrawalReason!.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            _InfoNotice(
              title: 'Previous withdrawal reason',
              text: report.withdrawalReason!,
              icon: Icons.history,
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onRepublish,
              icon: const Icon(Icons.publish_outlined, size: 18),
              label: const Text('Republish to Viewers'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Contractor resubmit
// -----------------------------------------------------------------------------

class _ContractorResubmitData {
  const _ContractorResubmitData({
    required this.title,
    required this.content,
    required this.location,
    required this.description,
    required this.photos,
  });

  final String title;
  final String content;
  final String location;
  final String description;
  final List<ReportPhoto> photos;
}

class _ContractorResubmitPanel extends StatefulWidget {
  const _ContractorResubmitPanel({
    required this.report,
    required this.onResubmit,
  });

  final Report report;
  final ValueChanged<_ContractorResubmitData> onResubmit;

  @override
  State<_ContractorResubmitPanel> createState() =>
      _ContractorResubmitPanelState();
}

class _ContractorResubmitPanelState extends State<_ContractorResubmitPanel> {
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _locationController;
  late final TextEditingController _descriptionController;

  late List<ReportPhoto> _photos;

  bool _isPicking = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.report.title);

    _contentController = TextEditingController(text: widget.report.content);

    _locationController = TextEditingController(text: widget.report.location);

    _descriptionController = TextEditingController(
      text: widget.report.description,
    );

    _photos = List<ReportPhoto>.from(widget.report.photos);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _showPhotoSourceSheet() async {
    if (_isPicking) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Add Site Evidence',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF27345F),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Choose how you want to add construction evidence.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF68738A)),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF0F3FA),
                    child: Icon(
                      Icons.photo_library_outlined,
                      color: Color(0xFF1E2761),
                    ),
                  ),
                  title: const Text('Choose from gallery'),
                  subtitle: const Text('Select one or more photos'),
                  onTap: () {
                    Navigator.pop(sheetContext, ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF0F3FA),
                    child: Icon(
                      Icons.camera_alt_outlined,
                      color: Color(0xFF1E2761),
                    ),
                  ),
                  title: const Text('Take a photo'),
                  subtitle: const Text('Capture new site evidence'),
                  onTap: () {
                    Navigator.pop(sheetContext, ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) return;

    await _pickPhotos(source);
  }

  Future<String?> _persistLocalPhotoPath(dynamic file) async {
    final imagePath = file is String ? file : file.path;
    final resolvedFile = File(imagePath);

    if (resolvedFile.existsSync()) {
      return resolvedFile.path;
    }

    try {
      final bytes = await file.readAsBytes();
      final tempDir = Directory.systemTemp;
      final savedFile = File(
        '${tempDir.path}/${DateTime.now().microsecondsSinceEpoch}_${file.name}',
      );
      await savedFile.writeAsBytes(bytes, flush: true);
      return savedFile.path;
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickPhotos(ImageSource source) async {
    setState(() {
      _isPicking = true;
    });

    try {
      if (source == ImageSource.gallery) {
        final selected = await _picker.pickMultiImage(imageQuality: 85);

        if (selected.isEmpty) return;

        final resolvedPhotos = <ReportPhoto>[];
        for (final file in selected) {
          final path = await _persistLocalPhotoPath(file);
          if (path == null || path.isEmpty) {
            continue;
          }

          resolvedPhotos.add(
            ReportPhoto(
              id: 'local_${DateTime.now().microsecondsSinceEpoch}_${file.name}',
              url: path,
              label: file.name,
            ),
          );
        }

        if (resolvedPhotos.isEmpty) {
          return;
        }

        setState(() {
          _photos.addAll(resolvedPhotos);
        });
      } else {
        final position = await _getCameraGeoTag();

        if (position == null || !mounted) return;

        final selected = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );

        if (selected == null) return;

        final savedPath = await _persistLocalPhotoPath(selected);
        if (savedPath == null || savedPath.isEmpty) {
          return;
        }

        setState(() {
          _photos.add(
            ReportPhoto(
              id: 'local_${DateTime.now().microsecondsSinceEpoch}_${selected.name}',
              url: savedPath,
              label: selected.name,
              geoLatitude: position.latitude,
              geoLongitude: position.longitude,
            ),
          );
        });
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Unable to add photo: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }

  Future<Position?> _getCameraGeoTag() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      _showLocationMessage(
        'Turn on location services to geo-tag camera photos.',
      );
      return null;
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (!mounted) return null;

    if (permission == LocationPermission.denied) {
      _showLocationMessage(
        'Location permission is required to geo-tag camera photos.',
      );
      return null;
    }

    if (permission == LocationPermission.deniedForever) {
      _showLocationMessage(
        'Enable location permission in Settings to geo-tag camera photos.',
      );
      return null;
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(const Duration(seconds: 20));
    } on Exception catch (error) {
      _showLocationMessage('Unable to get your location: $error');
      return null;
    }
  }

  void _showLocationMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _removePhoto(int index) {
    setState(() {
      _photos.removeAt(index);
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final location = _locationController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty ||
        content.isEmpty ||
        location.isEmpty ||
        description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please complete all report fields before resubmitting.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    await Future<void>.delayed(Duration.zero);

    if (!mounted) return;

    widget.onResubmit(
      _ContractorResubmitData(
        title: title,
        content: content,
        location: location,
        description: description,
        photos: List<ReportPhoto>.unmodifiable(_photos),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _Panel(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ACTION REQUIRED',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Revise & Resubmit',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: Color(0xFF27345F),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Review the feedback below, make the required corrections, update your evidence, and resubmit this report for Engineer review.',
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF68738A),
            ),
          ),
          if (widget.report.feedback != null &&
              widget.report.feedback!.trim().isNotEmpty) ...[
            const SizedBox(height: 16),
            _InfoNotice(
              title: 'Review feedback',
              text: widget.report.feedback!,
              icon: Icons.refresh,
            ),
          ],
          if (widget.report.declineReason != null &&
              widget.report.declineReason!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            _InfoNotice(
              title: 'Reason for revision',
              text: widget.report.declineReason!,
              icon: Icons.info_outline,
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'REPORT INFORMATION',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _titleController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Report title',
              hintText: 'Enter report title',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _locationController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Site location',
              hintText: 'Enter site location',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionController,
            minLines: 4,
            maxLines: 7,
            decoration: const InputDecoration(
              labelText: 'Work description',
              hintText: 'Describe the completed construction work...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contentController,
            minLines: 4,
            maxLines: 7,
            decoration: const InputDecoration(
              labelText: 'Report content',
              hintText: 'Add the detailed report content...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'SITE EVIDENCE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .8,
                    color: Color(0xFF68738A),
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _isPicking ? null : _showPhotoSourceSheet,
                icon: _isPicking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_a_photo_outlined, size: 17),
                label: const Text('Add Photos'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_photos.isEmpty)
            _EmptyEditableEvidence(onAddPhotos: _showPhotoSourceSheet)
          else
            _EditablePhotoGrid(photos: _photos, onRemove: _removePhoto),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _submit,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_outlined, size: 18),
              label: Text(
                _isSubmitting
                    ? 'Submitting...'
                    : 'Resubmit for Engineer Review',
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyEditableEvidence extends StatelessWidget {
  const _EmptyEditableEvidence({required this.onAddPhotos});

  final VoidCallback onAddPhotos;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDCE2EE)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.photo_library_outlined,
            size: 34,
            color: Color(0xFF1E2761),
          ),
          const SizedBox(height: 8),
          const Text(
            'No evidence photos',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF27345F),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Add updated site photos before resubmitting.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Color(0xFF68738A)),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onAddPhotos,
            icon: const Icon(Icons.add_a_photo_outlined, size: 17),
            label: const Text('Add Site Photos'),
          ),
        ],
      ),
    );
  }
}

class _EditablePhotoGrid extends StatelessWidget {
  const _EditablePhotoGrid({required this.photos, required this.onRemove});

  final List<ReportPhoto> photos;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: photos.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, index) {
        final photo = photos[index];

        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _ReportImage(source: photo.url, fit: BoxFit.cover),
              Positioned(
                top: 6,
                right: 6,
                child: Material(
                  color: Colors.black.withValues(alpha: .65),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => onRemove(index),
                    child: const Padding(
                      padding: EdgeInsets.all(7),
                      child: Icon(Icons.close, size: 17, color: Colors.white),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 7,
                right: 7,
                bottom: 7,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .58),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _PhotoCaption(photo: photo, index: index),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// Project Manager monitoring
// -----------------------------------------------------------------------------

class _ProjectManagerPanel extends StatelessWidget {
  const _ProjectManagerPanel({required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    final waitingFor = report.status == ReportStatus.engineerReview
        ? 'Engineer'
        : report.status == ReportStatus.builderReview
        ? 'Builder'
        : 'None';

    return _Panel(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PROJECT MONITORING',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Report Monitoring',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF27345F),
            ),
          ),
          const SizedBox(height: 16),
          _MonitoringRow(
            icon: Icons.flag_outlined,
            label: 'Current status',
            value: _statusPresentation(report.status).label,
          ),
          _MonitoringRow(
            icon: Icons.person_outline,
            label: 'Submitted by',
            value: report.submittedBy.trim().isEmpty
                ? report.authorId
                : report.submittedBy,
          ),
          _MonitoringRow(
            icon: Icons.hourglass_empty,
            label: 'Waiting for action',
            value: waitingFor,
          ),
          if (report.submittedAt != null)
            _MonitoringRow(
              icon: Icons.calendar_today_outlined,
              label: 'Submitted',
              value: _formatDateTime(report.submittedAt!),
            ),
        ],
      ),
    );
  }
}

class _MonitoringRow extends StatelessWidget {
  const _MonitoringRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F3FA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF1E2761)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF68738A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF27345F),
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

// -----------------------------------------------------------------------------
// Viewer
// -----------------------------------------------------------------------------

class _ViewerPanel extends StatelessWidget {
  const _ViewerPanel({required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PROJECT UPDATE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Construction Update',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF27345F),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Color(0xFF2E7D32),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Published project update',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF27345F),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'This construction report has been approved and published by the project team.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: Color(0xFF68738A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (report.publishedAt != null) ...[
            const SizedBox(height: 10),
            Text(
              'Published ${_formatDateTime(report.publishedAt!)}',
              style: const TextStyle(fontSize: 11, color: Color(0xFF68738A)),
            ),
          ],
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// History
// -----------------------------------------------------------------------------

class _ReportHistoryPanel extends StatelessWidget {
  const _ReportHistoryPanel({required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PanelHeader(eyebrow: 'REPORT HISTORY', title: 'Review Notes'),
          const SizedBox(height: 14),
          if (report.feedback != null && report.feedback!.trim().isNotEmpty)
            _HistoryItem(
              label: 'Feedback',
              value: report.feedback!,
              icon: Icons.chat_bubble_outline,
            ),
          if (report.declineReason != null &&
              report.declineReason!.trim().isNotEmpty)
            _HistoryItem(
              label: 'Decline reason',
              value: report.declineReason!,
              icon: Icons.info_outline,
            ),
          if (report.withdrawalReason != null &&
              report.withdrawalReason!.trim().isNotEmpty)
            _HistoryItem(
              label: 'Withdrawal reason',
              value: report.withdrawalReason!,
              icon: Icons.remove_circle_outline,
            ),
          if (report.withdrawnBy != null &&
              report.withdrawnBy!.trim().isNotEmpty)
            _HistoryItem(
              label: 'Withdrawn by',
              value: report.withdrawnBy!,
              icon: Icons.person_outline,
            ),
          if (report.republishedAt != null)
            _HistoryItem(
              label: 'Last republished',
              value: _formatDateTime(report.republishedAt!),
              icon: Icons.publish_outlined,
            ),
        ],
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  const _HistoryItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF1E2761)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF68738A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Color(0xFF27345F),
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

// -----------------------------------------------------------------------------
// Shared UI
// -----------------------------------------------------------------------------

class _InfoNotice extends StatelessWidget {
  const _InfoNotice({
    required this.title,
    required this.text,
    required this.icon,
  });

  final String title;
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5DF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF0D58A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFFB7791F)),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF27345F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Color(0xFF68738A),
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

class _ActionPanel extends StatelessWidget {
  const _ActionPanel({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.icon,
    required this.buttonColor,
    required this.onPressed,
  });

  final String eyebrow;
  final String title;
  final String description;
  final String buttonLabel;
  final IconData icon;
  final Color buttonColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: Color(0xFF27345F),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Color(0xFF68738A),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(buttonLabel),
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.margin});

  final Widget child;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE2EE)),
      ),
      child: child,
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.eyebrow, required this.title});

  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: .8,
            color: Color(0xFF68738A),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF27345F),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFF0F3FA),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF1E2761)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: Color(0xFF68738A)),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF27345F),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Workflow timeline
// -----------------------------------------------------------------------------

class _ReviewTimeline extends StatelessWidget {
  const _ReviewTimeline({required this.status});

  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final engineerRevision = status == ReportStatus.engineerRevision;

    final contractorRevision = status == ReportStatus.contractorRevision;

    final engineerDone = status != ReportStatus.engineerReview;

    final builderDone =
        status == ReportStatus.approved ||
        status == ReportStatus.readyToPublish ||
        status == ReportStatus.published;

    final published = status == ReportStatus.published;

    final builderRevision = status == ReportStatus.engineerRevision;

    return Column(
      children: [
        _TimelineItem(
          title: 'Contractor submitted',
          description: 'Report submitted with site evidence',
          active: true,
        ),
        _TimelineItem(
          title: 'Engineer review',
          description: contractorRevision
              ? 'Revision requested from Contractor'
              : engineerRevision
              ? 'Report returned for Engineer revision'
              : engineerDone
              ? 'Engineer review completed'
              : 'Waiting for Engineer review',
          active: engineerDone,
          warning: contractorRevision || engineerRevision,
        ),
        _TimelineItem(
          title: 'Builder review',
          description: builderRevision
              ? 'Waiting for updated Engineer submission'
              : builderDone
              ? 'Builder approval completed'
              : 'Waiting for Builder approval',
          active: builderDone,
          warning: builderRevision,
        ),
        _TimelineItem(
          title: 'Published to viewers',
          description: published
              ? 'Published project update'
              : 'Not published yet',
          active: published,
          last: true,
        ),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.title,
    required this.description,
    required this.active,
    this.last = false,
    this.warning = false,
  });

  final String title;
  final String description;
  final bool active;
  final bool last;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final dotColor = warning
        ? const Color(0xFFB42318)
        : active
        ? const Color(0xFF1E2761)
        : const Color(0xFFDCE2EE);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: active
                          ? const Color(0xFFCADCFC)
                          : const Color(0xFFDCE2EE),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: warning
                          ? const Color(0xFFB42318)
                          : active
                          ? const Color(0xFF27345F)
                          : const Color(0xFF68738A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: Color(0xFF68738A),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Status
// -----------------------------------------------------------------------------

class _StatusPresentation {
  const _StatusPresentation({required this.label, required this.type});

  final String label;
  final _StatusType type;
}

enum _StatusType { review, approved, declined }

_StatusPresentation _statusPresentation(ReportStatus status) {
  switch (status) {
    case ReportStatus.approved:
      return const _StatusPresentation(
        label: 'Approved',
        type: _StatusType.approved,
      );

    case ReportStatus.readyToPublish:
      return const _StatusPresentation(
        label: 'Ready to Publish',
        type: _StatusType.approved,
      );

    case ReportStatus.published:
      return const _StatusPresentation(
        label: 'Published',
        type: _StatusType.approved,
      );

    case ReportStatus.contractorRevision:
      return const _StatusPresentation(
        label: 'Contractor Revision',
        type: _StatusType.declined,
      );

    case ReportStatus.engineerRevision:
      return const _StatusPresentation(
        label: 'Engineer Revision',
        type: _StatusType.declined,
      );

    case ReportStatus.withdrawn:
      return const _StatusPresentation(
        label: 'Withdrawn',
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
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.type});

  final String label;
  final _StatusType type;

  @override
  Widget build(BuildContext context) {
    final background = type == _StatusType.approved
        ? const Color(0xFFE8F5E9)
        : type == _StatusType.declined
        ? const Color(0xFFFDECEC)
        : const Color(0xFFFFF5DF);

    final foreground = type == _StatusType.approved
        ? const Color(0xFF2E7D32)
        : type == _StatusType.declined
        ? const Color(0xFFB42318)
        : const Color(0xFFB7791F);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: foreground,
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Helpers
// -----------------------------------------------------------------------------

String _formatDateTime(DateTime date) {
  final hour = date.hour == 0
      ? 12
      : date.hour > 12
      ? date.hour - 12
      : date.hour;

  final minute = date.minute.toString().padLeft(2, '0');

  final period = date.hour >= 12 ? 'PM' : 'AM';

  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year} • '
      '$hour:$minute $period';
}
