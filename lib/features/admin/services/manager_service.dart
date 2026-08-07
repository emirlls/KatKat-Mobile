import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../models/manager.dart';

/// Mirrors `managerService.ts`.
class ManagerService {
  final ApiClient _apiClient;

  ManagerService(this._apiClient);

  Future<void> create(CreateManagerDto input) => _apiClient.post('/account/managers', body: input.toJson());

  Future<List<ManagerListItemDto>> list({int? cityId, int? districtId, int? neighborhoodId, String? name, int maxResultCount = 20}) async {
    final data = await _apiClient.get('/account/managers', params: {
      if (cityId != null) 'cityId': cityId,
      if (districtId != null) 'districtId': districtId,
      if (neighborhoodId != null) 'neighborhoodId': neighborhoodId,
      if (name != null && name.isNotEmpty) 'name': name,
      'maxResultCount': maxResultCount,
    }) as List<dynamic>;
    return data.map((e) => ManagerListItemDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ManagerListItemDto> update(String tenantId, UpdateManagerDto input) async {
    final data = await _apiClient.put('/account/managers/$tenantId', body: input.toJson()) as Map<String, dynamic>;
    return ManagerListItemDto.fromJson(data);
  }

  Future<ManagerListItemDto> setActive(String tenantId, bool isActive) async {
    final data = await _apiClient.put('/account/managers/$tenantId/active', params: {'isActive': isActive}) as Map<String, dynamic>;
    return ManagerListItemDto.fromJson(data);
  }

  Future<void> delete(String tenantId) => _apiClient.delete('/account/managers/$tenantId');
}

final managerServiceProvider = Provider<ManagerService>((ref) => ManagerService(ref.watch(apiClientProvider)));
