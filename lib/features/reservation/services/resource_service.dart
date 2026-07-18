import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../models/resource.dart';

/// Mirrors `resourceService.ts`.
class ResourceService {
  final ApiClient _apiClient;

  ResourceService(this._apiClient);

  Future<List<ResourceDto>> listByComplex(String complexId) async {
    final data = await _apiClient.get('/resources', params: {'complexId': complexId}) as List<dynamic>;
    return data.map((e) => ResourceDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ResourceDto> create(CreateResourceDto input) async {
    final data = await _apiClient.post('/resources', body: input.toJson()) as Map<String, dynamic>;
    return ResourceDto.fromJson(data);
  }
}

final resourceServiceProvider = Provider<ResourceService>((ref) => ResourceService(ref.watch(apiClientProvider)));
