import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/auction_provider.dart';
import 'utils/theme.dart';
import 'screens/home_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auctions/auctions_screen.dart';
import 'screens/auctions/auction_detail_screen.dart';
import 'screens/auctions/create_auction_screen.dart';
import 'screens/auctions/my_auctions_screen.dart';
import 'screens/leaderboard_screen.dart';
import 'screens/submit_commission_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'widgets/main_nav_shell.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AuctionProvider()),
      ],
      child: const AuctionHouseApp(),
    ),
  );
}

class AuctionHouseApp extends StatefulWidget {
  const AuctionHouseApp({super.key});

  @override
  State<AuctionHouseApp> createState() => _AuctionHouseAppState();
}

class _AuctionHouseAppState extends State<AuctionHouseApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().fetchProfile();
      context.read<AuctionProvider>().fetchAllAuctions();
      context.read<AuctionProvider>().fetchLeaderboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auction House',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialRoute: '/home',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/home':
            return MaterialPageRoute(builder: (_) => const MainNavShell());
          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          case '/register':
            return MaterialPageRoute(builder: (_) => const RegisterScreen());
          case '/auctions':
            return MaterialPageRoute(builder: (_) => const AuctionsScreen());
          case '/auction-detail':
            final id = settings.arguments as String;
            return MaterialPageRoute(builder: (_) => AuctionDetailScreen(auctionId: id));
          case '/auction-view':
            final id = settings.arguments as String;
            return MaterialPageRoute(builder: (_) => AuctionDetailScreen(auctionId: id));
          case '/create-auction':
            return MaterialPageRoute(builder: (_) => const CreateAuctionScreen());
          case '/my-auctions':
            return MaterialPageRoute(builder: (_) => const MyAuctionsScreen());
          case '/leaderboard':
            return MaterialPageRoute(builder: (_) => const LeaderboardScreen());
          case '/commission':
            return MaterialPageRoute(builder: (_) => const SubmitCommissionScreen());
          case '/profile':
            return MaterialPageRoute(builder: (_) => const ProfileScreen());
          case '/dashboard':
            return MaterialPageRoute(builder: (_) => const DashboardScreen());
          default:
            return MaterialPageRoute(builder: (_) => const MainNavShell());
        }
      },
    );
  }
}
