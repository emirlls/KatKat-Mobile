import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/models/common.dart';
import '../../../core/network/api_client.dart';
import '../models/sos_alert.dart';

/// Mirrors `sosAlertService.ts`.
class SosAlertService {
  final ApiClient _apiClient;

  SosAlertService(this._apiClient);

  Future<List<SosAlertDto>> getActiveByComplex(String complexId) async {
    final data = await _apiClient.get('/sos-alerts', params: {'complexId': complexId}) as List<dynamic>;
    return data.map((e) => SosAlertDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<SosAlertDto> report(String complexId, String flatId, SosStatus status) async {
    final data = await _apiClient.post('/sos-alerts', body: {
      'complexId': complexId,
      'flatId': flatId,
      'status': status.value,
    }) as Map<String, dynamic>;
    return SosAlertDto.fromJson(data);
  }

  Future<SosAlertDto> resolve(String id) async {
    final data = await _apiClient.post('/sos-alerts/$id/resolve') as Map<String, dynamic>;
    return SosAlertDto.fromJson(data);
  }
}

final sosAlertServiceProvider = Provider<SosAlertService>((ref) => SosAlertService(ref.watch(apiClientProvider)));
