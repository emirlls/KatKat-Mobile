import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../models/building.dart';

/// Mirrors `buildingService.ts`.
class BuildingService {
  final ApiClient _apiClient;

  BuildingService(this._apiClient);

  Future<List<BuildingDto>> listByComplex(String complexId) async {
    final data = await _apiClient.get('/buildings', params: {'complexId': complexId}) as List<dynamic>;
    return data.map((e) => BuildingDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<BuildingDto> create(CreateBuildingDto input) async {
    final data = await _apiClient.post('/buildings', body: input.toJson()) as Map<String, dynamic>;
    return BuildingDto.fromJson(data);
  }

  Future<BuildingDto> update(String id, UpdateBuildingDto input) async {
    final data = await _apiClient.put('/buildings/$id', body: input.toJson()) as Map<String, dynamic>;
    return BuildingDto.fromJson(data);
  }

  Future<void> delete(String id) => _apiClient.delete('/buildings/$id');
}

final buildingServiceProvider = Provider<BuildingService>((ref) => BuildingService(ref.watch(apiClientProvider)));
