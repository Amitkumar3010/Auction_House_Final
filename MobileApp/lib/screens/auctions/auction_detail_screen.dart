import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../providers/auction_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';
import 'package:intl/intl.dart';

class AuctionDetailScreen extends StatefulWidget {
  final String auctionId;
  const AuctionDetailScreen({super.key, required this.auctionId});

  @override
  State<AuctionDetailScreen> createState() => _AuctionDetailScreenState();
}

class _AuctionDetailScreenState extends State<AuctionDetailScreen> {
  final _bidCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuctionProvider>().fetchAuctionDetail(widget.auctionId);
    });
  }

  @override
  void dispose() {
    _bidCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeBid() async {
    final amount = double.tryParse(_bidCtrl.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid bid amount'), backgroundColor: AppColors.error),
      );
      return;
    }
    final prov = context.read<AuctionProvider>();
    final success = await prov.placeBid(widget.auctionId, amount);
    if (!mounted) return;
    if (success) {
      _bidCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bid placed successfully!'), backgroundColor: AppColors.success),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(prov.error ?? 'Bid failed'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AuctionProvider>();
    final auth = context.watch<AuthProvider>();
    final auction = prov.selectedAuction;

    return Scaffold(
      backgroundColor: const Color(0xFFEBEAFF),
      appBar: AppBar(
        title: Text(auction?.title ?? 'Auction Detail', overflow: TextOverflow.ellipsis),
        backgroundColor: AppColors.primary,
      ),
      body: prov.isLoading
          ? const LoadingWidget(message: 'Loading auction...')
          : auction == null
              ? const Center(child: Text('Auction not found'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Main Card
                      Container(
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [
                          BoxShadow(color: AppColors.primary.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 4)),
                        ]),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Image
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                              child: auction.imageUrl != null
                                  ? CachedNetworkImage(
                                      imageUrl: auction.imageUrl!,
                                      height: 260,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      height: 260,
                                      color: AppColors.primaryLight,
                                      child: const Center(child: Icon(Icons.gavel, size: 80, color: AppColors.primary)),
                                    ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(auction.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary)),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      _Tag(label: auction.category ?? '', color: AppColors.primary),
                                      const SizedBox(width: 8),
                                      if (auction.condition != null)
                                        _Tag(
                                          label: auction.condition!,
                                          color: auction.condition == 'New' ? AppColors.success : AppColors.warning,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _BidCard(
                                          label: 'Starting Bid',
                                          value: 'Rs.${auction.startingBid.toStringAsFixed(0)}',
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _BidCard(
                                          label: 'Current Bid',
                                          value: auction.currentBid > 0 ? 'Rs.${auction.currentBid.toStringAsFixed(0)}' : 'No bids',
                                          color: AppColors.accent,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      const Icon(Icons.schedule, size: 16, color: AppColors.textMedium),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          'Starts: ${_formatDate(auction.startTime)}',
                                          style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.timer_off, size: 16, color: AppColors.textMedium),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          'Ends: ${_formatDate(auction.endTime)}',
                                          style: const TextStyle(fontSize: 12, color: AppColors.textMedium),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (auction.description != null && auction.description!.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    const Text('Description', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                                    const SizedBox(height: 8),
                                    ...auction.description!.split('. ').where((s) => s.trim().isNotEmpty).map(
                                      (s) => Padding(
                                        padding: const EdgeInsets.only(bottom: 4),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text('• ', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                                            Expanded(child: Text(s.trim(), style: const TextStyle(fontSize: 13, color: AppColors.textMedium))),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Bids List
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                              ),
                              child: Text(
                                'Bids (${auction.bids.length})',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
                              ),
                            ),
                            if (!auction.hasStarted)
                              const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(child: Text('Auction has not started yet', style: TextStyle(color: AppColors.textMedium))),
                              )
                            else if (auction.bids.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(child: Text('No bids yet. Be the first!', style: TextStyle(color: AppColors.textMedium))),
                              )
                            else
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: auction.bids.length,
                                separatorBuilder: (_, __) => const Divider(height: 1),
                                itemBuilder: (ctx, i) {
                                  final bid = auction.bids[i];
                                  final rankColors = [AppColors.success, const Color(0xFF3B82F6), AppColors.gold];
                                  final rankLabels = ['1st 🥇', '2nd 🥈', '3rd 🥉'];
                                  return ListTile(
                                    leading: CircleAvatar(
                                      backgroundImage: bid.profileImage != null ? NetworkImage(bid.profileImage!) : null,
                                      backgroundColor: AppColors.primaryLight,
                                      child: bid.profileImage == null
                                          ? Text(bid.userName?[0].toUpperCase() ?? '?',
                                              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700))
                                          : null,
                                    ),
                                    title: Text(bid.userName ?? 'Bidder', style: const TextStyle(fontWeight: FontWeight.w600)),
                                    subtitle: Text('Rs.${bid.amount.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                                    trailing: Text(
                                      i < 3 ? rankLabels[i] : '${i + 1}th',
                                      style: TextStyle(
                                        color: i < 3 ? rankColors[i] : AppColors.textMedium,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Place Bid (Bidders only + active auction)
                      if (auth.isAuthenticated && auth.user?.role == 'Bidder' && auction.isActive)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Place Your Bid', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _bidCtrl,
                                      keyboardType: TextInputType.number,
                                      style: const TextStyle(color: Colors.black),
                                      decoration: InputDecoration(
                                        hintText: 'Enter bid amount',
                                        filled: true,
                                        fillColor: Colors.white,
                                        prefixText: 'Rs. ',
                                        prefixStyle: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w600),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  GestureDetector(
                                    onTap: _placeBid,
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: prov.isLoading
                                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                          : const Icon(Icons.gavel, color: Colors.white, size: 24),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Minimum bid: Rs.${(auction.currentBid > 0 ? auction.currentBid + 1 : auction.startingBid).toStringAsFixed(0)}',
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),
                        ),

                      if (auction.hasEnded)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                          child: const Center(
                            child: Text('This auction has ended', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w700, fontSize: 16)),
                          ),
                        ),

                      if (!auction.hasStarted)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: AppColors.warning.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                          child: const Center(
                            child: Text('Auction hasn\'t started yet', style: TextStyle(color: AppColors.warning, fontWeight: FontWeight.w700, fontSize: 16)),
                          ),
                        ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  String _formatDate(String dateStr) {
    final dt = DateTime.tryParse(dateStr);
    if (dt == null) return dateStr;
    return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}

class _BidCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _BidCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: color.withOpacity(0.7))),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}
