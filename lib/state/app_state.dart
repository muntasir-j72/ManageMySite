import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/project.dart';
import '../models/report.dart';
import '../models/site_report.dart';
import '../models/team_member.dart';
import '../models/user.dart';
import '../services/storage_service.dart';

class ProjectQuery {
  final String id;
  final String subject;
  final String message;
  final String submittedBy;
  final UserRole submittedByRole;
  final DateTime createdAt;
  final String status;
  final String? response;
  final DateTime? respondedAt;
  final String? respondedBy;

  const ProjectQuery({
    required this.id,
    required this.subject,
    required this.message,
    required this.submittedBy,
    required this.submittedByRole,
    required this.createdAt,
    this.status = 'Awaiting Response',
    this.response,
    this.respondedAt,
    this.respondedBy,
  });

  ProjectQuery copyWith({
    String? id,
    String? subject,
    String? message,
    String? submittedBy,
    UserRole? submittedByRole,
    DateTime? createdAt,
    String? status,
    String? response,
    bool clearResponse = false,
    DateTime? respondedAt,
    bool clearRespondedAt = false,
    String? respondedBy,
    bool clearRespondedBy = false,
  }) {
    return ProjectQuery(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      message: message ?? this.message,
      submittedBy: submittedBy ?? this.submittedBy,
      submittedByRole: submittedByRole ?? this.submittedByRole,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      response: clearResponse ? null : response ?? this.response,
      respondedAt:
      clearRespondedAt ? null : respondedAt ?? this.respondedAt,
      respondedBy:
      clearRespondedBy ? null : respondedBy ?? this.respondedBy,
    );
  }
}

class AppState extends ChangeNotifier {
  AppState({
    StorageService? storageService,
  }) : _storage = storageService ?? StorageService();

  final StorageService _storage;

  UserRole? _selectedRole;
  Project? _selectedProject;

  bool _isInitialized = false;
  bool _rememberMe = false;

  // ---------------------------------------------------------------------------
  // Team management state
  // ---------------------------------------------------------------------------

  final List<TeamMember> _teamMembers = List<TeamMember>.from(
    MockData.teamMembers,
  );

  // ---------------------------------------------------------------------------
  // Report state
  // ---------------------------------------------------------------------------

  final List<Report> _reports = List<Report>.from(
    MockData.reports,
  );

  final List<SiteReport> _siteReports = [];

  // ---------------------------------------------------------------------------
  // Query state
  // ---------------------------------------------------------------------------

  final List<ProjectQuery> _queries = [];

  // ---------------------------------------------------------------------------
  // Session state
  // ---------------------------------------------------------------------------

  UserRole? get selectedRole => _selectedRole;

  Project? get selectedProject => _selectedProject;

  bool get isInitialized => _isInitialized;

  bool get rememberMe => _rememberMe;

  bool get isLoggedIn => _selectedRole != null;

  String? get currentUserId {
    final role = _selectedRole;
    if (role == null) return null;

    for (final user in MockData.users) {
      if (user.role == role) return user.id;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Team getters
  // ---------------------------------------------------------------------------

  List<TeamMember> get teamMembers =>
      List<TeamMember>.unmodifiable(_teamMembers);

  List<TeamMember> teamMembersForProject(String projectId) {
    return _teamMembers
        .where((member) => member.projectId == projectId)
        .toList(growable: false);
  }

  TeamMember? getTeamMember(String memberId) {
    for (final member in _teamMembers) {
      if (member.id == memberId) {
        return member;
      }
    }

    return null;
  }

  // ---------------------------------------------------------------------------
  // Report getters
  // ---------------------------------------------------------------------------

  List<Report> get reports => List<Report>.unmodifiable(_reports);

  List<SiteReport> get siteReports =>
      List<SiteReport>.unmodifiable(_siteReports);

  List<SiteReport> get mySiteReports {
    final userId = currentUserId;
    if (userId == null) return const [];

    return _siteReports
        .where((report) => report.contractorId == userId)
        .toList(growable: false);
  }

  List<Report> reportsForProject(String projectId) {
    return _reports
        .where((report) => report.projectId == projectId)
        .toList(growable: false);
  }

  List<Report> reportsByStatus(ReportStatus status) {
    return _reports
        .where((report) => report.status == status)
        .toList(growable: false);
  }

  List<Report> reportsByAuthor(String authorId) {
    return _reports
        .where((report) => report.authorId == authorId)
        .toList(growable: false);
  }

  List<Report> get publishedReports {
    return reportsByStatus(ReportStatus.published);
  }

  List<Report> get withdrawnReports {
    return reportsByStatus(ReportStatus.withdrawn);
  }

  List<Report> get engineerReviewReports {
    return reportsByStatus(ReportStatus.engineerReview);
  }

  List<Report> get builderReviewReports {
    return reportsByStatus(ReportStatus.builderReview);
  }

  List<Report> get contractorRevisionReports {
    return reportsByStatus(ReportStatus.contractorRevision);
  }

  List<Report> get engineerRevisionReports {
    return reportsByStatus(ReportStatus.engineerRevision);
  }

  List<Report> get readyToPublishReports {
    return reportsByStatus(ReportStatus.readyToPublish);
  }

  Report? getReport(String reportId) {
    for (final report in _reports) {
      if (report.id == reportId) {
        return report;
      }
    }

    return null;
  }

  String? reportFeedback(String reportId) {
    return getReport(reportId)?.feedback;
  }

  String? reportDeclineReason(String reportId) {
    return getReport(reportId)?.declineReason;
  }

  String? reportWithdrawalReason(String reportId) {
    return getReport(reportId)?.withdrawalReason;
  }

  DateTime? reportPublishedAt(String reportId) {
    return getReport(reportId)?.publishedAt;
  }

  DateTime? reportRepublishedAt(String reportId) {
    return getReport(reportId)?.republishedAt;
  }

  // ---------------------------------------------------------------------------
  // Query getters
  // ---------------------------------------------------------------------------

  List<ProjectQuery> get queries =>
      List<ProjectQuery>.unmodifiable(_queries);

  int get totalQueryCount => _queries.length;

  int get awaitingQueryCount {
    return _queries
        .where((query) => query.status == 'Awaiting Response')
        .length;
  }

  int get respondedQueryCount {
    return _queries
        .where((query) => query.status == 'Responded')
        .length;
  }

  List<ProjectQuery> get myQueries {
    final role = _selectedRole;

    if (role == null) {
      return const [];
    }

    return _queries
        .where((query) => query.submittedByRole == role)
        .toList(growable: false);
  }

  List<ProjectQuery> get incomingQueries {
    return List<ProjectQuery>.unmodifiable(_queries);
  }

  ProjectQuery? getQuery(String queryId) {
    for (final query in _queries) {
      if (query.id == queryId) {
        return query;
      }
    }

    return null;
  }

  List<ProjectQuery> searchQueries(String search) {
    final value = search.trim().toLowerCase();

    if (value.isEmpty) {
      return queries;
    }

    return _queries
        .where(
          (query) =>
      query.subject.toLowerCase().contains(value) ||
          query.message.toLowerCase().contains(value) ||
          query.status.toLowerCase().contains(value) ||
          query.submittedBy.toLowerCase().contains(value) ||
          (query.response?.toLowerCase().contains(value) ?? false),
    )
        .toList(growable: false);
  }

  // ---------------------------------------------------------------------------
  // Session initialization
  // ---------------------------------------------------------------------------

  Future<void> init() async {
    if (_isInitialized) return;

    _siteReports
      ..clear()
      ..addAll(await _storage.getSiteReports());

    final savedRole = await _storage.getRole();
    final sessionValid = savedRole != null ? await _storage.isSessionValid() : false;

    _selectedRole = sessionValid ? savedRole : null;
    _rememberMe = sessionValid;

    if (!sessionValid) {
      await _storage.clearSession();
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setRole(UserRole role) async {
    _selectedRole = role;
    _selectedProject = null;

    await _storage.saveRole(role);

    _rememberMe = true;

    notifyListeners();
  }

  Future<void> login({
    required UserRole role,
    required bool rememberMe,
  }) async {
    _selectedRole = role;
    _rememberMe = rememberMe;
    _selectedProject = null;

    await _storage.saveSession(role, rememberMe: rememberMe);

    notifyListeners();
  }

  Future<void> changeRole() async {
    _selectedRole = null;
    _selectedProject = null;
    _rememberMe = false;

    await _storage.clearSession();

    notifyListeners();
  }

  void selectProject(Project project) {
    _selectedProject = project;
    notifyListeners();
  }

  Future<void> addSiteReport(SiteReport report) async {
    if (_selectedRole != UserRole.contractor) {
      throw StateError('Only contractors can submit site reports.');
    }
    if (report.contractorId != currentUserId) {
      throw StateError('The site report contractor does not match the session.');
    }
    if (!MockData.projects.any((project) => project.id == report.projectId)) {
      throw StateError('The site report project is not available.');
    }

    _siteReports.insert(0, report);
    try {
      await _storage.saveSiteReports(_siteReports);
    } catch (_) {
      _siteReports.remove(report);
      rethrow;
    }
    notifyListeners();
  }

  Future<void> logout() async {
    _selectedRole = null;
    _selectedProject = null;
    _rememberMe = false;

    await _storage.clearSession();

    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Team management actions
  // ---------------------------------------------------------------------------

  void addTeamMember({
    required String name,
    required UserRole role,
    required String projectId,
  }) {
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) return;

    final member = TeamMember(
      id: 'tm_${DateTime.now().microsecondsSinceEpoch}',
      name: trimmedName,
      role: role,
      projectId: projectId,
    );

    _teamMembers.add(member);
    notifyListeners();
  }

  void updateTeamMemberRole({
    required String memberId,
    required UserRole role,
  }) {
    final index = _teamMembers.indexWhere(
          (member) => member.id == memberId,
    );

    if (index == -1) return;

    final currentMember = _teamMembers[index];

    _teamMembers[index] = TeamMember(
      id: currentMember.id,
      name: currentMember.name,
      role: role,
      projectId: currentMember.projectId,
    );

    notifyListeners();
  }

  void removeTeamMember(String memberId) {
    final index = _teamMembers.indexWhere(
          (member) => member.id == memberId,
    );

    if (index == -1) return;

    _teamMembers.removeAt(index);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Query actions
  // ---------------------------------------------------------------------------

  void addQuery({
    required String subject,
    required String message,
  }) {
    final trimmedSubject = subject.trim();
    final trimmedMessage = message.trim();

    if (trimmedSubject.isEmpty || trimmedMessage.isEmpty) {
      return;
    }

    final role = _selectedRole;

    if (role == null) {
      return;
    }

    final query = ProjectQuery(
      id: 'query_${DateTime.now().microsecondsSinceEpoch}',
      subject: trimmedSubject,
      message: trimmedMessage,
      submittedBy: _currentUserName(),
      submittedByRole: role,
      createdAt: DateTime.now(),
    );

    _queries.insert(0, query);
    notifyListeners();
  }

  void respondToQuery(
      String queryId,
      String response,
      ) {
    final trimmedResponse = response.trim();

    if (trimmedResponse.isEmpty) {
      return;
    }

    final role = _selectedRole;

    if (role != UserRole.builder) {
      return;
    }

    final index = _queries.indexWhere(
          (query) => query.id == queryId,
    );

    if (index == -1) {
      return;
    }

    final query = _queries[index];

    _queries[index] = query.copyWith(
      status: 'Responded',
      response: trimmedResponse,
      respondedAt: DateTime.now(),
      respondedBy: _currentUserName(),
    );

    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Report workflow actions
  // ---------------------------------------------------------------------------

  void approveReport(String reportId) {
    _updateReport(
      reportId,
          (report) => _replaceReport(
        report,
        status: ReportStatus.builderReview,
        clearFeedback: true,
        clearDeclineReason: true,
      ),
    );
  }

  void declineReport(
      String reportId, {
        String? reason,
      }) {
    _updateReport(
      reportId,
          (report) => _replaceReport(
        report,
        status: ReportStatus.contractorRevision,
        clearFeedback: true,
        declineReason: _nullableTrim(reason),
        setDeclineReason: true,
      ),
    );
  }

  void builderApproveReport(String reportId) {
    _updateReport(
      reportId,
          (report) => _replaceReport(
        report,
        status: ReportStatus.readyToPublish,
        clearFeedback: true,
        clearDeclineReason: true,
      ),
    );
  }

  void builderDeclineReport(
      String reportId, {
        String? reason,
      }) {
    _updateReport(
      reportId,
          (report) => _replaceReport(
        report,
        status: ReportStatus.engineerRevision,
        clearFeedback: true,
        declineReason: _nullableTrim(reason),
        setDeclineReason: true,
      ),
    );
  }

  void publishReport(String reportId) {
    final publishedAt = DateTime.now();

    _updateReport(
      reportId,
          (report) => _replaceReport(
        report,
        status: ReportStatus.published,
        clearFeedback: true,
        clearDeclineReason: true,
        clearWithdrawalReason: true,
        clearWithdrawnBy: true,
        publishedAt: publishedAt,
        setPublishedAt: true,
      ),
    );
  }

  void republishReport(String reportId) {
    final republishedAt = DateTime.now();

    _updateReport(
      reportId,
          (report) => _replaceReport(
        report,
        status: ReportStatus.published,
        publishedAt: report.publishedAt ?? republishedAt,
        setPublishedAt: true,
        republishedAt: republishedAt,
        setRepublishedAt: true,
      ),
    );
  }

  void withdrawReport(
      String reportId, {
        String? reason,
      }) {
    final withdrawalReason = _nullableTrim(reason);

    _updateReport(
      reportId,
          (report) => _replaceReport(
        report,
        status: ReportStatus.withdrawn,
        withdrawnBy: _currentUserName(),
        setWithdrawnBy: true,
        withdrawalReason: withdrawalReason,
        setWithdrawalReason: true,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Contractor report revision / evidence update
  // ---------------------------------------------------------------------------

  /// Resubmits an existing contractor report after revision.
  ///
  /// This preserves the existing report information while replacing the
  /// editable contractor fields and evidence photos.
  ///
  /// The report returns to Engineer Review after a successful resubmission.
  void resubmitReport(
      String reportId, {
        String? title,
        String? content,
        String? location,
        String? description,
        List<ReportPhoto>? photos,
      }) {
    final report = getReport(reportId);

    if (report == null) {
      return;
    }

    if (_selectedRole != UserRole.contractor) {
      return;
    }

    if (report.status != ReportStatus.contractorRevision &&
        report.status != ReportStatus.engineerRevision) {
      return;
    }

    final nextTitle = title?.trim();
    final nextContent = content?.trim();
    final nextLocation = location?.trim();
    final nextDescription = description?.trim();

    _updateReport(
      reportId,
          (currentReport) => Report(
        id: currentReport.id,
        projectId: currentReport.projectId,
        title: nextTitle == null || nextTitle.isEmpty
            ? currentReport.title
            : nextTitle,
        content: nextContent == null || nextContent.isEmpty
            ? currentReport.content
            : nextContent,
        status: ReportStatus.engineerReview,
        authorId: currentReport.authorId,
        createdAt: currentReport.createdAt,
        location: nextLocation == null || nextLocation.isEmpty
            ? currentReport.location
            : nextLocation,
        description: nextDescription == null || nextDescription.isEmpty
            ? currentReport.description
            : nextDescription,
        submittedBy: currentReport.submittedBy.isEmpty
            ? _currentUserName()
            : currentReport.submittedBy,
        submittedAt: DateTime.now(),
        photos: photos ?? currentReport.photos,
        feedback: null,
        declineReason: null,
        withdrawnBy: currentReport.withdrawnBy,
        withdrawalReason: currentReport.withdrawalReason,
        publishedAt: currentReport.publishedAt,
        republishedAt: currentReport.republishedAt,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Report feedback
  // ---------------------------------------------------------------------------

  void setReportFeedback(
      String reportId,
      String feedback,
      ) {
    final value = feedback.trim();

    _updateReport(
      reportId,
          (report) => _replaceReport(
        report,
        feedback: value.isEmpty ? null : value,
        setFeedback: true,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Report helpers
  // ---------------------------------------------------------------------------

  Report _replaceReport(
      Report report, {
        ReportStatus? status,

        String? feedback,
        bool setFeedback = false,
        bool clearFeedback = false,

        String? declineReason,
        bool setDeclineReason = false,
        bool clearDeclineReason = false,

        String? withdrawnBy,
        bool setWithdrawnBy = false,
        bool clearWithdrawnBy = false,

        String? withdrawalReason,
        bool setWithdrawalReason = false,
        bool clearWithdrawalReason = false,

        DateTime? publishedAt,
        bool setPublishedAt = false,
        bool clearPublishedAt = false,

        DateTime? republishedAt,
        bool setRepublishedAt = false,
        bool clearRepublishedAt = false,
      }) {
    final resolvedFeedback = clearFeedback
        ? null
        : setFeedback
        ? feedback
        : report.feedback;

    final resolvedDeclineReason = clearDeclineReason
        ? null
        : setDeclineReason
        ? declineReason
        : report.declineReason;

    final resolvedWithdrawnBy = clearWithdrawnBy
        ? null
        : setWithdrawnBy
        ? withdrawnBy
        : report.withdrawnBy;

    final resolvedWithdrawalReason = clearWithdrawalReason
        ? null
        : setWithdrawalReason
        ? withdrawalReason
        : report.withdrawalReason;

    final resolvedPublishedAt = clearPublishedAt
        ? null
        : setPublishedAt
        ? publishedAt
        : report.publishedAt;

    final resolvedRepublishedAt = clearRepublishedAt
        ? null
        : setRepublishedAt
        ? republishedAt
        : report.republishedAt;

    return Report(
      id: report.id,
      projectId: report.projectId,
      title: report.title,
      content: report.content,
      status: status ?? report.status,
      authorId: report.authorId,
      createdAt: report.createdAt,
      location: report.location,
      description: report.description,
      submittedBy: report.submittedBy,
      submittedAt: report.submittedAt,
      photos: report.photos,
      feedback: resolvedFeedback,
      declineReason: resolvedDeclineReason,
      withdrawnBy: resolvedWithdrawnBy,
      withdrawalReason: resolvedWithdrawalReason,
      publishedAt: resolvedPublishedAt,
      republishedAt: resolvedRepublishedAt,
    );
  }

  void _updateReport(
      String reportId,
      Report Function(Report report) update,
      ) {
    final index = _reports.indexWhere(
          (report) => report.id == reportId,
    );

    if (index == -1) return;

    _reports[index] = update(_reports[index]);

    notifyListeners();
  }

  String? _nullableTrim(String? value) {
    final trimmed = value?.trim();

    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }

    return trimmed;
  }

  String _currentUserName() {
    switch (_selectedRole) {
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

      case null:
        return 'ManageMySite';
    }
  }
}