import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../models/reservation.dart';

/// Mirrors `reservationService.ts`.
class ReservationService {
  final ApiClient _apiClient;

  ReservationService(this._apiClient);

  Future<List<ResourceReservationDto>> listByResource(String resourceId) async {
    final data = await _apiClient.get('/resource-reservations', params: {'resourceId': resourceId}) as List<dynamic>;
    return data.map((e) => ResourceReservationDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ResourceReservationDto> create(CreateResourceReservationDto input) async {
    final data = await _apiClient.post('/resource-reservations', body: input.toJson()) as Map<String, dynamic>;
    return ResourceReservationDto.fromJson(data);
  }

  Future<ResourceReservationDto> approve(String id) async {
    final data = await _apiClient.post('/resource-reservations/$id/approve') as Map<String, dynamic>;
    return ResourceReservationDto.fromJson(data);
  }

  Future<ResourceReservationDto> reject(String id, String reason) async {
    final data = await _apiClient.post('/resource-reservations/$id/reject', body: {'reason': reason}) as Map<String, dynamic>;
    return ResourceReservationDto.fromJson(data);
  }

  Future<ResourceReservationDto> cancel(String id) async {
    final data = await _apiClient.post('/resource-reservations/$id/cancel') as Map<String, dynamic>;
    return ResourceReservationDto.fromJson(data);
  }
}

final reservationServiceProvider = Provider<ReservationService>((ref) => ReservationService(ref.watch(apiClientProvider)));
