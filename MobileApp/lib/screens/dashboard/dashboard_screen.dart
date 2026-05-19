import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../providers/auction_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = context.read<AuctionProvider>();
      prov.fetchAllAuctions();
      prov.fetchAllUsers();
      prov.fetchPaymentProofs();
      prov.fetchMonthlyRevenue();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final prov = context.watch<AuctionProvider>();

    if (!auth.isAuthenticated || auth.user?.role != 'Super Admin') {
      return Scaffold(
        appBar: AppBar(title: const Text('Dashboard')),
        body: const Center(child: Text('Access denied. Super Admins only.')),
      );
    }

    final auctioneers = prov.allUsers.where((u) => u['role'] == 'Auctioneer').length;
    final bidders = prov.allUsers.where((u) => u['role'] == 'Bidder').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Payment Proofs'),
            Tab(text: 'Auctions'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ─── Overview Tab ───
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Stats Grid
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.4,
                  children: [
                    _DashCard(icon: Icons.people_alt, label: 'Total Users', value: '${prov.allUsers.length}', color: AppColors.primary),
                    _DashCard(icon: Icons.gavel, label: 'Total Auctions', value: '${prov.auctions.length}', color: const Color(0xFF7C3AED)),
                    _DashCard(icon: Icons.person, label: 'Auctioneers', value: '$auctioneers', color: AppColors.warning),
                    _DashCard(icon: Icons.how_to_reg, label: 'Bidders', value: '$bidders', color: AppColors.success),
                  ],
                ),
                const SizedBox(height: 20),

                // Revenue Chart
                if (prov.monthlyRevenue.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.07), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Monthly Revenue', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 200,
                          child: BarChart(
                            BarChartData(
                              barGroups: prov.monthlyRevenue.asMap().entries.map((entry) {
                                final val = (entry.value['totalAmount'] ?? 0).toDouble();
                                return BarChartGroupData(
                                  x: entry.key,
                                  barRods: [BarChartRodData(toY: val, color: AppColors.primary, width: 18, borderRadius: BorderRadius.circular(4))],
                                );
                              }).toList(),
                              borderData: FlBorderData(show: false),
                              gridData: const FlGridData(show: true),
                              titlesData: FlTitlesData(
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
                                      final idx = value.toInt();
                                      if (idx < prov.monthlyRevenue.length) {
                                        final month = prov.monthlyRevenue[idx]['month'] ?? idx + 1;
                                        return Text(months[(month - 1) % 12], style: const TextStyle(fontSize: 10));
                                      }
                                      return const Text('');
                                    },
                                  ),
                                ),
                                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // User Split Chart
                if (prov.allUsers.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.07), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('User Distribution', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 160,
                          child: PieChart(
                            PieChartData(
                              sections: [
                                PieChartSectionData(value: auctioneers.toDouble(), title: 'Auctioneers\n$auctioneers', color: AppColors.warning, radius: 60, titleStyle: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700)),
                                PieChartSectionData(value: bidders.toDouble(), title: 'Bidders\n$bidders', color: AppColors.primary, radius: 60, titleStyle: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700)),
                              ],
                              sectionsSpace: 2,
                              centerSpaceRadius: 30,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // ─── Payment Proofs Tab ───
          prov.isLoading
              ? const LoadingWidget()
              : prov.paymentProofs.isEmpty
                  ? const Center(child: Text('No payment proofs found'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: prov.paymentProofs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (ctx, i) {
                        final proof = prov.paymentProofs[i];
                        final status = proof['status'] ?? 'Pending';
                        final statusColor = status == 'Approved'
                            ? AppColors.success
                            : status == 'Rejected'
                                ? AppColors.error
                                : AppColors.warning;
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(proof['userId']?['userName'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w700)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(8)),
                                    child: Text(status, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              InfoRow(label: 'Amount', value: 'Rs.${proof['amount'] ?? 0}'),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _updateStatus(proof['_id'], 'Approved'),
                                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.success, side: const BorderSide(color: AppColors.success)),
                                      child: const Text('Approve'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _updateStatus(proof['_id'], 'Rejected'),
                                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, side: const BorderSide(color: AppColors.error)),
                                      child: const Text('Reject'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: AppColors.error),
                                    onPressed: () => prov.deletePaymentProof(proof['_id']),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),

          // ─── Auctions Tab ───
          prov.isLoading
              ? const LoadingWidget()
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: prov.auctions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) {
                    final auction = prov.auctions[i];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: auction.imageUrl != null
                                ? Image.network(auction.imageUrl!, width: 60, height: 60, fit: BoxFit.cover)
                                : Container(width: 60, height: 60, color: AppColors.primaryLight,
                                    child: const Icon(Icons.gavel, color: AppColors.primary)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(auction.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                Text('Rs.${auction.currentBid.toStringAsFixed(0)} | ${auction.bids.length} bids',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textMedium)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.error),
                            onPressed: () => prov.superAdminDeleteAuction(auction.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Future<void> _updateStatus(String id, String status) async {
    final commentCtrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$status Proof'),
        content: TextField(
          controller: commentCtrl,
          decoration: const InputDecoration(labelText: 'Admin Comment (optional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text(status)),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<AuctionProvider>().updatePaymentProofStatus(id, status, commentCtrl.text);
    }
  }
}

class _DashCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _DashCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
                Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMedium)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
