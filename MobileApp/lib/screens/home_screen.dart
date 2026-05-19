import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/auction_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuctionProvider>().fetchAllAuctions();
      context.read<AuctionProvider>().fetchLeaderboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final auctionProv = context.watch<AuctionProvider>();
    final liveAuctions = auctionProv.auctions.where((a) => a.isActive).toList();
    final upcomingAuctions = auctionProv.auctions.where((a) => !a.hasStarted).take(4).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero App Bar
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, Color(0xFF6C63FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(children: [
                              const Icon(Icons.gavel, color: Colors.white, size: 28),
                              const SizedBox(width: 8),
                              const Text('Auction House', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                            ]),
                            if (auth.isAuthenticated && auth.user != null)
                              GestureDetector(
                                onTap: () => Navigator.pushNamed(context, '/profile'),
                                child: CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Colors.white,
                                  backgroundImage: auth.user!.profileImageUrl != null
                                      ? NetworkImage(auth.user!.profileImageUrl!)
                                      : null,
                                  child: auth.user!.profileImageUrl == null
                                      ? Text(auth.user!.userName[0].toUpperCase(),
                                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700))
                                      : null,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          auth.isAuthenticated ? 'Welcome, ${auth.user?.userName ?? ''}!' : 'Welcome to Auction House!',
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
                        ),
                        const Text('Bid on exclusive items in real time', style: TextStyle(color: Colors.white70, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
              title: const Text('Auction House', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
            ),
            actions: [
              if (!auth.isAuthenticated)
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  child: const Text('Login', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
            ],
          ),

          // Stats Strip
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatChip(value: '${auctionProv.auctions.length}', label: 'Total Auctions', icon: Icons.list_alt),
                  _StatChip(value: '${liveAuctions.length}', label: 'Live Now', icon: Icons.fiber_manual_record, color: AppColors.success),
                  _StatChip(value: '${upcomingAuctions.length}', label: 'Upcoming', icon: Icons.schedule, color: AppColors.warning),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(child: const SizedBox(height: 8)),

          // Quick Actions
          if (auth.isAuthenticated) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _SectionHeader(
                  title: 'Quick Actions',
                  onSeeAll: null,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    if (auth.user?.role == 'Auctioneer') ...[
                      _QuickAction(icon: Icons.add_circle_outline, label: 'Create Auction', color: AppColors.primary,
                          onTap: () => Navigator.pushNamed(context, '/create-auction')),
                      const SizedBox(width: 12),
                      _QuickAction(icon: Icons.inventory_2_outlined, label: 'My Auctions', color: const Color(0xFF7C3AED),
                          onTap: () => Navigator.pushNamed(context, '/my-auctions')),
                      const SizedBox(width: 12),
                      _QuickAction(icon: Icons.receipt_long_outlined, label: 'Commission', color: AppColors.warning,
                          onTap: () => Navigator.pushNamed(context, '/commission')),
                    ],
                    if (auth.user?.role == 'Bidder') ...[
                      _QuickAction(icon: Icons.gavel, label: 'Browse Auctions', color: AppColors.primary,
                          onTap: () => Navigator.pushNamed(context, '/auctions')),
                      const SizedBox(width: 12),
                      _QuickAction(icon: Icons.leaderboard, label: 'Leaderboard', color: AppColors.accent,
                          onTap: () => Navigator.pushNamed(context, '/leaderboard')),
                    ],
                    if (auth.user?.role == 'Super Admin') ...[
                      _QuickAction(icon: Icons.dashboard, label: 'Dashboard', color: AppColors.primary,
                          onTap: () => Navigator.pushNamed(context, '/dashboard')),
                    ],
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
          ],

          // Live Auctions
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: _SectionHeader(
                title: '🔴 Live Auctions',
                onSeeAll: () => Navigator.pushNamed(context, '/auctions'),
              ),
            ),
          ),
          auctionProv.isLoading
              ? const SliverToBoxAdapter(child: LoadingWidget())
              : liveAuctions.isEmpty
                  ? SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(children: const [
                            Icon(Icons.hourglass_empty, size: 48, color: AppColors.textLight),
                            SizedBox(height: 8),
                            Text('No live auctions right now', style: TextStyle(color: AppColors.textMedium)),
                          ]),
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.72,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => AuctionCard(
                            auction: liveAuctions[i],
                            onTap: () {
                              if (auth.isAuthenticated) {
                                Navigator.pushNamed(context, '/auction-detail', arguments: liveAuctions[i].id);
                              } else {
                                Navigator.pushNamed(context, '/login');
                              }
                            },
                          ),
                          childCount: liveAuctions.take(6).length,
                        ),
                      ),
                    ),

          // Upcoming Auctions
          if (upcomingAuctions.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _SectionHeader(
                  title: '⏰ Upcoming Auctions',
                  onSeeAll: () => Navigator.pushNamed(context, '/auctions'),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 220,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: upcomingAuctions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (ctx, i) => SizedBox(
                    width: 160,
                    child: AuctionCard(
                      auction: upcomingAuctions[i],
                      onTap: () {},
                    ),
                  ),
                ),
              ),
            ),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color? color;

  const _StatChip({required this.value, required this.label, required this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color ?? AppColors.primary, size: 22),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.textDark)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMedium)),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark)),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            child: const Text('See All', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13)),
          ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
