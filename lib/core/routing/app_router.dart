import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/pages/dashboard_page.dart';
import '../../features/admin/pages/all_sites_page.dart';
import '../../features/admin/pages/managers_page.dart';
import '../../features/auth/pages/login_page.dart';
import '../../features/expenses/pages/expenses_page.dart';
import '../../features/gamification/pages/leaderboard_page.dart';
import '../../features/issues/pages/issues_page.dart';
import '../../features/management/pages/buildings_page.dart';
import '../../features/management/pages/complex_page.dart';
import '../../features/management/pages/flats_page.dart';
import '../../features/not_found/pages/not_found_page.dart';
import '../../features/emergency/pages/sos_page.dart';
import '../../features/reservation/pages/reservations_page.dart';
import '../../features/settings/pages/preferences_page.dart';
import '../../features/solidarity/pages/p2p_requests_page.dart';
import '../../features/invite/pages/invite_redemption_page.dart';
import '../auth/auth_state.dart';
import 'app_shell.dart';

/// Bridges Riverpod's [authStateProvider] to go_router's [GoRouter.refreshListenable] - every
/// time auth state changes (login/logout/session restore), go_router re-evaluates [_redirect].
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen(authStateProvider, (previous, next) => notifyListeners());
  }
}

/// Mirrors `ProtectedRoute.tsx`/`AppRoutes.tsx`'s auth gate: unauthenticated callers are sent to
/// /login (remembering where they were headed is unnecessary here since go_router preserves the
/// attempted location itself), authenticated callers are kept off /login, and everything waits
/// for session restore to finish before redirecting on a false negative.
String? _redirect(BuildContext context, GoRouterState state, Ref ref) {
  final authState = ref.read(authStateProvider);
  if (authState.isLoading) return null;

  final isPublicRoute = state.matchedLocation == '/login' || state.matchedLocation.startsWith('/invite/');

  if (!authState.isAuthenticated && !isPublicRoute) return '/login';
  if (authState.isAuthenticated && state.matchedLocation == '/login') return '/';
  return null;
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRefreshNotifier(ref);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) => _redirect(context, state, ref),
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/invite/:code',
        builder: (context, state) => InviteRedemptionPage(code: state.pathParameters['code'] ?? ''),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (context, state) => const DashboardPage()),
          GoRoute(path: '/leaderboard', builder: (context, state) => const LeaderboardPage()),
          GoRoute(path: '/complexes', builder: (context, state) => const ComplexPage()),
          GoRoute(path: '/buildings', builder: (context, state) => const BuildingsPage()),
          GoRoute(
            path: '/buildings/:buildingId/flats',
            builder: (context, state) => FlatsPage(buildingId: state.pathParameters['buildingId']!),
          ),
          GoRoute(path: '/expenses', builder: (context, state) => const ExpensesPage()),
          GoRoute(path: '/issues', builder: (context, state) => const IssuesPage()),
          GoRoute(path: '/p2p-requests', builder: (context, state) => const P2PRequestsPage()),
          GoRoute(path: '/reservations', builder: (context, state) => const ReservationsPage()),
          GoRoute(path: '/sos', builder: (context, state) => const SosPage()),
          GoRoute(path: '/preferences', builder: (context, state) => const PreferencesPage()),
          GoRoute(path: '/admin/managers', builder: (context, state) => const ManagersPage()),
          GoRoute(path: '/admin/sites', builder: (context, state) => const AllSitesPage()),
        ],
      ),
      GoRoute(path: '/404', builder: (context, state) => const NotFoundPage()),
    ],
    errorBuilder: (context, state) => const NotFoundPage(),
  );
});
