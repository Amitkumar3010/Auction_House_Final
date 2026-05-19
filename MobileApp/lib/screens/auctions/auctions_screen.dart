import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/auction_model.dart';
import '../../providers/auction_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class AuctionsScreen extends StatefulWidget {
  const AuctionsScreen({super.key});

  @override
  State<AuctionsScreen> createState() => _AuctionsScreenState();
}

class _AuctionsScreenState extends State<AuctionsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuctionProvider>().fetchAllAuctions();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<AuctionModel> _filteredAuctions(List<AuctionModel> auctions) {
    return auctions.where((a) {
      final matchSearch = _searchQuery.isEmpty || a.title.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchCategory = _selectedCategory == null || a.category == _selectedCategory;
      return matchSearch && matchCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AuctionProvider>();
    final auth = context.watch<AuthProvider>();

    final live = _filteredAuctions(prov.auctions.where((a) => a.isActive).toList());
    final upcoming = _filteredAuctions(prov.auctions.where((a) => !a.hasStarted).toList());
    final ended = _filteredAuctions(prov.auctions.where((a) => a.hasEnded).toList());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auctions'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: 'Live (${live.length})'),
            Tab(text: 'Upcoming (${upcoming.length})'),
            Tab(text: 'Ended (${ended.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search auctions...',
                      prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFD3D4FF))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFD3D4FF))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String?>(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _selectedCategory != null ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFD3D4FF)),
                    ),
                    child: Icon(Icons.filter_list, color: _selectedCategory != null ? Colors.white : AppColors.primary),
                  ),
                  onSelected: (v) => setState(() => _selectedCategory = v),
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: null, child: Text('All Categories')),
                    ...auctionCategories.map((c) => PopupMenuItem(value: c, child: Text(c))),
                  ],
                ),
              ],
            ),
          ),

          // Tabs
          Expanded(
            child: prov.isLoading
                ? const LoadingWidget(message: 'Loading auctions...')
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _AuctionGrid(auctions: live, auth: auth),
                      _AuctionGrid(auctions: upcoming, auth: auth),
                      _AuctionGrid(auctions: ended, auth: auth),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _AuctionGrid extends StatelessWidget {
  final List<AuctionModel> auctions;
  final AuthProvider auth;

  const _AuctionGrid({required this.auctions, required this.auth});

  @override
  Widget build(BuildContext context) {
    if (auctions.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.hourglass_empty, size: 64, color: AppColors.textLight),
            SizedBox(height: 12),
            Text('No auctions found', style: TextStyle(color: AppColors.textMedium, fontSize: 16)),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: auctions.length,
      itemBuilder: (ctx, i) => AuctionCard(
        auction: auctions[i],
        onTap: () {
          if (auth.isAuthenticated) {
            Navigator.pushNamed(ctx, '/auction-detail', arguments: auctions[i].id);
          } else {
            Navigator.pushNamed(ctx, '/login');
          }
        },
      ),
    );
  }
}
