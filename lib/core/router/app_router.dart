import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qibla/core/theme/app_theme.dart';
import 'package:qibla/features/home/home_screen.dart';
import 'package:qibla/features/onboarding/onboarding_screen.dart';
import 'package:qibla/features/prayer_times/prayer_times_screen.dart';
import 'package:qibla/features/qibla/qibla_screen.dart';
import 'package:qibla/features/ramadan/ramadan_hub_screen.dart';
import 'package:qibla/features/settings/settings_screen.dart';
import 'package:qibla/features/tasbeeh/tasbeeh_screen.dart';
import 'package:qibla/features/tracker/tracker_screen.dart';
import 'package:qibla/providers/location_provider.dart';
import 'package:qibla/shared/widgets/bottom_nav_bar.dart';
import 'package:qibla/features/tracker/monthly_chart_screen.dart';
import 'package:qibla/features/calendar/calendar_screen.dart';
import 'package:qibla/features/dua/dua_hub_screen.dart';
import 'package:qibla/features/dua/dua_detail_screen.dart';
import 'package:qibla/models/dua_model.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final storage = ref.read(storageProvider);
  final onboardingComplete = storage.onboardingComplete;

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: onboardingComplete ? '/' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/ramadan',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RamadanHubScreen(),
      ),
      StatefulShellRoute.indexedStack(
        parentNavigatorKey: _rootNavigatorKey,
        builder:
            (context, state, navigationShell) =>
                AppShell(navigationShell: navigationShell),
        branches: [
          // Home Tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'calendar',
                    builder: (context, state) => const IslamicCalendarScreen(),
                  ),
                ],
              ),
            ],
          ),
          // Prayer Times Tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/prayer-times',
                builder: (context, state) => const PrayerTimesScreen(),
              ),
            ],
          ),
          // Qibla Tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/qibla',
                builder: (context, state) => const QiblaScreen(),
              ),
            ],
          ),
          // Settings Tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
          // Tasbeeh Tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tasbeeh',
                builder: (context, state) => const TasbeehScreen(),
              ),
            ],
          ),
          // Dua Tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dua',
                builder: (context, state) => const DuaHubScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final category = state.extra as DuaCategory;
                      return DuaDetailScreen(category: category);
                    },
                  ),
                ],
              ),
            ],
          ),
          // Tracker Tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tracker',
                builder: (context, state) => const TrackerScreen(),
                routes: [
                  GoRoute(
                    path: 'charts',
                    builder: (context, state) => const MonthlyChartScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

/// App shell with neumorphic bottom nav.
class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: navigationShell,
      extendBody: true,
      bottomNavigationBar: NeuBottomNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (i) {
          navigationShell.goBranch(
            i,
            initialLocation: i == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
