import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/habits/presentation/screens/today_screen.dart';
import '../features/habits/presentation/screens/habits_screen.dart';
import '../features/habits/presentation/screens/add_habit_screen.dart';
import '../features/habits/presentation/screens/habit_detail_screen.dart';
import '../features/analytics/presentation/screens/analytics_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_form_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_tooltips_screen.dart';
import '../features/sync/presentation/screens/sync_screen.dart';
import '../features/auth/presentation/screens/auth_screen.dart';
import '../shared/providers/auth_provider.dart';
import 'shell_scaffold.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.read(authNotifierProvider);
  return GoRouter(
    initialLocation: '/onboarding',
    refreshListenable: notifier,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (!notifier.onboardingComplete) {
        return loc == '/onboarding' ? null : '/onboarding';
      }
      if (!notifier.authComplete) {
        return loc == '/auth' ? null : '/auth';
      }
      if (!notifier.onboardingFormComplete) {
        return loc == '/onboarding/form' ? null : '/onboarding/form';
      }
      if (!notifier.tooltipsComplete) {
        return loc == '/onboarding/tooltips' ? null : '/onboarding/tooltips';
      }
      if (loc == '/onboarding' ||
          loc == '/auth' ||
          loc == '/onboarding/form' ||
          loc == '/onboarding/tooltips') {
        return '/today';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/onboarding/form',
        builder: (context, _) => const OnboardingFormScreen(),
      ),
      GoRoute(
        path: '/onboarding/tooltips',
        builder: (context, _) => const OnboardingTooltipsScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, _) => const AuthScreen(),
      ),
      GoRoute(
        path: '/sync',
        builder: (context, _) => const SyncScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => ShellScaffold(child: child),
        routes: [
          GoRoute(path: '/today', builder: (context, _) => const TodayScreen()),
          GoRoute(path: '/habits', builder: (context, _) => const HabitsScreen()),
          GoRoute(path: '/analytics', builder: (context, _) => const AnalyticsScreen()),
          GoRoute(path: '/settings', builder: (context, _) => const SettingsScreen()),
        ],
      ),
      GoRoute(
        path: '/habits/add',
        builder: (context, _) => const AddHabitScreen(),
      ),
      GoRoute(
        path: '/habits/:id',
        builder: (context, state) => HabitDetailScreen(
          habitId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/habits/:id/edit',
        builder: (context, state) => AddHabitScreen(
          habitId: state.pathParameters['id'],
        ),
      ),
    ],
  );
});
