import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/top_bar/top_bar.dart';
import 'features/home/views/home.dart' as home;
import 'features/icmp/views/icmp.dart' as icmp;
import 'features/features/profile/viewmodels/profile_view_model.dart';
import 'features/features/profile/views/profile_screen.dart';
import 'features/features/subscription/repositories/subscription_repository.dart';
import 'features/features/subscription/viewmodels/subscription_view_model.dart';
import 'features/features/subscription/views/plan_screen.dart';

void main() {
  // Adjust ApiClient().dio if your api_client.dart exposes a static getter/factory
  final subscriptionRepo = SubscriptionRepository(ApiClient.createDio());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SubscriptionViewModel(subscriptionRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(subscriptionRepo),
        ),
      ],
      child: const PingEnhancer(),
    ),
  );
}

class PingEnhancer extends StatefulWidget {
  const PingEnhancer({super.key});

  @override
  State<PingEnhancer> createState() => _PingEnhancerState();
}

class _PingEnhancerState extends State<PingEnhancer> {
  int _currentIndex = 0;

  void _setTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: Scaffold(
        appBar: const TopBar(),
        body: _AppBody(
          index: _currentIndex,
          onOpenPlans: () => _setTab(2),
        ),
        bottomNavigationBar: _BottomNav(
          index: _currentIndex,
          onChanged: _setTab,
        ),
      ),
    );
  }
}

class _AppBody extends StatelessWidget {
  final int index;
  final VoidCallback onOpenPlans;

  const _AppBody({
    required this.index,
    required this.onOpenPlans,
  });

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: index,
      children: [
        const home.HomeScreen(),
        const icmp.IcmpScreen(),
        const PlansScreen(),
        ProfileScreen(
          isLoggedIn: false, // Set to true temporarily to preview Purchase History & Actions
          onUpgradeTap: onOpenPlans,
        ),
      ],
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const _BottomNav({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.mirageBorder80)),
      ),
      child: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: onChanged,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.network_ping),
            label: 'ICMP',
          ),
          NavigationDestination(
            icon: Icon(Icons.diamond_outlined),
            selectedIcon: Icon(Icons.diamond),
            label: 'Plans',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}