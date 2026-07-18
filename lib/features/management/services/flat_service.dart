import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../models/flat.dart';

/// Mirrors `flatService.ts`.
class FlatService {
  final ApiClient _apiClient;

  FlatService(this._apiClient);

  Future<List<FlatDto>> listByBuilding(String buildingId) async {
    final data = await _apiClient.get('/flats', params: {'buildingId': buildingId}) as List<dynamic>;
    return data.map((e) => FlatDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<FlatDto>> getMyFlats(String complexId) async {
    final data = await _apiClient.get('/flats/my', params: {'complexId': complexId}) as List<dynamic>;
    return data.map((e) => FlatDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<FlatDto> create(CreateFlatDto input) async {
    final data = await _apiClient.post('/flats', body: input.toJson()) as Map<String, dynamic>;
    return FlatDto.fromJson(data);
  }

  Future<FlatDto> update(String id, UpdateFlatDto input) async {
    final data = await _apiClient.put('/flats/$id', body: input.toJson()) as Map<String, dynamic>;
    return FlatDto.fromJson(data);
  }

  Future<void> delete(String id) => _apiClient.delete('/flats/$id');

  Future<List<FlatMemberDto>> listMembersByFlat(String flatId) async {
    final data = await _apiClient.get('/flat-members', params: {'flatId': flatId}) as List<dynamic>;
    return data.map((e) => FlatMemberDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Self-join request: the caller asks to join a flat as an unverified resident, pending
  /// manager approval - mirrors `flatService.invite` (a slightly misleading name inherited from
  /// the web app; it hits `POST /flat-members/invite`, not the resident-invitation-code flow).
  Future<FlatMemberDto> requestToJoin(String flatId) async {
    final data = await _apiClient.post('/flat-members/invite', body: {'flatId': flatId}) as Map<String, dynamic>;
    return FlatMemberDto.fromJson(data);
  }

  Future<FlatMemberDto> approve(String memberId) async {
    final data = await _apiClient.post('/flat-members/$memberId/approve') as Map<String, dynamic>;
    return FlatMemberDto.fromJson(data);
  }

  Future<FlatMemberDto> promoteToManager(String memberId) async {
    final data = await _apiClient.post('/flat-members/$memberId/promote-to-manager') as Map<String, dynamic>;
    return FlatMemberDto.fromJson(data);
  }

  Future<void> removeMember(String memberId) => _apiClient.delete('/flat-members/$memberId');

  Future<UpdateResidentInfoDto> getResidentInfo(String memberId) async {
    final data = await _apiClient.get('/flat-members/$memberId/resident-info') as Map<String, dynamic>;
    return UpdateResidentInfoDto.fromJson(data);
  }

  Future<FlatMemberDto> updateResidentInfo(String memberId, UpdateResidentInfoDto input) async {
    final data = await _apiClient.put('/flat-members/$memberId/resident-info', body: input.toJson()) as Map<String, dynamic>;
    return FlatMemberDto.fromJson(data);
  }
}

final flatServiceProvider = Provider<FlatService>((ref) => FlatService(ref.watch(apiClientProvider)));
