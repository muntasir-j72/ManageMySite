class SiteReport {
  final String id;
  final String projectId;
  final String contractorId;
  final String photoPath;
  final double latitude;
  final double longitude;
  final DateTime capturedAt;
  final String? description;
  final String status;

  const SiteReport({
    required this.id,
    required this.projectId,
    required this.contractorId,
    required this.photoPath,
    required this.latitude,
    required this.longitude,
    required this.capturedAt,
    this.description,
    this.status = 'Submitted',
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'projectId': projectId,
        'contractorId': contractorId,
        'photoPath': photoPath,
        'latitude': latitude,
        'longitude': longitude,
        'capturedAt': capturedAt.toIso8601String(),
        'description': description,
        'status': status,
      };

  factory SiteReport.fromJson(Map<String, Object?> json) {
    final capturedAt = DateTime.tryParse(json['capturedAt'] as String? ?? '');
    final latitude = (json['latitude'] as num?)?.toDouble();
    final longitude = (json['longitude'] as num?)?.toDouble();

    if (capturedAt == null || latitude == null || longitude == null) {
      throw const FormatException('Invalid saved site report.');
    }

    return SiteReport(
      id: json['id'] as String,
      projectId: json['projectId'] as String,
      contractorId: json['contractorId'] as String,
      photoPath: json['photoPath'] as String,
      latitude: latitude,
      longitude: longitude,
      capturedAt: capturedAt,
      description: json['description'] as String?,
      status: json['status'] as String? ?? 'Submitted',
    );
  }
}
