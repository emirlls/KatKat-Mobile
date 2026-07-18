import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../models/location.dart';

/// Mirrors `locationService.ts`.
class LocationService {
  final ApiClient _apiClient;

  LocationService(this._apiClient);

  Future<List<CityDto>> getCities() async {
    final data = await _apiClient.get('/cities') as List<dynamic>;
    return data.map((e) => CityDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<DistrictDto>> getDistrictsByCity(int cityId) async {
    final data = await _apiClient.get('/districts', params: {'cityId': cityId}) as List<dynamic>;
    return data.map((e) => DistrictDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<NeighborhoodDto>> getNeighborhoodsByDistrict(int districtId) async {
    final data = await _apiClient.get('/neighborhoods', params: {'districtId': districtId}) as List<dynamic>;
    return data.map((e) => NeighborhoodDto.fromJson(e as Map<String, dynamic>)).toList();
  }
}

final locationServiceProvider = Provider<LocationService>((ref) => LocationService(ref.watch(apiClientProvider)));
