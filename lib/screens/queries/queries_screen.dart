import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../models/user.dart';
import '../../state/app_state.dart';

class QueriesScreen extends StatefulWidget {
  const QueriesScreen({super.key});

  @override
  State<QueriesScreen> createState() => _QueriesScreenState();
}

class _QueriesScreenState extends State<QueriesScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _search = '';
  String? _activeQueryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final role = appState.selectedRole;

    if (role == null) {
      return const Scaffold(body: Center(child: Text('Please login first.')));
    }

    final isBuilder = role == UserRole.builder;

    final queries = _filteredQueries(
      isBuilder ? appState.incomingQueries : appState.myQueries,
    );

    return Scaffold(
      backgroundColor: MMSColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future<void>.delayed(const Duration(milliseconds: 250));
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _buildHeader(context, isBuilder: isBuilder),
              ),
              SliverToBoxAdapter(child: _buildSummary(context, appState)),
              SliverToBoxAdapter(
                child: _buildQueriesPanelHeader(context, isBuilder: isBuilder),
              ),
              if (queries.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(context, isBuilder: isBuilder),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList.separated(
                    itemCount: queries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final query = queries[index];

                      return _buildQueryCard(
                        context,
                        appState,
                        query,
                        isBuilder: isBuilder,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: !isBuilder
          ? FloatingActionButton.extended(
              onPressed: _openQueryForm,
              backgroundColor: MMSColors.navy,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_comment_outlined),
              label: const Text('Submit Query'),
            )
          : null,
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader(BuildContext context, {required bool isBuilder}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PROJECT COMMUNICATION',
            style: TextStyle(
              color: MMSColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isBuilder ? 'Viewer Queries' : 'Project Queries',
            style: const TextStyle(
              color: MMSColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isBuilder
                ? 'Review and respond to questions from project viewers.'
                : 'Ask the Builder questions about your project.',
            style: const TextStyle(
              color: MMSColors.textSecondary,
              fontSize: 14,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SUMMARY
  // ============================================================

  Widget _buildSummary(BuildContext context, AppState appState) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final cardWidth = width < 500 ? (width - 12) / 2 : (width - 24) / 3;

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: cardWidth,
                child: _SummaryCard(
                  icon: Icons.question_answer_outlined,
                  label: 'Total Queries',
                  value: appState.totalQueryCount.toString(),
                ),
              ),
              SizedBox(
                width: cardWidth,
                child: _SummaryCard(
                  icon: Icons.schedule_outlined,
                  label: 'Awaiting Response',
                  value: appState.awaitingQueryCount.toString(),
                ),
              ),
              SizedBox(
                width: cardWidth,
                child: _SummaryCard(
                  icon: Icons.check_circle_outline,
                  label: 'Responded',
                  value: appState.respondedQueryCount.toString(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // PANEL HEADER + SEARCH
  // ============================================================

  Widget _buildQueriesPanelHeader(
    BuildContext context, {
    required bool isBuilder,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isBuilder ? 'Incoming Queries' : 'My Queries',
            style: const TextStyle(
              color: MMSColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isBuilder
                ? 'Questions submitted by viewers'
                : 'Your questions and their responses',
            style: const TextStyle(
              color: MMSColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _search = value.trim();
              });
            },
            decoration: InputDecoration(
              hintText: 'Search queries...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _search.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();

                        setState(() {
                          _search = '';
                        });
                      },
                      icon: const Icon(Icons.close),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // QUERY CARD
  // ============================================================

  Widget _buildQueryCard(
    BuildContext context,
    AppState appState,
    ProjectQuery query, {
    required bool isBuilder,
  }) {
    final isResponding = _activeQueryId == query.id;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: MMSColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: MMSColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    query.subject,
                    style: const TextStyle(
                      color: MMSColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _StatusChip(status: query.status),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              query.message,
              style: const TextStyle(
                color: MMSColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            _buildQueryMeta(query),
            if (query.response != null &&
                query.response!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              _buildResponse(query),
            ],
            if (isBuilder && query.response == null) ...[
              const SizedBox(height: 16),
              if (isResponding)
                _ResponseForm(
                  onCancel: () {
                    setState(() {
                      _activeQueryId = null;
                    });
                  },
                  onSubmit: (response) {
                    appState.respondToQuery(query.id, response);

                    setState(() {
                      _activeQueryId = null;
                    });
                  },
                )
              else
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _activeQueryId = query.id;
                      });
                    },
                    icon: const Icon(Icons.reply_outlined, size: 18),
                    label: const Text('Respond'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQueryMeta(ProjectQuery query) {
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: [
        _MetaItem(icon: Icons.person_outline, text: query.submittedBy),
        _MetaItem(
          icon: Icons.calendar_today_outlined,
          text: _formatDate(query.createdAt),
        ),
      ],
    );
  }

  Widget _buildResponse(ProjectQuery query) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MMSColors.ice,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MMSColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Builder's Response",
            style: TextStyle(
              color: MMSColors.navy,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            query.response!,
            style: const TextStyle(
              color: MMSColors.textPrimary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          if (query.respondedAt != null) ...[
            const SizedBox(height: 8),
            Text(
              'Responded ${_formatDate(query.respondedAt!)}'
              '${query.respondedBy != null ? ' by ${query.respondedBy}' : ''}',
              style: const TextStyle(
                color: MMSColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState(BuildContext context, {required bool isBuilder}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 40, 24, 100),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: MMSColors.ice,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.question_answer_outlined,
                color: MMSColors.navy,
                size: 32,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No queries yet',
              style: TextStyle(
                color: MMSColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              isBuilder
                  ? 'There are no viewer questions waiting for a response.'
                  : 'You haven\'t submitted any questions yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: MMSColors.textSecondary,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            if (!isBuilder) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: _openQueryForm,
                icon: const Icon(Icons.add_comment_outlined, size: 18),
                label: const Text('Submit a Query'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============================================================
  // QUERY SUBMISSION FORM
  // ============================================================

  Future<void> _openQueryForm() async {
    final subjectController = TextEditingController();
    final messageController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (sheetContext) {
        return _QuerySubmissionSheet(
          formKey: formKey,
          subjectController: subjectController,
          messageController: messageController,
        );
      },
    );

    subjectController.dispose();
    messageController.dispose();

    if (!mounted || submitted != true) {
      return;
    }

    final subject = subjectController.text.trim();
    final message = messageController.text.trim();

    if (subject.isEmpty || message.isEmpty) {
      return;
    }

    context.read<AppState>().addQuery(subject: subject, message: message);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Query submitted successfully.')),
    );
  }

  // ============================================================
  // FILTERING
  // ============================================================

  List<ProjectQuery> _filteredQueries(List<ProjectQuery> queries) {
    if (_search.isEmpty) {
      return queries;
    }

    final search = _search.toLowerCase();

    return queries.where((query) {
      return query.subject.toLowerCase().contains(search) ||
          query.message.toLowerCase().contains(search) ||
          query.submittedBy.toLowerCase().contains(search) ||
          query.status.toLowerCase().contains(search) ||
          (query.response?.toLowerCase().contains(search) ?? false);
    }).toList();
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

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

    return '${months[local.month - 1]} ${local.day}, ${local.year}';
  }
}

// ================================================================
// QUERY SUBMISSION SHEET
// ================================================================

class _QuerySubmissionSheet extends StatefulWidget {
  const _QuerySubmissionSheet({
    required this.formKey,
    required this.subjectController,
    required this.messageController,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController subjectController;
  final TextEditingController messageController;

  @override
  State<_QuerySubmissionSheet> createState() => _QuerySubmissionSheetState();
}

class _QuerySubmissionSheetState extends State<_QuerySubmissionSheet> {
  void _submit() {
    if (!widget.formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: MMSColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Form(
            key: widget.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: MMSColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Submit a Query',
                            style: TextStyle(
                              color: MMSColors.textPrimary,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Send your question to the Builder.',
                            style: TextStyle(
                              color: MMSColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.of(context).pop(false);
                      },
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'Subject',
                  style: TextStyle(
                    color: MMSColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                TextFormField(
                  controller: widget.subjectController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Enter query subject',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a subject.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 18),
                const Text(
                  'Your question',
                  style: TextStyle(
                    color: MMSColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                TextFormField(
                  controller: widget.messageController,
                  minLines: 5,
                  maxLines: 8,
                  textInputAction: TextInputAction.newline,
                  decoration: const InputDecoration(
                    hintText: 'Describe your question...',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your question.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop(false);
                        },
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.send_outlined, size: 17),
                        label: const Text('Submit'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ================================================================
// SUMMARY CARD
// ================================================================

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 92),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MMSColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MMSColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: MMSColors.ice,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: MMSColors.navy, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: MMSColors.textSecondary,
                    fontSize: 11,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: MMSColors.textPrimary,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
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

// ================================================================
// STATUS CHIP
// ================================================================

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final responded = status.toLowerCase() == 'responded';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: responded
            ? MMSColors.success.withValues(alpha: 0.10)
            : MMSColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: responded ? MMSColors.success : MMSColors.warning,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// ================================================================
// META ITEM
// ================================================================

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: MMSColors.textSecondary),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(color: MMSColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}

// ================================================================
// RESPONSE FORM
// ================================================================

class _ResponseForm extends StatefulWidget {
  const _ResponseForm({required this.onSubmit, required this.onCancel});

  final ValueChanged<String> onSubmit;
  final VoidCallback onCancel;

  @override
  State<_ResponseForm> createState() => _ResponseFormState();
}

class _ResponseFormState extends State<_ResponseForm> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final response = _controller.text.trim();

    if (response.isEmpty) {
      return;
    }

    widget.onSubmit(response);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          minLines: 3,
          maxLines: 6,
          textInputAction: TextInputAction.newline,
          decoration: const InputDecoration(
            hintText: 'Write your response...',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            ElevatedButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.send_outlined, size: 17),
              label: const Text('Send Response'),
            ),
            OutlinedButton(
              onPressed: widget.onCancel,
              child: const Text('Cancel'),
            ),
          ],
        ),
      ],
    );
  }
}
