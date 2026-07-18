import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../models/complex.dart';

/// Mirrors `complexService.ts` (the subset used by a Manager/Resident's own site - the
/// admin-only cross-tenant methods live in `features/admin/services/admin_complex_service.dart`).
class ComplexService {
  final ApiClient _apiClient;

  ComplexService(this._apiClient);

  Future<ComplexDto> get(String id) async {
    final data = await _apiClient.get('/complexes/$id') as Map<String, dynamic>;
    return ComplexDto.fromJson(data);
  }

  Future<ComplexDto> update(String id, UpdateComplexDto input) async {
    final data = await _apiClient.put('/complexes/$id', body: input.toJson()) as Map<String, dynamic>;
    return ComplexDto.fromJson(data);
  }

  Future<void> delete(String id) => _apiClient.delete('/complexes/$id');

  Future<ComplexDto> extendSubscription(String id, ExtendComplexSubscriptionDto input) async {
    final data = await _apiClient.post('/complexes/$id/extend-subscription', body: input.toJson()) as Map<String, dynamic>;
    return ComplexDto.fromJson(data);
  }

  Future<void> recalculateScores() => _apiClient.post('/complexes/recalculate-scores');
}

final complexServiceProvider = Provider<ComplexService>((ref) => ComplexService(ref.watch(apiClientProvider)));
