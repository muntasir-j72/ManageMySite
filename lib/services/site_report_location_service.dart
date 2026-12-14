import 'package:geolocator/geolocator.dart';

class SiteReportLocationException implements Exception {
  final String message;

  const SiteReportLocationException(this.message);

  @override
  String toString() => message;
}

class SiteReportLocationService {
  Future<Position> captureCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const SiteReportLocationException(
        'Location services are turned off. Enable GPS to capture the site '
        'location.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const SiteReportLocationException(
        'Location permission is required for a geo-tagged site report. '
        'Allow location access in Settings and try again.',
      );
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } on LocationServiceDisabledException {
      throw const SiteReportLocationException(
        'Location services are turned off. Enable GPS to capture the site '
        'location.',
      );
    } on PermissionDeniedException {
      throw const SiteReportLocationException(
        'Location permission is required for a geo-tagged site report. '
        'Allow location access in Settings and try again.',
      );
    }
  }
}
