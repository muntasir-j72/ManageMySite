enum ReportStatus {
  engineerReview,
  builderReview,
  approved,
  readyToPublish,
  published,
  withdrawn,
  contractorRevision,
  engineerRevision,
}

class ReportPhoto {
  final String id;

  /// Remote image URL or local file path.
  ///
  /// Existing web/demo photos continue to use remote URLs.
  /// Contractor-selected photos can use their local device path.
  final String url;

  final String label;
  final double? geoLatitude;
  final double? geoLongitude;

  const ReportPhoto({
    required this.id,
    required this.url,
    this.label = '',
    this.geoLatitude,
    this.geoLongitude,
  });

  ReportPhoto copyWith({
    String? id,
    String? url,
    String? label,
    double? geoLatitude,
    double? geoLongitude,
  }) {
    return ReportPhoto(
      id: id ?? this.id,
      url: url ?? this.url,
      label: label ?? this.label,
      geoLatitude: geoLatitude ?? this.geoLatitude,
      geoLongitude: geoLongitude ?? this.geoLongitude,
    );
  }
}

class Report {
  final String id;
  final String projectId;
  final String title;
  final String content;
  final ReportStatus status;
  final String authorId;
  final DateTime createdAt;

  /// Site/location information shown in report details.
  final String location;

  /// More detailed description of the work/site evidence.
  final String description;

  /// Display name of the person who submitted the report.
  final String submittedBy;

  /// Actual submission timestamp.
  final DateTime? submittedAt;

  /// Photo/site evidence attached to the report.
  final List<ReportPhoto> photos;

  /// Feedback provided during the review workflow.
  final String? feedback;

  /// Reason supplied when a report is declined.
  final String? declineReason;

  /// Person who withdrew the report.
  final String? withdrawnBy;

  /// Reason supplied when a published report is withdrawn.
  final String? withdrawalReason;

  /// Timestamp when the report was published.
  final DateTime? publishedAt;

  /// Timestamp of the latest republish action.
  final DateTime? republishedAt;

  const Report({
    required this.id,
    required this.projectId,
    required this.title,
    required this.content,
    required this.status,
    required this.authorId,
    required this.createdAt,
    this.location = '',
    this.description = '',
    this.submittedBy = '',
    this.submittedAt,
    this.photos = const [],
    this.feedback,
    this.declineReason,
    this.withdrawnBy,
    this.withdrawalReason,
    this.publishedAt,
    this.republishedAt,
  });

  Report copyWith({
    String? id,
    String? projectId,
    String? title,
    String? content,
    ReportStatus? status,
    String? authorId,
    DateTime? createdAt,
    String? location,
    String? description,
    String? submittedBy,
    DateTime? submittedAt,
    List<ReportPhoto>? photos,
    String? feedback,
    String? declineReason,
    String? withdrawnBy,
    String? withdrawalReason,
    DateTime? publishedAt,
    DateTime? republishedAt,
  }) {
    return Report(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      content: content ?? this.content,
      status: status ?? this.status,
      authorId: authorId ?? this.authorId,
      createdAt: createdAt ?? this.createdAt,
      location: location ?? this.location,
      description: description ?? this.description,
      submittedBy: submittedBy ?? this.submittedBy,
      submittedAt: submittedAt ?? this.submittedAt,
      photos: photos ?? this.photos,
      feedback: feedback ?? this.feedback,
      declineReason: declineReason ?? this.declineReason,
      withdrawnBy: withdrawnBy ?? this.withdrawnBy,
      withdrawalReason: withdrawalReason ?? this.withdrawalReason,
      publishedAt: publishedAt ?? this.publishedAt,
      republishedAt: republishedAt ?? this.republishedAt,
    );
  }
}