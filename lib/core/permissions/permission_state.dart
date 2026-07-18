import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_state.dart';
import '../config/app_config.dart';

/// Loads the current user's ABP granted-policy map once per session from the
/// `application-configuration` endpoint - mirrors `PermissionContext.tsx` exactly, including its
/// envelope-tolerant parsing (this endpoint isn't under `api/katkat`, so it isn't wrapped by
/// [ApiClient]'s envelope, but tolerate both shapes anyway in case that ever changes).
final grantedPoliciesProvider = FutureProvider<Map<String, bool>>((ref) async {
  final authState = ref.watch(authStateProvider);
  if (!authState.isAuthenticated) return const {};

  final authService = ref.watch(authServiceProvider);
  final token = authService.getValidAccessToken();

  try {
    final response = await Dio().get<Map<String, dynamic>>(
      AppConfig.abpApplicationConfigurationUrl,
      options: Options(headers: token != null ? {'Authorization': 'Bearer $token'} : null),
    );
    final body = response.data;
    final auth = (body?['data']?['auth'] ?? body?['auth']) as Map<String, dynamic>?;
    final policies = auth?['grantedPolicies'] as Map<String, dynamic>?;
    return policies?.map((key, value) => MapEntry(key, value == true)) ?? const {};
  } catch (_) {
    return const {};
  }
});

/// Convenience lookup mirroring `usePermission().hasPermission(name)` - false both when the
/// permission is genuinely absent and while [grantedPoliciesProvider] is still loading, matching
/// the web app's "never show a manager-only control on a false negative" caution.
final hasPermissionProvider = Provider.family<bool, String>((ref, permission) {
  final policies = ref.watch(grantedPoliciesProvider).valueOrNull ?? const {};
  return policies[permission] == true;
});
