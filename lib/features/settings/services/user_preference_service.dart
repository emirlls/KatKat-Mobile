import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../models/user_preference.dart';

/// Mirrors `userPreferenceService.ts`.
class UserPreferenceService {
  final ApiClient _apiClient;

  UserPreferenceService(this._apiClient);

  Future<UserPreferenceDto> getMine() async {
    final data = await _apiClient.get('/my-preference') as Map<String, dynamic>;
    return UserPreferenceDto.fromJson(data);
  }

  Future<UserPreferenceDto> setMine(bool receiveNeighborRequestNotifications) async {
    final data = await _apiClient.put('/my-preference', body: {
      'receiveNeighborRequestNotifications': receiveNeighborRequestNotifications,
    }) as Map<String, dynamic>;
    return UserPreferenceDto.fromJson(data);
  }
}

final userPreferenceServiceProvider = Provider<UserPreferenceService>((ref) => UserPreferenceService(ref.watch(apiClientProvider)));
