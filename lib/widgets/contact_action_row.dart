import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import '../models/biz_card.dart';

/// A single tappable row that shows an icon + label and triggers an action.
class ContactActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sublabel;
  final VoidCallback onTap;

  const ContactActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0x990F1524),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0x1A7DD3FC)),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFF202C42),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x0DFFFFFF)),
              ),
              child: Icon(icon, color: const Color(0xFF7DD3FC), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFFA0B4C4),
                      fontSize: 12,
                      fontFamily: 'Inter',
                    ),
                  ),
                  Text(
                    sublabel,
                    style: const TextStyle(
                      color: Color(0xFFE0E8F0),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFFA0B4C4), size: 20),
          ],
        ),
      ),
    );
  }
}

// ─── Action helpers ─────────────────────────────────────────────────────────

Future<void> launchPhone(BuildContext context, String phone) async {
  final uri = Uri(scheme: 'tel', path: phone);
  if (!await launchUrl(uri)) {
    _showSnack(context, 'Could not open dialer.');
  }
}

Future<void> launchEmail(BuildContext context, String email) async {
  final uri = Uri(scheme: 'mailto', path: email);
  if (!await launchUrl(uri)) {
    _showSnack(context, 'Could not open email client.');
  }
}

Future<void> launchMaps(BuildContext context, String address) async {
  final encodedAddress = Uri.encodeComponent(address);
  final uri = Uri.parse('geo:0,0?q=$encodedAddress');
  if (!await launchUrl(uri)) {
    // Fallback to web maps
    final webUri = Uri.parse('https://maps.google.com/?q=$encodedAddress');
    await launchUrl(webUri, mode: LaunchMode.externalApplication);
  }
}

void copyToClipboard(BuildContext context, String value) {
  Clipboard.setData(ClipboardData(text: value));
  _showSnack(context, 'Copied to clipboard.');
}

/// Shows a bottom sheet with options for a phone number.
void showPhoneOptions(BuildContext context, String phone) {
  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF141C2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _BottomSheetTile(
            icon: Icons.call,
            label: 'Call $phone',
            onTap: () {
              Navigator.pop(context);
              launchPhone(context, phone);
            },
          ),
          _BottomSheetTile(
            icon: Icons.copy,
            label: 'Copy number',
            onTap: () {
              Navigator.pop(context);
              copyToClipboard(context, phone);
            },
          ),
        ],
      ),
    ),
  );
}

/// Shows a bottom sheet with options for an email.
void showEmailOptions(BuildContext context, String email) {
  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF141C2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _BottomSheetTile(
            icon: Icons.email_outlined,
            label: 'Send email',
            onTap: () {
              Navigator.pop(context);
              launchEmail(context, email);
            },
          ),
          _BottomSheetTile(
            icon: Icons.copy,
            label: 'Copy address',
            onTap: () {
              Navigator.pop(context);
              copyToClipboard(context, email);
            },
          ),
        ],
      ),
    ),
  );
}

/// Saves all card details to the native Android contacts.
Future<void> saveToDeviceContacts(BuildContext context, BizCard card) async {
  final hasPermission = await FlutterContacts.requestPermission();
  if (!hasPermission) {
    _showSnack(context, 'Contacts permission denied.');
    return;
  }

  try {
    final contact = Contact()
      ..name.first = _firstWord(card.ownerName)
      ..name.last = _lastWord(card.ownerName)
      ..organizations = [
        Organization(
          company: card.businessName,
          title: card.jobTitle,
        ),
      ]
      ..phones = card.phones.map((p) => Phone(p)).toList()
      ..emails = card.emails.map((e) => Email(e)).toList()
      ..addresses = card.address.isNotEmpty
          ? [Address(card.address)]
          : []
      ..websites = card.website.isNotEmpty
          ? [Website(card.website)]
          : [];

    await FlutterContacts.insertContact(contact);
    _showSnack(context, '${card.ownerName} saved to contacts.');
  } catch (e) {
    _showSnack(context, 'Failed to save contact.');
  }
}

String _firstWord(String name) {
  final parts = name.trim().split(' ');
  return parts.isNotEmpty ? parts.first : name;
}

String _lastWord(String name) {
  final parts = name.trim().split(' ');
  return parts.length > 1 ? parts.sublist(1).join(' ') : '';
}

void _showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF1A2438),
    ),
  );
}

class _BottomSheetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _BottomSheetTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF7DD3FC)),
      title: Text(label, style: const TextStyle(color: Color(0xFFE0E8F0), fontFamily: 'Inter')),
      onTap: onTap,
    );
  }
}
