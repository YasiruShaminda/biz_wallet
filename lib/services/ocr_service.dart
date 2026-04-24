import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  final TextRecognizer _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  /// Processes an image file and returns the raw extracted text.
  Future<String> extractText(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final RecognizedText result = await _recognizer.processImage(inputImage);
    return result.text;
  }

  /// Parses structured contact data out of raw OCR text.
  ParsedCardData parseCardData(String rawText) {
    final phones = _extractPhones(rawText);
    final emails = _extractEmails(rawText);
    final website = _extractWebsite(rawText);
    final address = _extractAddress(rawText);

    // Remove extracted structured data lines to isolate name/business lines
    final cleanedLines = rawText
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .where((line) => !_phoneRegex.hasMatch(line))
        .where((line) => !_emailRegex.hasMatch(line))
        .where((line) => !_websiteRegex.hasMatch(line))
        .toList();

    return ParsedCardData(
      phones: phones,
      emails: emails,
      website: website,
      address: address,
      remainingLines: cleanedLines,
    );
  }

  // Phone: international and local formats
  static final RegExp _phoneRegex = RegExp(
    r'(\+?\d[\d\s\-().]{7,}\d)',
    caseSensitive: false,
  );

  // Email
  static final RegExp _emailRegex = RegExp(
    r'[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}',
  );

  // Website
  static final RegExp _websiteRegex = RegExp(
    r'(https?://)?www\.[a-zA-Z0-9\-]+\.[a-zA-Z]{2,}[/\w.\-?=&%]*',
    caseSensitive: false,
  );

  // Simple address heuristic: line containing a number followed by a word + street keywords
  static final RegExp _addressRegex = RegExp(
    r'\d+\s+[\w\s,]+(?:street|st|avenue|ave|road|rd|blvd|boulevard|lane|ln|drive|dr|way|court|ct|place|pl|sector|suite|floor|level)',
    caseSensitive: false,
  );

  List<String> _extractPhones(String text) {
    return _phoneRegex
        .allMatches(text)
        .map((m) => m.group(0)!.trim())
        .where((p) => p.replaceAll(RegExp(r'\D'), '').length >= 7)
        .toSet()
        .toList();
  }

  List<String> _extractEmails(String text) {
    return _emailRegex
        .allMatches(text)
        .map((m) => m.group(0)!.toLowerCase())
        .toSet()
        .toList();
  }

  String _extractWebsite(String text) {
    final match = _websiteRegex.firstMatch(text);
    return match?.group(0)?.trim() ?? '';
  }

  String _extractAddress(String text) {
    final match = _addressRegex.firstMatch(text);
    return match?.group(0)?.trim() ?? '';
  }

  void dispose() {
    _recognizer.close();
  }
}

class ParsedCardData {
  final List<String> phones;
  final List<String> emails;
  final String website;
  final String address;
  final List<String> remainingLines;

  const ParsedCardData({
    required this.phones,
    required this.emails,
    required this.website,
    required this.address,
    required this.remainingLines,
  });
}
