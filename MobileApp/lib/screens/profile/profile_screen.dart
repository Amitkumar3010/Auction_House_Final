import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (!auth.isAuthenticated || user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('You are not logged in'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: Colors.white,
                        backgroundImage: user.profileImageUrl != null ? NetworkImage(user.profileImageUrl!) : null,
                        child: user.profileImageUrl == null
                            ? Text(user.userName[0].toUpperCase(),
                                style: const TextStyle(color: AppColors.primary, fontSize: 36, fontWeight: FontWeight.w800))
                            : null,
                      ),
                      const SizedBox(height: 10),
                      Text(user.userName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(user.role, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ),
              title: const Text('Profile', style: TextStyle(color: Colors.white)),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.white),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Logout'),
                      content: const Text('Are you sure you want to logout?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                        ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Logout')),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    await context.read<AuthProvider>().logout();
                    Navigator.pushReplacementNamed(context, '/home');
                  }
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Stats Row
                  Row(
                    children: [
                      _StatCard(value: '${user.auctionWon}', label: 'Auctions Won', icon: Icons.emoji_events, color: AppColors.gold),
                      const SizedBox(width: 12),
                      _StatCard(value: 'Rs.${user.moneySpent.toStringAsFixed(0)}', label: 'Money Spent', icon: Icons.currency_rupee, color: AppColors.accent),
                      if (user.role == 'Auctioneer') ...[
                        const SizedBox(width: 12),
                        _StatCard(value: 'Rs.${user.unpaidCommission.toStringAsFixed(0)}', label: 'Unpaid Commission', icon: Icons.receipt_long, color: AppColors.error),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Personal Info
                  _InfoCard(title: 'Personal Information', children: [
                    InfoRow(label: 'Email', value: user.email),
                    if (user.phone != null) InfoRow(label: 'Phone', value: user.phone!),
                    if (user.address != null) InfoRow(label: 'Address', value: user.address!),
                    InfoRow(label: 'Role', value: user.role),
                  ]),
                  const SizedBox(height: 12),

                  // Payment Methods (Auctioneers)
                  if (user.role == 'Auctioneer' && user.paymentMethods != null)
                    _InfoCard(title: 'Payment Methods', children: [
                      if (user.paymentMethods!.bankTransfer != null) ...[
                        const Text('Bank Transfer', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.primary)),
                        const SizedBox(height: 4),
                        InfoRow(label: 'Bank Name', value: user.paymentMethods!.bankTransfer!.bankName ?? '-'),
                        InfoRow(label: 'Account No.', value: user.paymentMethods!.bankTransfer!.bankAccountNumber ?? '-'),
                        InfoRow(label: 'Account Name', value: user.paymentMethods!.bankTransfer!.bankAccountName ?? '-'),
                        const Divider(height: 20),
                      ],
                      if (user.paymentMethods!.upiId != null)
                        InfoRow(label: 'UPI ID', value: user.paymentMethods!.upiId!),
                      if (user.paymentMethods!.paypalId != null)
                        InfoRow(label: 'PayPal ID', value: user.paymentMethods!.paypalId!),
                    ]),

                  const SizedBox(height: 12),

                  // Role-specific actions
                  if (user.role == 'Auctioneer') ...[
                    _ActionTile(
                      icon: Icons.add_circle_outline,
                      label: 'Create New Auction',
                      onTap: () => Navigator.pushNamed(context, '/create-auction'),
                    ),
                    _ActionTile(
                      icon: Icons.inventory_2_outlined,
                      label: 'My Auctions',
                      onTap: () => Navigator.pushNamed(context, '/my-auctions'),
                    ),
                    _ActionTile(
                      icon: Icons.receipt_long,
                      label: 'Submit Commission Proof',
                      onTap: () => Navigator.pushNamed(context, '/commission'),
                      color: AppColors.warning,
                    ),
                  ],
                  if (user.role == 'Bidder') ...[
                    _ActionTile(
                      icon: Icons.gavel,
                      label: 'Browse Auctions',
                      onTap: () => Navigator.pushNamed(context, '/auctions'),
                    ),
                    _ActionTile(
                      icon: Icons.leaderboard,
                      label: 'View Leaderboard',
                      onTap: () => Navigator.pushNamed(context, '/leaderboard'),
                    ),
                  ],
                  if (user.role == 'Super Admin') ...[
                    _ActionTile(
                      icon: Icons.dashboard,
                      label: 'Admin Dashboard',
                      onTap: () => Navigator.pushNamed(context, '/dashboard'),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({required this.value, required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: color)),
            Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMedium), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _ActionTile({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: c, size: 20),
        ),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textMedium),
        onTap: onTap,
      ),
    );
  }
}
