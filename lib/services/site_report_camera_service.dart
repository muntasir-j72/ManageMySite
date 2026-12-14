import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class SiteReportCameraException implements Exception {
  final String message;

  const SiteReportCameraException(this.message);

  @override
  String toString() => message;
}

class SiteReportCameraService {
  SiteReportCameraService({ImagePicker? imagePicker})
      : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  Future<XFile?> capturePhoto() async {
    try {
      final photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (photo == null) return null;

      final directory = await getApplicationDocumentsDirectory();
      final extension = photo.name.contains('.')
          ? photo.name.substring(photo.name.lastIndexOf('.'))
          : '.jpg';
      late final File storedPhoto;
      try {
        storedPhoto = await File(photo.path).copy(
          '${directory.path}${Platform.pathSeparator}'
          'site_report_${DateTime.now().microsecondsSinceEpoch}$extension',
        );
      } on FileSystemException {
        throw const SiteReportCameraException(
          'The captured photo could not be saved on this device. '
          'Check available storage and try again.',
        );
      }
      return XFile(storedPhoto.path);
    } on PlatformException catch (error) {
      if (error.code.toLowerCase().contains('denied')) {
        throw const SiteReportCameraException(
          'Camera permission was denied. Allow camera access in Settings to '
          'capture a site photo.',
        );
      }
      throw SiteReportCameraException(
        error.message ?? 'The camera could not be opened. Please try again.',
      );
    }
  }
}
