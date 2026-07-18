import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../models/leaderboard.dart';

/// Mirrors `leaderboardService.ts`.
class LeaderboardService {
  final ApiClient _apiClient;

  LeaderboardService(this._apiClient);

  Future<List<LeaderboardDto>> getLeaderboard({int? cityId, int? districtId, int? neighborhoodId, int maxResultCount = 20}) async {
    final data = await _apiClient.get('/complexes/leaderboard', params: {
      if (cityId != null) 'cityId': cityId,
      if (districtId != null) 'districtId': districtId,
      if (neighborhoodId != null) 'neighborhoodId': neighborhoodId,
      'maxResultCount': maxResultCount,
    }) as List<dynamic>;
    return data.map((e) => LeaderboardDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<LeaderboardDto>> getNearbyLeaderboard(double latitude, double longitude, {double? radiusKm, int maxResultCount = 20}) async {
    final data = await _apiClient.get('/complexes/nearby-leaderboard', params: {
      'latitude': latitude,
      'longitude': longitude,
      if (radiusKm != null) 'radiusKm': radiusKm,
      'maxResultCount': maxResultCount,
    }) as List<dynamic>;
    return data.map((e) => LeaderboardDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<DistrictLeaderboardDto>> getAllDistrictLeaderboards({int maxResultCountPerDistrict = 20}) async {
    final data = await _apiClient.get('/complexes/leaderboard/by-district', params: {
      'maxResultCountPerDistrict': maxResultCountPerDistrict,
    }) as List<dynamic>;
    return data.map((e) => DistrictLeaderboardDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<NeighborhoodLeaderboardDto>> getAllNeighborhoodLeaderboards({int maxResultCountPerNeighborhood = 20}) async {
    final data = await _apiClient.get('/complexes/leaderboard/by-neighborhood', params: {
      'maxResultCountPerNeighborhood': maxResultCountPerNeighborhood,
    }) as List<dynamic>;
    return data.map((e) => NeighborhoodLeaderboardDto.fromJson(e as Map<String, dynamic>)).toList();
  }
}

final leaderboardServiceProvider = Provider<LeaderboardService>((ref) => LeaderboardService(ref.watch(apiClientProvider)));
