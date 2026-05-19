import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auction_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuctionProvider>().fetchLeaderboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AuctionProvider>();
    final board = prov.leaderboard;

    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEBEAFF), Color(0xFFF4F4FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // Top 3 podium
            if (board.length >= 3)
              Container(
                padding: const EdgeInsets.all(20),
                color: AppColors.primary,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _PodiumUser(user: board[1], rank: 2, height: 90),
                    const SizedBox(width: 12),
                    _PodiumUser(user: board[0], rank: 1, height: 120),
                    const SizedBox(width: 12),
                    _PodiumUser(user: board[2], rank: 3, height: 70),
                  ],
                ),
              ),
            // Rest
            Expanded(
              child: prov.isLoading
                  ? const LoadingWidget()
                  : board.isEmpty
                      ? const Center(child: Text('No leaderboard data', style: TextStyle(color: AppColors.textMedium)))
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: board.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (ctx, i) {
                            final user = board[i];
                            final rankColors = [AppColors.gold, const Color(0xFFC0C0C0), const Color(0xFFCD7F32)];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 3))],
                              ),
                              child: Row(
                                children: [
                                  // Rank badge
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: i < 3 ? rankColors[i] : AppColors.primaryLight,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${i + 1}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: i < 3 ? Colors.white : AppColors.primary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Avatar
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor: AppColors.primaryLight,
                                    backgroundImage: user['profileImage']?['url'] != null
                                        ? NetworkImage(user['profileImage']['url'])
                                        : null,
                                    child: user['profileImage']?['url'] == null
                                        ? Text(
                                            (user['userName'] ?? '?')[0].toUpperCase(),
                                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  // Name & stats
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user['userName'] ?? 'Unknown',
                                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textDark),
                                        ),
                                        Text(
                                          '${user['auctionWon'] ?? 0} auctions won',
                                          style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Money Spent
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Rs.${(user['monneySpent'] ?? 0).toStringAsFixed(0)}',
                                        style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.accent, fontSize: 15),
                                      ),
                                      const Text('spent', style: TextStyle(fontSize: 11, color: AppColors.textMedium)),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PodiumUser extends StatelessWidget {
  final dynamic user;
  final int rank;
  final double height;

  const _PodiumUser({required this.user, required this.rank, required this.height});

  @override
  Widget build(BuildContext context) {
    final medals = ['🥇', '🥈', '🥉'];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: rank == 1 ? 32 : 26,
          backgroundColor: Colors.white,
          backgroundImage: user['profileImage']?['url'] != null ? NetworkImage(user['profileImage']['url']) : null,
          child: user['profileImage']?['url'] == null
              ? Text((user['userName'] ?? '?')[0].toUpperCase(),
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16))
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          (user['userName'] ?? '?').length > 8 ? '${(user['userName'] ?? '?').substring(0, 8)}...' : (user['userName'] ?? '?'),
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
        ),
        Text(medals[rank - 1], style: const TextStyle(fontSize: 18)),
        Container(
          width: rank == 1 ? 80 : 65,
          height: height,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Center(
            child: Text('#$rank', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
          ),
        ),
      ],
    );
  }
}
