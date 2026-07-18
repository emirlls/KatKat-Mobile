import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_state.dart';

/// A Manager/Resident belongs to exactly one Tenant, so there is nothing to pick - this simply
/// mirrors whatever `GET /complexes/my` returns for the current session, matching
/// `ActiveComplexContext.tsx`. There is no user-facing "switch active site" flow (that concept
/// doesn't apply under real multi-tenancy, and was itself a past source of "wrong/stale site"
/// bugs on the web app).
class ActiveComplex {
  final String? id;
  final String? name;
  final int? cityId;

  const ActiveComplex({this.id, this.name, this.cityId});

  static const none = ActiveComplex();
}

/// Auto-fetches on login and whenever invalidated. Feature code that creates/edits the caller's
/// own Complex should call `ref.invalidate(activeComplexProvider)` afterwards to pick up the
/// change - the Riverpod-idiomatic equivalent of the web app's imperative `setActiveComplex(...)`
/// setter.
final activeComplexProvider = FutureProvider<ActiveComplex>((ref) async {
  final authState = ref.watch(authStateProvider);
  if (!authState.isAuthenticated) return ActiveComplex.none;

  final apiClient = ref.watch(apiClientProvider);
  try {
    final data = await apiClient.get('/complexes/my');
    if (data is! Map<String, dynamic>) return ActiveComplex.none;

    final city = data['city'] as Map<String, dynamic>?;
    return ActiveComplex(
      id: data['id'] as String?,
      name: data['name'] as String?,
      cityId: city?['id'] as int?,
    );
  } catch (_) {
    return ActiveComplex.none;
  }
});
