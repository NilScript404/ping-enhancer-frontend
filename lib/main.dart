import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/data/config_repository.dart';
import 'core/device/device_id_service.dart';
import 'core/device/device_repository.dart';
import 'core/network/api_client.dart';
import 'core/session/session_manager.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/top_bar/top_bar.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/auth/views/auth_screen.dart';
import 'features/features/profile/viewmodels/profile_view_model.dart';
import 'features/features/profile/views/profile_screen.dart';
import 'features/features/subscription/repositories/subscription_repository.dart';
import 'features/features/subscription/viewmodels/subscription_view_model.dart';
import 'features/features/subscription/views/plan_screen.dart';
import 'features/home/views/home.dart' as home;
import 'features/icmp/views/icmp.dart' as icmp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final deviceIdService = DeviceIdService(tokenStorage);

  late SessionManager sessionManager;
  ProfileViewModel? profileViewModel;
  SubscriptionViewModel? subscriptionViewModel;
  final apiClient = ApiClient(
    tokenStorage: tokenStorage,
    deviceIdService: deviceIdService,
    onUnauthorized: () async {
      await sessionManager.handleUnauthorized();
      profileViewModel?.clear();
      subscriptionViewModel?.clearSessionState();
    },
  );

  final configRepository = ConfigRepository(apiClient.dio);
  final authRepository = AuthRepository(
    dio: apiClient.dio,
    deviceIdService: deviceIdService,
    tokenStorage: tokenStorage,
  );
  final deviceRepository = DeviceRepository(apiClient.dio, deviceIdService);

  sessionManager = SessionManager(
    authRepository: authRepository,
    deviceIdService: deviceIdService,
    deviceRepository: deviceRepository,
    configRepository: configRepository,
  );

  final subscriptionRepository = SubscriptionRepository(
    apiClient.dio,
    configRepository: configRepository,
  );
  subscriptionViewModel = SubscriptionViewModel(
    subscriptionRepository,
    onPurchaseCompleted: sessionManager.refreshConfigs,
  );
  profileViewModel = ProfileViewModel(subscriptionRepository);

  // Device registration and session restoration happen before the app's
  // feature screens request their shared configuration data.
  await sessionManager.initialize();

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        ChangeNotifierProvider<ConfigRepository>.value(
          value: configRepository,
        ),
        ChangeNotifierProvider<SessionManager>.value(value: sessionManager),
        ChangeNotifierProvider<SubscriptionViewModel>.value(
          value: subscriptionViewModel!,
        ),
        ChangeNotifierProvider<ProfileViewModel>.value(
          value: profileViewModel!,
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

  void _setTab(int index) => setState(() => _currentIndex = index);

  Future<void> _openAuth(BuildContext navContext) async {
    await Navigator.of(navContext).push(
      MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
    );
  }

  Future<void> _logout(BuildContext navContext) async {
    await navContext.read<SessionManager>().logout();
    if (!navContext.mounted) return;
    navContext.read<ProfileViewModel>().clear();
    navContext.read<SubscriptionViewModel>().clearSessionState();
  }

  Future<void> _deleteAccount(BuildContext navContext) async {
    final confirmed = await showDialog<bool>(
      context: navContext,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text(
          'This action permanently deletes your account. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && navContext.mounted) {
      await navContext.read<SessionManager>().deleteAccount();
      if (!navContext.mounted) return;
      navContext.read<ProfileViewModel>().clear();
      navContext.read<SubscriptionViewModel>().clearSessionState();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: Builder(
        builder: (navContext) => Scaffold(
          appBar: const TopBar(),
          body: _AppBody(
            index: _currentIndex,
            onOpenPlans: () => _setTab(2),
            onOpenAuth: () => _openAuth(navContext),
            onLogout: () => _logout(navContext),
            onDeleteAccount: () => _deleteAccount(navContext),
          ),
          bottomNavigationBar: _BottomNav(
            index: _currentIndex,
            onChanged: _setTab,
          ),
        ),
      ),
    );
  }
}

class _AppBody extends StatelessWidget {
  const _AppBody({
    required this.index,
    required this.onOpenPlans,
    required this.onOpenAuth,
    required this.onLogout,
    required this.onDeleteAccount,
  });

  final int index;
  final VoidCallback onOpenPlans;
  final VoidCallback onOpenAuth;
  final VoidCallback onLogout;
  final VoidCallback onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    return Consumer<SessionManager>(
      builder: (context, session, _) => IndexedStack(
        index: index,
        children: [
          const home.HomeScreen(),
          const icmp.IcmpScreen(),
          const PlansScreen(),
          ProfileScreen(
            isLoggedIn: session.isLoggedIn,
            username: session.user?.name,
            email: session.user?.email,
            activePlanName: session.hasActiveSubscription ? 'Active plan' : null,
            isUnlimited: session.configs.any((config) => config.isUnlimited),
            trafficLabel: session.configs.isEmpty
                ? null
                : session.configs.first.formattedTraffic,
            remainingDays: session.configs.isEmpty
                ? null
                : session.configs.first.remainingDays,
            onUpgradeTap: onOpenPlans,
            onLoginTap: onOpenAuth,
            onLogoutTap: onLogout,
            onDeleteAccountTap: onDeleteAccount,
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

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