import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auction_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';
import 'package:intl/intl.dart';

class MyAuctionsScreen extends StatefulWidget {
  const MyAuctionsScreen({super.key});

  @override
  State<MyAuctionsScreen> createState() => _MyAuctionsScreenState();
}

class _MyAuctionsScreenState extends State<MyAuctionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuctionProvider>().fetchMyAuctions();
    });
  }

  Future<void> _confirmDelete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Auction'),
        content: const Text('Are you sure you want to delete this auction?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      final success = await context.read<AuctionProvider>().deleteAuction(id);
      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Auction deleted'), backgroundColor: AppColors.success),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AuctionProvider>();
    final auth = context.watch<AuthProvider>();

    if (!auth.isAuthenticated || auth.user?.role != 'Auctioneer') {
      return Scaffold(
        appBar: AppBar(title: const Text('My Auctions')),
        body: const Center(child: Text('Only Auctioneers can view this page.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Auctions')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/create-auction'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Create', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEBEAFF), Color(0xFF9694FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: prov.isLoading
            ? const LoadingWidget(message: 'Loading your auctions...')
            : prov.myAuctions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.inventory_2_outlined, size: 72, color: AppColors.textLight),
                        const SizedBox(height: 16),
                        const Text('No auctions yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textMedium)),
                        const SizedBox(height: 8),
                        const Text('Create your first auction to get started', style: TextStyle(color: AppColors.textMedium)),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(context, '/create-auction'),
                          icon: const Icon(Icons.add),
                          label: const Text('Create Auction'),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: prov.myAuctions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) {
                      final auction = prov.myAuctions[i];
                      final statusColor = auction.isActive
                          ? AppColors.success
                          : auction.hasEnded
                              ? AppColors.error
                              : AppColors.warning;
                      final statusLabel = auction.isActive ? 'Live' : auction.hasEnded ? 'Ended' : 'Upcoming';

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
                        ),
                        child: Column(
                          children: [
                            // Header
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.06),
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(auction.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary)),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(8)),
                                    child: Text(statusLabel, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                                  ),
                                ],
                              ),
                            ),
                            // Body
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Image
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: auction.imageUrl != null
                                        ? Image.network(auction.imageUrl!, width: 80, height: 80, fit: BoxFit.cover)
                                        : Container(width: 80, height: 80, color: AppColors.primaryLight,
                                            child: const Icon(Icons.gavel, color: AppColors.primary)),
                                  ),
                                  const SizedBox(width: 12),
                                  // Info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        InfoRow(label: 'Category', value: auction.category ?? '-'),
                                        InfoRow(label: 'Condition', value: auction.condition ?? '-'),
                                        InfoRow(label: 'Starting Bid', value: 'Rs.${auction.startingBid.toStringAsFixed(0)}', valueColor: AppColors.primary),
                                        InfoRow(label: 'Current Bid', value: auction.currentBid > 0 ? 'Rs.${auction.currentBid.toStringAsFixed(0)}' : 'No bids', valueColor: AppColors.accent),
                                        InfoRow(label: 'Total Bids', value: '${auction.bids.length}'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Time info
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  const Icon(Icons.schedule, size: 14, color: AppColors.textMedium),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${_fmt(auction.startTime)} → ${_fmt(auction.endTime)}',
                                    style: const TextStyle(fontSize: 11, color: AppColors.textMedium),
                                  ),
                                ],
                              ),
                            ),
                            // Actions
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => Navigator.pushNamed(context, '/auction-view', arguments: auction.id),
                                      icon: const Icon(Icons.visibility_outlined, size: 16),
                                      label: const Text('View Bids'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.primary,
                                        side: const BorderSide(color: AppColors.primary),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _confirmDelete(auction.id),
                                      icon: const Icon(Icons.delete_outline, size: 16),
                                      label: const Text('Delete'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.error,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }

  String _fmt(String dateStr) {
    final dt = DateTime.tryParse(dateStr);
    if (dt == null) return dateStr;
    return DateFormat('dd MMM, hh:mm a').format(dt);
  }
}
