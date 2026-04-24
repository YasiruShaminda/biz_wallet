import 'dart:io';
import 'package:image_picker/image_picker.dart';

class ScannerService {
  final ImagePicker _picker = ImagePicker();

  /// Opens the camera to capture a single card side.
  /// Returns a [File] if the user takes the photo, or `null` if cancelled.
  Future<File?> scanOneSide() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (photo == null) return null;
    return File(photo.path);
  }
}

class ScanCancelledException implements Exception {
  final String message;
  const ScanCancelledException(this.message);

  @override
  String toString() => 'ScanCancelledException: $message';
}
