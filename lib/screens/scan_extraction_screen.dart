import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/biz_card.dart';
import '../providers/card_provider.dart';
import '../services/ocr_service.dart';
import '../services/scanner_service.dart';
import 'card_detail_screen.dart';

class ScanExtractionScreen extends StatefulWidget {
  const ScanExtractionScreen({super.key});

  @override
  State<ScanExtractionScreen> createState() => _ScanExtractionScreenState();
}

class _ScanExtractionScreenState extends State<ScanExtractionScreen> {
  final _scannerService = ScannerService();
  final _ocrService = OcrService();

  File? _frontImage;
  File? _backImage;
  bool _isScanning = false;
  bool _isExtracting = false;
  bool _extractionComplete = false;

  // Editable fields
  late TextEditingController _businessNameCtrl;
  late TextEditingController _ownerNameCtrl;
  late TextEditingController _jobTitleCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _websiteCtrl;
  late TextEditingController _noteCtrl;
  List<String> _phones = [];
  List<String> _emails = [];

  @override
  void initState() {
    super.initState();
    _businessNameCtrl = TextEditingController();
    _ownerNameCtrl = TextEditingController();
    _jobTitleCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _emailCtrl = TextEditingController();
    _addressCtrl = TextEditingController();
    _websiteCtrl = TextEditingController();
    _noteCtrl = TextEditingController();

    // Auto-start scanning
    WidgetsBinding.instance.addPostFrameCallback((_) => _startScan());
  }

  @override
  void dispose() {
    _businessNameCtrl.dispose();
    _ownerNameCtrl.dispose();
    _jobTitleCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _websiteCtrl.dispose();
    _noteCtrl.dispose();
    _ocrService.dispose();
    super.dispose();
  }

  Future<void> _startScan() async {
    setState(() => _isScanning = true);
    try {
      // --- Scan front side ---
      final frontFile = await _scannerService.scanOneSide();
      if (frontFile == null) {
        if (mounted) Navigator.pop(context);
        return;
      }
      setState(() => _frontImage = frontFile);

      // --- Ask whether there is a back side ---
      final hasBack = await _askHasBackSide();
      File? backFile;
      if (hasBack) {
        backFile = await _scannerService.scanOneSide();
        // If user cancels back-side capture we continue with front only.
      }

      setState(() {
        _backImage = backFile;
        _isScanning = false;
        _isExtracting = true;
      });
      await _runOcr();
    } catch (e) {
      setState(() => _isScanning = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scan failed: $e'), backgroundColor: const Color(0xFF3D1414)),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<bool> _askHasBackSide() async {
    if (!mounted) return false;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F1524),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Back Side?',
          style: TextStyle(color: Color(0xFFE0E8F0), fontFamily: 'Inter'),
        ),
        content: const Text(
          'Does this business card have a back side to scan?',
          style: TextStyle(color: Color(0xFFA0B4C4), fontFamily: 'Inter'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'No, Front Only',
              style: TextStyle(color: Color(0xFFA0B4C4), fontFamily: 'Inter'),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Yes, Scan Back',
              style: TextStyle(color: Color(0xFF7DD3FC), fontFamily: 'Inter'),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _runOcr() async {
    try {
      final frontText = await _ocrService.extractText(_frontImage!);
      final backText =
          _backImage != null ? await _ocrService.extractText(_backImage!) : '';
      final combined =
          backText.isNotEmpty ? '$frontText\n$backText' : frontText;
      final parsed = _ocrService.parseCardData(combined);

      _phones = parsed.phones;
      _emails = parsed.emails;

      // Try to guess business name and owner name from remaining lines
      final lines = parsed.remainingLines;
      if (lines.isNotEmpty) _businessNameCtrl.text = lines[0];
      if (lines.length > 1) _ownerNameCtrl.text = lines[1];
      if (lines.length > 2) _jobTitleCtrl.text = lines[2];

      _phoneCtrl.text = _phones.join(', ');
      _emailCtrl.text = _emails.join(', ');
      _addressCtrl.text = parsed.address;
      _websiteCtrl.text = parsed.website;

      setState(() {
        _isExtracting = false;
        _extractionComplete = true;
      });
    } catch (e) {
      setState(() {
        _isExtracting = false;
        _extractionComplete = true;
      });
    }
  }

  Future<void> _saveCard() async {
    if (_frontImage == null) return;

    final phones = _phoneCtrl.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final emails = _emailCtrl.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final draft = BizCard(
      id: '',
      businessName: _businessNameCtrl.text.trim(),
      ownerName: _ownerNameCtrl.text.trim(),
      jobTitle: _jobTitleCtrl.text.trim(),
      phones: phones,
      emails: emails,
      address: _addressCtrl.text.trim(),
      website: _websiteCtrl.text.trim(),
      customNote: _noteCtrl.text.trim(),
      createdAt: DateTime.now(),
    );

    final provider = context.read<CardProvider>();
    final saved = await provider.addCard(
      draft: draft,
      frontImageFile: _frontImage!,
      backImageFile: _backImage,
    );

    if (!mounted) return;
    if (saved != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => CardDetailScreen(card: saved)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Save failed.'),
          backgroundColor: const Color(0xFF3D1414),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Stack(
        children: [
          // Content
          if (_isScanning)
            _buildScanningPlaceholder()
          else if (_frontImage != null)
            _buildExtractionView(),

          // Loading overlay for extract/save
          if (_isExtracting)
            Container(
              color: const Color(0xBB0A0E1A),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Color(0xFF7DD3FC)),
                    SizedBox(height: 16),
                    Text('Extracting card details…',
                        style: TextStyle(color: Color(0xFF7DD3FC), fontFamily: 'Inter')),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildScanningPlaceholder() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.crop_free, color: Color(0xFF7DD3FC), size: 72),
          SizedBox(height: 20),
          Text(
            'Position the card and scan\nFront side, then Back side.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFA0B4C4), fontSize: 16, fontFamily: 'Inter'),
          ),
        ],
      ),
    );
  }

  Widget _buildExtractionView() {
    return Column(
      children: [
        // ── Top App Bar ──────────────────────────────────────────
        Container(
          color: const Color(0x990A0E1A),
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            left: 8,
            right: 8,
            bottom: 8,
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF7DD3FC)),
                onPressed: () => Navigator.pop(context),
              ),
              const Expanded(
                child: Text(
                  'GLACIER',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF7DD3FC),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              // Confirm/save button
              Consumer<CardProvider>(
                builder: (_, provider, __) => IconButton(
                  icon: provider.isLoading
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF7DD3FC)))
                      : const Icon(Icons.done, color: Color(0xFF7DD3FC)),
                  onPressed: provider.isLoading ? null : _saveCard,
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: CustomScrollView(
            slivers: [
              // Scanned image strip
              SliverToBoxAdapter(
                child: Container(
                  height: 220,
                  color: const Color(0xFF0F1524),
                  child: Stack(
                    children: [
                      if (_frontImage != null)
                        Positioned.fill(
                          child: Image.file(
                            _frontImage!,
                            fit: BoxFit.cover,
                            color: const Color(0x33000000),
                            colorBlendMode: BlendMode.darken,
                          ),
                        ),
                      // Scan line
                      const Positioned(
                        left: 12,
                        right: 12,
                        child: Divider(
                          thickness: 2,
                          color: Color(0xCC7DD3FC),
                        ),
                        top: 110,
                      ),
                      // Corner markers
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0x4D7DD3FC), width: 1.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      // Status badge
                      Positioned(
                        top: 14,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xBF0F1524),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0x337DD3FC)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF7DD3FC),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _extractionComplete
                                      ? 'Extraction Complete'
                                      : 'Processing…',
                                  style: const TextStyle(
                                    color: Color(0xFF7DD3FC),
                                    fontSize: 12,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Extraction form (bottom panel)
              SliverToBoxAdapter(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xCC0A0E1A),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    border: Border(top: BorderSide(color: Color(0x1A7DD3FC))),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Review Details',
                        style: TextStyle(
                          color: Color(0xFFE0E8F0),
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tap any field to edit the extracted information.',
                        style: TextStyle(color: Color(0xFFA0B4C4), fontSize: 13, fontFamily: 'Inter'),
                      ),
                      const SizedBox(height: 24),
                      _buildField('BUSINESS NAME', _businessNameCtrl, TextInputType.text),
                      _buildField('OWNER NAME', _ownerNameCtrl, TextInputType.text),
                      _buildField('JOB TITLE', _jobTitleCtrl, TextInputType.text),
                      _buildField('PHONE NUMBERS (comma separated)', _phoneCtrl, TextInputType.phone),
                      _buildField('EMAIL ADDRESSES (comma separated)', _emailCtrl, TextInputType.emailAddress),
                      _buildField('ADDRESS', _addressCtrl, TextInputType.streetAddress, maxLines: 2),
                      _buildField('WEBSITE', _websiteCtrl, TextInputType.url),
                      _buildField('NOTES', _noteCtrl, TextInputType.multiline, maxLines: 3),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: _GlassButton(
                              label: 'Rescan',
                              onTap: () {
                                setState(() {
                                  _frontImage = null;
                                  _backImage = null;
                                  _extractionComplete = false;
                                  _isScanning = false;
                                  _isExtracting = false;
                                  _businessNameCtrl.clear();
                                  _ownerNameCtrl.clear();
                                  _jobTitleCtrl.clear();
                                  _phoneCtrl.clear();
                                  _emailCtrl.clear();
                                  _addressCtrl.clear();
                                  _websiteCtrl.clear();
                                  _noteCtrl.clear();
                                });
                                _startScan();
                              },
                              filled: false,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Consumer<CardProvider>(
                              builder: (_, provider, __) => _GlassButton(
                                label: provider.isLoading ? 'Saving…' : 'Save Card',
                                onTap: provider.isLoading ? null : _saveCard,
                                filled: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, TextInputType type, {int maxLines = 1}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0x990F1524),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x0DFFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFA0B4C4),
              fontSize: 11,
              letterSpacing: 1.2,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: ctrl,
                  keyboardType: type,
                  maxLines: maxLines,
                  style: const TextStyle(
                    color: Color(0xFFE0E8F0),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Inter',
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                  ),
                ),
              ),
              const Icon(Icons.edit_outlined, color: Color(0x80A0B4C4), size: 18),
            ],
          ),
        ],
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool filled;

  const _GlassButton({required this.label, required this.onTap, required this.filled});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: filled ? const Color(0x337DD3FC) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: filled ? const Color(0x667DD3FC) : const Color(0x337DD3FC),
          ),
          boxShadow: filled
              ? [const BoxShadow(color: Color(0x1A7DD3FC), blurRadius: 16)]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF7DD3FC),
              fontWeight: FontWeight.w600,
              fontSize: 15,
              fontFamily: 'Inter',
            ),
          ),
        ),
      ),
    );
  }
}
