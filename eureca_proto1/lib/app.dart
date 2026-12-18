import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/eurecat_header.dart';
import 'features/alerts/presentation/providers/alerts_provider.dart';
import 'features/alerts/presentation/screens/alerts_screen.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/dashboard/presentation/screens/home_screen.dart';
import 'features/health_catalog/presentation/screens/esports_screen.dart';
import 'features/health_catalog/presentation/screens/malalties_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'features/trends/presentation/screens/trends_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      if (authState.isLoading) return null;
      final isLoggedIn = authState.value != null;
      final loc = state.matchedLocation;
      final isAuthRoute = loc == '/login' || loc == '/register';

      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }
      if (isLoggedIn && isAuthRoute) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShell(
            navigationShell: navigationShell,
            matchedLocation: state.matchedLocation,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/malalties',
                builder: (context, state) => const MalaltiesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/esports',
                builder: (context, state) => const EsportsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/trends',
                builder: (context, state) => const TrendsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/alerts',
                builder: (context, state) => const AlertsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

/// Root application widget configuring Eurecat theme and GoRouter.
class HealthMonitorApp extends ConsumerWidget {
  const HealthMonitorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Eurecat · El teu espai de salut',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}

class _AppShell extends ConsumerWidget {
  const _AppShell({
    required this.navigationShell,
    required this.matchedLocation,
  });

  final StatefulNavigationShell navigationShell;
  final String matchedLocation;

  int? get _topTabIndex => switch (navigationShell.currentIndex) {
    0 => 0,
    1 => 1,
    2 => 2,
    _ => null,
  };

  int get _bottomNavIndex => switch (navigationShell.currentIndex) {
    0 || 1 || 2 => 0,
    3 => 1,
    4 => 2,
    5 => 3,
    _ => 0,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(alertsProvider).value ?? const [];
    final pendingCount = alerts.where((a) => !a.acknowledged).length;

    return Scaffold(
      backgroundColor: AppTheme.canvas,
      body: Column(
        children: [
          EurecatHeader(
            isProfileActive: matchedLocation == '/profile',
            onProfileTap: () => navigationShell.goBranch(5),
            activeMainTabIndex: _topTabIndex,
            onMainTabSelected: (tabIdx) => navigationShell.goBranch(tabIdx),
          ),
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _bottomNavIndex,
        onDestinationSelected: (index) {
          final branchIndex = switch (index) {
            0 => 2, // La meva salut (/home)
            1 => 3, // Evolució (/trends)
            2 => 4, // Avisos (/alerts)
            3 => 5, // Perfil (/profile)
            _ => 2,
          };
          navigationShell.goBranch(
            branchIndex,
            initialLocation: branchIndex == navigationShell.currentIndex,
          );
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.health_and_safety_outlined),
            selectedIcon: Icon(Icons.health_and_safety_rounded),
            label: 'La meva salut',
          ),
          const NavigationDestination(
            icon: Icon(Icons.show_chart_rounded),
            selectedIcon: Icon(Icons.area_chart_rounded),
            label: 'Evolució',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.notifications_rounded),
            ),
            label: 'Avisos',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
