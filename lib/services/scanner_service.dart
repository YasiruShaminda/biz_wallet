import 'dart:io';
import 'package:edge_detection/edge_detection.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class ScannerService {
  /// Opens the native document scanner with edge detection.
  /// Returns the cropped [File], or `null` if the user cancelled or
  /// camera permission was denied.
  Future<File?> scanOneSide() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) return null;

    final dir = await getApplicationSupportDirectory();
    final imagePath = p.join(
      dir.path,
      '${(DateTime.now().millisecondsSinceEpoch / 1000).round()}.jpeg',
    );

    final success = await EdgeDetection.detectEdge(
      imagePath,
      canUseGallery: false,
      androidScanTitle: 'Scan Business Card',
      androidCropTitle: 'Adjust & Crop',
      androidCropBlackWhiteTitle: 'B&W',
      androidCropReset: 'Reset',
    );

    if (!success) return null;
    return File(imagePath);
  }
}
