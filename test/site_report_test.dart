import 'package:flutter_test/flutter_test.dart';
import 'package:manage_my_site/models/site_report.dart';

void main() {
  test('site report preserves its geo-tagged submission data', () {
    final capturedAt = DateTime.utc(2026, 10, 7, 7, 35);
    final report = SiteReport(
      id: 'site-report-1',
      projectId: 'p2',
      contractorId: 'u3',
      photoPath: '/documents/site-report.jpg',
      latitude: 18.5204,
      longitude: 73.8567,
      capturedAt: capturedAt,
      description: 'Concrete work is in progress.',
    );

    final restored = SiteReport.fromJson(report.toJson());

    expect(restored.id, report.id);
    expect(restored.projectId, report.projectId);
    expect(restored.contractorId, report.contractorId);
    expect(restored.photoPath, report.photoPath);
    expect(restored.latitude, report.latitude);
    expect(restored.longitude, report.longitude);
    expect(restored.capturedAt, capturedAt);
    expect(restored.description, report.description);
    expect(restored.status, 'Submitted');
  });

  test('site report description is optional', () {
    final report = SiteReport(
      id: 'site-report-2',
      projectId: 'p2',
      contractorId: 'u3',
      photoPath: '/documents/site-report.jpg',
      latitude: 18.5204,
      longitude: 73.8567,
      capturedAt: DateTime.utc(2026, 10, 7),
    );

    expect(report.description, isNull);
  });
}
