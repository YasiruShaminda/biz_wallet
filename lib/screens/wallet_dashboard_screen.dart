import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../models/biz_card.dart';
import '../providers/card_provider.dart';
import '../widgets/contact_action_row.dart';
import 'card_detail_screen.dart';
import 'scan_extraction_screen.dart';

class WalletDashboardScreen extends StatefulWidget {
  const WalletDashboardScreen({super.key});

  @override
  State<WalletDashboardScreen> createState() => _WalletDashboardScreenState();
}

class _WalletDashboardScreenState extends State<WalletDashboardScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _activeFilter = 'All Cards';
  int _navIndex = 0;

  static const _filters = ['All Cards', 'Recent', 'Partners', 'Clients'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<CardProvider>().listenToCards(),
    );
    _searchCtrl.addListener(() {
      setState(() => _searchQuery = _searchCtrl.text.toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<BizCard> _filteredCards(List<BizCard> cards) {
    var filtered = cards;
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((c) {
        return c.businessName.toLowerCase().contains(_searchQuery) ||
            c.ownerName.toLowerCase().contains(_searchQuery) ||
            c.jobTitle.toLowerCase().contains(_searchQuery);
      }).toList();
    }
    if (_activeFilter == 'Recent') {
      final cutoff = DateTime.now().subtract(const Duration(days: 7));
      filtered = filtered.where((c) => c.createdAt.isAfter(cutoff)).toList();
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Stack(
        children: [
          Column(
            children: [
              // ── Top App Bar ─────────────────────────────────────
              _buildTopBar(),

              // ── Body ──────────────────────────────────────────
              Expanded(
                child: _navIndex == 0
                    ? _buildWalletContent()
                    : _navIndex == 1
                        ? _buildScannerTab()
                        : _buildProfileTab(),
              ),
            ],
          ),

          // ── Bottom Nav ──────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomNav(),
          ),
        ],
      ),

      // FAB
      floatingActionButton: _navIndex == 0
          ? Padding(
              padding: const EdgeInsets.only(bottom: 80),
              child: FloatingActionButton(
                onPressed: _openScanner,
                backgroundColor: const Color(0x1A7DD3FC),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0x337DD3FC)),
                ),
                child: const Icon(Icons.add, color: Color(0xFF7DD3FC), size: 26),
              ),
            )
          : null,
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 20,
        right: 20,
        bottom: 12,
      ),
      decoration: const BoxDecoration(
        color: Color(0x990A0E1A),
        border: Border(bottom: BorderSide(color: Color(0x1A7DD3FC))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFFA0B4C4), size: 24),
          const Text(
            'GLACIER',
            style: TextStyle(
              color: Color(0xFF7DD3FC),
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
              fontFamily: 'Inter',
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Color(0xFFA0B4C4), size: 22),
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletContent() {
    return Consumer<CardProvider>(
      builder: (context, provider, _) {
        final cards = _filteredCards(provider.cards);

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    // Search bar
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0x990F1524),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0x1A7DD3FC)),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        style: const TextStyle(color: Color(0xFFE0E8F0), fontFamily: 'Inter'),
                        decoration: const InputDecoration(
                          hintText: 'Search connections…',
                          hintStyle: TextStyle(color: Color(0x80A0B4C4), fontFamily: 'Inter'),
                          prefixIcon: Icon(Icons.search, color: Color(0xFFA0B4C4)),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Filter chips
                    SizedBox(
                      height: 34,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final active = _activeFilter == _filters[i];
                          return GestureDetector(
                            onTap: () => setState(() => _activeFilter = _filters[i]),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: active
                                    ? const Color(0x267DD3FC)
                                    : const Color(0xFF141C2E),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: active
                                      ? const Color(0x337DD3FC)
                                      : const Color(0x0DFFFFFF),
                                ),
                              ),
                              child: Text(
                                _filters[i],
                                style: TextStyle(
                                  color: active
                                      ? const Color(0xFF7DD3FC)
                                      : const Color(0xFFA0B4C4),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Inter',
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Section title
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'MY NETWORK',
                        style: TextStyle(
                          color: Color(0xFFA0B4C4),
                          fontSize: 11,
                          letterSpacing: 2.5,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            if (provider.isLoading && cards.isEmpty)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFF7DD3FC)),
                ),
              )
            else if (cards.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.style_outlined, color: Color(0x4D7DD3FC), size: 64),
                      const SizedBox(height: 16),
                      const Text(
                        'No cards yet',
                        style: TextStyle(
                          color: Color(0xFFA0B4C4),
                          fontSize: 16,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap + to scan your first business card',
                        style: TextStyle(
                          color: const Color(0xFFA0B4C4).withOpacity(0.6),
                          fontSize: 13,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _CardTile(card: cards[i]),
                    ),
                    childCount: cards.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildScannerTab() {
    return Center(
      child: GestureDetector(
        onTap: _openScanner,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0x1A7DD3FC),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0x337DD3FC)),
              ),
              child: const Icon(Icons.crop_free, color: Color(0xFF7DD3FC), size: 48),
            ),
            const SizedBox(height: 20),
            const Text(
              'Scan Business Card',
              style: TextStyle(
                color: Color(0xFFE0E8F0),
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap to scan front and back of a card',
              style: TextStyle(color: Color(0xFFA0B4C4), fontFamily: 'Inter'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTab() {
    return Consumer<CardProvider>(
      builder: (context, provider, _) {
        if (provider.isAuthenticated) {
          return _buildSignedInProfile(context, provider, provider.currentUser!);
        }
        return _buildSignInPrompt(context, provider);
      },
    );
  }

  Widget _buildSignInPrompt(BuildContext context, CardProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0x1A7DD3FC),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0x337DD3FC)),
            ),
            child: const Icon(Icons.cloud_off_outlined,
                color: Color(0xFF7DD3FC), size: 38),
          ),
          const SizedBox(height: 24),
          const Text(
            'Cards Saved on Device',
            style: TextStyle(
              color: Color(0xFFE0E8F0),
              fontSize: 20,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Sign in with Google to back up your cards to the cloud and access them from any device.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Color(0xFFA0B4C4), fontSize: 14, fontFamily: 'Inter'),
          ),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: () async {
              final ok = await provider.signInWithGoogle();
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sign-in failed. Please try again.'),
                    backgroundColor: Color(0xFF3D1414),
                  ),
                );
              }
            },
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0x1A7DD3FC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0x337DD3FC)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.login, color: Color(0xFF7DD3FC)),
                  SizedBox(width: 10),
                  Text(
                    'Sign in with Google',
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
        ],
      ),
    );
  }

  Widget _buildSignedInProfile(
      BuildContext context, CardProvider provider, User user) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: const Color(0x1A7DD3FC),
            backgroundImage: user.photoURL != null
                ? NetworkImage(user.photoURL!)
                : null,
            child: user.photoURL == null
                ? const Icon(Icons.person,
                    color: Color(0xFF7DD3FC), size: 42)
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            user.displayName ?? 'User',
            style: const TextStyle(
              color: Color(0xFFE0E8F0),
              fontSize: 20,
              fontWeight: FontWeight.w600,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user.email ?? '',
            style: const TextStyle(
                color: Color(0xFFA0B4C4),
                fontSize: 14,
                fontFamily: 'Inter'),
          ),
          const SizedBox(height: 12),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0x267DD3FC),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0x337DD3FC)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_done,
                    color: Color(0xFF7DD3FC), size: 14),
                SizedBox(width: 6),
                Text(
                  'Cloud Backup Active',
                  style: TextStyle(
                      color: Color(0xFF7DD3FC),
                      fontSize: 12,
                      fontFamily: 'Inter'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: () => provider.signOut(),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0x1AFF6B6B),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0x33FF6B6B)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.logout, color: Color(0xFFFF6B6B)),
                  SizedBox(width: 10),
                  Text(
                    'Sign Out',
                    style: TextStyle(
                      color: Color(0xFFFF6B6B),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 8,
        top: 12,
        left: 40,
        right: 40,
      ),
      decoration: const BoxDecoration(
        color: Color(0xBF0A0E1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: Color(0x1A7DD3FC))),
        boxShadow: [
          BoxShadow(color: Color(0x660A0E1A), blurRadius: 32, offset: Offset(0, -8)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.dashboard,
            active: _navIndex == 0,
            onTap: () => setState(() => _navIndex = 0),
          ),
          _NavItem(
            icon: Icons.crop_free,
            active: _navIndex == 1,
            onTap: () => setState(() => _navIndex = 1),
          ),
          _NavItem(
            icon: Icons.person_outline,
            active: _navIndex == 2,
            onTap: () => setState(() => _navIndex = 2),
          ),
        ],
      ),
    );
  }

  void _openScanner() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ScanExtractionScreen()),
    );
  }
}

// ── Card tile for the dashboard list ────────────────────────────────────────

class _CardTile extends StatelessWidget {
  final BizCard card;
  const _CardTile({required this.card});

  static const List<List<Color>> _gradients = [
    [Color(0xFF7B2D8B), Color(0xFF4B0082)],
    [Color(0xFF1A5C4A), Color(0xFF0D3B30)],
    [Color(0xFF1E3A5F), Color(0xFF0B1F3A)],
    [Color(0xFF5C1A3A), Color(0xFF3A0D22)],
  ];

  List<Color> get _gradient {
    final idx = card.id.isNotEmpty ? card.id.codeUnitAt(0) % _gradients.length : 0;
    return _gradients[idx];
  }

  String _timeAgo() {
    final diff = DateTime.now().difference(card.createdAt);
    if (diff.inDays >= 7) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    return 'Just now';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CardDetailScreen(card: card)),
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _gradient[0].withOpacity(0.9),
              _gradient[1].withOpacity(0.9),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
          boxShadow: [
            BoxShadow(
              color: _gradient[0].withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Logo / icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child:
                      card.frontImageUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                card.frontImageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.business, color: Colors.white54, size: 22),
                              ),
                            )
                          : const Icon(Icons.business, color: Colors.white54, size: 22),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert, color: Colors.white54, size: 20),
                  onPressed: () {},
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              card.businessName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 16,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 2),
            Text(
              card.jobTitle.isNotEmpty
                  ? '${card.ownerName} • ${card.jobTitle}'
                  : card.ownerName,
              style: TextStyle(
                color: Colors.white.withOpacity(0.65),
                fontSize: 13,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 14),
            Container(height: 1, color: Colors.white.withOpacity(0.1)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Added ${_timeAgo()}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.45),
                    fontSize: 11,
                    fontFamily: 'Inter',
                  ),
                ),
                Row(
                  children: [
                    if (card.emails.isNotEmpty)
                      _MiniAction(
                        icon: Icons.email_outlined,
                        onTap: () => showEmailOptions(context, card.emails.first),
                      ),
                    if (card.phones.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      _MiniAction(
                        icon: Icons.call,
                        onTap: () => showPhoneOptions(context, card.phones.first),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MiniAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Icon(icon, color: Colors.white70, size: 16),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: active ? const Color(0x1A7DD3FC) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          color: active ? const Color(0xFF7DD3FC) : const Color(0xFF4A6070),
          size: 24,
        ),
      ),
    );
  }
}
