import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/biz_card.dart';
import '../widgets/flip_card_widget.dart';
import '../widgets/contact_action_row.dart';

/// Returns the correct [ImageProvider] for a stored path or URL.
ImageProvider _cardImage(String pathOrUrl) {
  if (pathOrUrl.startsWith('http')) return NetworkImage(pathOrUrl);
  return FileImage(File(pathOrUrl));
}

class CardDetailScreen extends StatelessWidget {
  final BizCard card;

  const CardDetailScreen({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    final hasFrontImage = card.frontImageUrl.isNotEmpty;
    final hasBackImage = card.backImageUrl.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Stack(
        children: [
          // Background glow
          Positioned(
            top: -80,
            left: -60,
            right: -60,
            child: Container(
              height: 320,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x337DD3FC),
              ),
            ),
          ),

          CustomScrollView(
            slivers: [
              // ── App Bar ──────────────────────────────────────────
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF7DD3FC)),
                  onPressed: () => Navigator.pop(context),
                ),
                title: const Text(
                  'GLACIER',
                  style: TextStyle(
                    color: Color(0xFF7DD3FC),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                    fontFamily: 'Inter',
                  ),
                ),
                centerTitle: true,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: Color(0xFFA0B4C4)),
                    onPressed: () => _showCardOptions(context),
                  ),
                ],
                pinned: true,
                surfaceTintColor: Colors.transparent,
                flexibleSpace: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(color: const Color(0x990A0E1A)),
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 12),

                    // ── 3D Flip Card ─────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 200,
                      child: hasFrontImage && hasBackImage
                          ? FlipCardWidget(
                              frontImageProvider: _cardImage(card.frontImageUrl),
                              backImageProvider: _cardImage(card.backImageUrl),
                            )
                          : hasFrontImage
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Image(
                                    image: _cardImage(card.frontImageUrl),
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  ),
                                )
                              : _buildPlaceholderCard(context),
                    ),
                    const SizedBox(height: 24),

                    // ── Contact Info ─────────────────────────────
                    for (int i = 0; i < card.phones.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ContactActionRow(
                          icon: Icons.call,
                          label: i == 0 ? 'Mobile' : 'Phone ${i + 1}',
                          sublabel: card.phones[i],
                          onTap: () => showPhoneOptions(context, card.phones[i]),
                        ),
                      ),

                    for (int i = 0; i < card.emails.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ContactActionRow(
                          icon: Icons.email_outlined,
                          label: i == 0 ? 'Work' : 'Email ${i + 1}',
                          sublabel: card.emails[i],
                          onTap: () => showEmailOptions(context, card.emails[i]),
                        ),
                      ),

                    if (card.address.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ContactActionRow(
                          icon: Icons.location_on_outlined,
                          label: 'Address',
                          sublabel: card.address,
                          onTap: () => launchMaps(context, card.address),
                        ),
                      ),

                    if (card.website.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ContactActionRow(
                          icon: Icons.language,
                          label: 'Website',
                          sublabel: card.website,
                          onTap: () => launchEmail(context, card.website),
                        ),
                      ),

                    if (card.customNote.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0x990F1524),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0x1AC8A0F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'NOTE',
                              style: TextStyle(
                                color: Color(0xFFC8A0F0),
                                fontSize: 11,
                                letterSpacing: 1.5,
                                fontFamily: 'Inter',
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              card.customNote,
                              style: const TextStyle(
                                color: Color(0xFFE0E8F0),
                                fontSize: 14,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    // ── Save to Contacts button ──────────────────
                    GestureDetector(
                      onTap: () => saveToDeviceContacts(context, card),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0x337DD3FC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0x667DD3FC)),
                          boxShadow: const [
                            BoxShadow(color: Color(0x1A7DD3FC), blurRadius: 24),
                          ],
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_add, color: Color(0xFF7DD3FC)),
                            SizedBox(width: 10),
                            Text(
                              'Save to Device Contacts',
                              style: TextStyle(
                                color: Color(0xFF7DD3FC),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF7DD3FC).withOpacity(0.15),
            const Color(0xFFC8A0F0).withOpacity(0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x1A7DD3FC)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                card.businessName,
                style: const TextStyle(
                  color: Color(0xFFE0E8F0),
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  fontFamily: 'Inter',
                ),
              ),
              const Icon(Icons.contactless, color: Color(0x997DD3FC)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                card.ownerName.toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFFE0E8F0),
                  fontSize: 20,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 3,
                  fontFamily: 'Inter',
                ),
              ),
              Text(
                card.jobTitle,
                style: const TextStyle(
                  color: Color(0xFF7DD3FC),
                  fontSize: 11,
                  letterSpacing: 2,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCardOptions(BuildContext context) {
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
            ListTile(
              leading: const Icon(Icons.share, color: Color(0xFF7DD3FC)),
              title: const Text('Share Card', style: TextStyle(color: Color(0xFFE0E8F0), fontFamily: 'Inter')),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Color(0xFFFF6B6B)),
              title: const Text('Delete Card', style: TextStyle(color: Color(0xFFFF6B6B), fontFamily: 'Inter')),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF141C2E),
        title: const Text('Delete Card?', style: TextStyle(color: Color(0xFFE0E8F0), fontFamily: 'Inter')),
        content: Text(
          'Remove ${card.businessName} from your wallet? This cannot be undone.',
          style: const TextStyle(color: Color(0xFFA0B4C4), fontFamily: 'Inter'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF7DD3FC))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // go back to wallet
            },
            child: const Text('Delete', style: TextStyle(color: Color(0xFFFF6B6B))),
          ),
        ],
      ),
    );
  }
}
