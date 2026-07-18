import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';
import 'auth_service.dart';
import 'auth_user.dart';

/// Reactive session snapshot exposed to the widget tree - mirrors `AuthContext`'s
/// `{ user, isLoading }` shape.
class AuthStateData {
  final AuthUser? user;
  final bool isLoading;

  const AuthStateData({this.user, this.isLoading = true});

  bool get isAuthenticated => user != null;
}

class AuthStateNotifier extends StateNotifier<AuthStateData> {
  final AuthService _authService;

  AuthStateNotifier(this._authService) : super(const AuthStateData()) {
    _restore();
  }

  Future<void> _restore() async {
    final user = await _authService.restoreSession();
    state = AuthStateData(user: user, isLoading: false);
  }

  Future<void> login(String userName, String password) async {
    final user = await _authService.login(userName, password);
    state = AuthStateData(user: user, isLoading: false);
  }

  Future<void> logout() async {
    await _authService.logout();
    state = const AuthStateData(user: null, isLoading: false);
  }
}

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider = StateNotifierProvider<AuthStateNotifier, AuthStateData>((ref) {
  return AuthStateNotifier(ref.watch(authServiceProvider));
});

/// Every feature's data layer depends on this - a single shared, envelope-unwrapping,
/// auto-refreshing HTTP client for the whole app.
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(ref.watch(authServiceProvider)));
