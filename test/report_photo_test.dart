import 'package:flutter_test/flutter_test.dart';
import 'package:manage_my_site/models/report.dart';

void main() {
  test('geo coordinates are retained when a photo is copied', () {
    const photo = ReportPhoto(
      id: 'site-photo',
      url: '/tmp/site-photo.jpg',
      geoLatitude: 40.7128,
      geoLongitude: -74.0060,
    );

    final updatedPhoto = photo.copyWith(label: 'Foundation work');

    expect(updatedPhoto.label, 'Foundation work');
    expect(updatedPhoto.geoLatitude, 40.7128);
    expect(updatedPhoto.geoLongitude, -74.0060);
  });
}
