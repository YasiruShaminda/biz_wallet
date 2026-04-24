import 'dart:io';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';

class ScannerService {
  /// Prompts the user to scan the front and then back of a business card.
  /// Returns a list of two [File] objects: [frontImage, backImage].
  /// Throws [ScanCancelledException] if the user cancels either scan.
  Future<List<File>> scanCardSides() async {
    final List<File> scannedFiles = [];

    // Scan front side
    final List<String>? frontPaths =
        await CunningDocumentScanner.getPictures(noOfPages: 1, isGalleryImportAllowed: true);

    if (frontPaths == null || frontPaths.isEmpty) {
      throw ScanCancelledException('Front side scan was cancelled.');
    }
    scannedFiles.add(File(frontPaths.first));

    // Scan back side
    final List<String>? backPaths =
        await CunningDocumentScanner.getPictures(noOfPages: 1, isGalleryImportAllowed: true);

    if (backPaths == null || backPaths.isEmpty) {
      throw ScanCancelledException('Back side scan was cancelled.');
    }
    scannedFiles.add(File(backPaths.first));

    return scannedFiles;
  }
}

class ScanCancelledException implements Exception {
  final String message;
  const ScanCancelledException(this.message);

  @override
  String toString() => 'ScanCancelledException: $message';
}
