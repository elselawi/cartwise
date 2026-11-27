import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/app_shell.dart';
import '../features/auth/welcome_screen.dart';
import '../features/home/home_screen.dart';
import '../features/house/ai_settings_screen.dart';
import '../features/house/house_settings_screen.dart';
import '../features/house/members_screen.dart';
import '../features/insights/insights_screen.dart';
import '../features/me/me_screen.dart';
import '../features/meals/meals_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/shopping/shopping_screen.dart';
import 'providers.dart';

class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(Ref ref) {
    ref.listen(sessionControllerProvider, (_, _) => notifyListeners());
    ref.listen(activeHouseIdProvider, (_, _) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = RouterRefreshNotifier(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final next = state.uri.queryParameters['next'];
      final session = ref.read(sessionControllerProvider);
      final active = ref.read(activeHouseIdProvider);
      final signedIn = session.value?.signedIn ?? false;
      final houses = session.value?.houses ?? const [];
      final publicPath = path.startsWith('/join/');

      if (session.isLoading || (signedIn && active.isLoading)) {
        if (path == '/splash') return null;
        return '/splash?next=${Uri.encodeComponent(state.uri.toString())}';
      }
      if (!signedIn) {
        if (publicPath || path == '/welcome') return null;
        if (next != null && next.startsWith('/join/')) return next;
        return '/welcome';
      }
      if (houses.isEmpty) {
        return path == '/onboarding' ? null : '/onboarding';
      }
      final houseId = active.value ?? houses.first.id;
      if (path == '/splash' &&
          next != null &&
          next.startsWith('/') &&
          !next.startsWith('/splash')) {
        return next;
      }
      if (path == '/' ||
          path == '/splash' ||
          path == '/welcome' ||
          path == '/onboarding') {
        return '/house/$houseId/lists';
      }
      if (path.startsWith('/house/')) {
        final parts = path.split('/');
        final requested = parts.length > 2 ? parts[2] : '';
        if (!houses.any((h) => h.id == requested)) {
          return '/house/$houseId/lists';
        }
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(
        path: '/join/:code',
        builder: (_, state) =>
            JoinScreen(code: state.pathParameters['code'] ?? ''),
      ),
      GoRoute(path: '/me', builder: (_, _) => const MeScreen()),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(state: state, child: child),
        routes: [
          GoRoute(
            path: '/house/:hid/lists',
            builder: (_, state) =>
                HomeScreen(houseId: state.pathParameters['hid']!),
          ),
          GoRoute(
            path: '/house/:hid/shopping',
            builder: (_, state) =>
                ShoppingScreen(houseId: state.pathParameters['hid']!),
          ),
          GoRoute(
            path: '/house/:hid/meals',
            builder: (_, state) =>
                MealsScreen(houseId: state.pathParameters['hid']!),
          ),
          GoRoute(
            path: '/house/:hid/insights',
            builder: (_, state) =>
                InsightsScreen(houseId: state.pathParameters['hid']!),
          ),
          GoRoute(
            path: '/house/:hid/settings',
            builder: (_, state) =>
                HouseSettingsScreen(houseId: state.pathParameters['hid']!),
          ),
          GoRoute(
            path: '/house/:hid/settings/members',
            builder: (_, state) =>
                MembersScreen(houseId: state.pathParameters['hid']!),
          ),
          GoRoute(
            path: '/house/:hid/settings/ai',
            builder: (_, state) =>
                AiSettingsScreen(houseId: state.pathParameters['hid']!),
          ),
        ],
      ),
    ],
  );
});

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
