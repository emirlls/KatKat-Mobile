import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../../management/models/complex.dart';
import '../models/admin_complex.dart';

/// Mirrors the admin-only cross-tenant methods of `complexService.ts`.
class AdminComplexService {
  final ApiClient _apiClient;

  AdminComplexService(this._apiClient);

  Future<List<AdminComplexListItemDto>> searchAcrossAllTenants({
    int? cityId,
    int? districtId,
    int? neighborhoodId,
    String? name,
    int maxResultCount = 20,
  }) async {
    final data = await _apiClient.get('/complexes/admin/all', params: {
      if (cityId != null) 'cityId': cityId,
      if (districtId != null) 'districtId': districtId,
      if (neighborhoodId != null) 'neighborhoodId': neighborhoodId,
      if (name != null && name.isNotEmpty) 'name': name,
      'maxResultCount': maxResultCount,
    }) as List<dynamic>;
    return data.map((e) => AdminComplexListItemDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ComplexDto> updateAcrossAllTenants(String id, UpdateComplexDto input) async {
    final data = await _apiClient.put('/complexes/admin/$id', body: input.toJson()) as Map<String, dynamic>;
    return ComplexDto.fromJson(data);
  }

  Future<void> deleteAcrossAllTenants(String id) => _apiClient.delete('/complexes/admin/$id');

  Future<ComplexDto> setActiveAcrossAllTenants(String id, bool isActive) async {
    final data = await _apiClient.put('/complexes/admin/$id/active', params: {'isActive': isActive}) as Map<String, dynamic>;
    return ComplexDto.fromJson(data);
  }

  Future<AdminSiteDetailDto> getDetailAcrossAllTenants(String id) async {
    final data = await _apiClient.get('/complexes/admin/$id/detail') as Map<String, dynamic>;
    return AdminSiteDetailDto.fromJson(data);
  }

  Future<ComplexDto> extendSubscriptionAcrossAllTenants(String id, ExtendComplexSubscriptionDto input) async {
    final data = await _apiClient.post('/complexes/admin/$id/extend-subscription', body: input.toJson()) as Map<String, dynamic>;
    return ComplexDto.fromJson(data);
  }
}

final adminComplexServiceProvider = Provider<AdminComplexService>((ref) => AdminComplexService(ref.watch(apiClientProvider)));
