import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/models/common.dart';
import '../../../core/network/api_client.dart';
import '../models/p2p_request.dart';

/// Mirrors `p2pRequestService.ts`.
class P2PRequestService {
  final ApiClient _apiClient;

  P2PRequestService(this._apiClient);

  Future<List<P2PRequestDto>> listByComplex(String complexId, {P2PRequestStatus? status}) async {
    final data = await _apiClient.get('/p2p-requests', params: {
      'complexId': complexId,
      if (status != null) 'status': status.value,
    }) as List<dynamic>;
    return data.map((e) => P2PRequestDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<P2PRequestDto> create(CreateP2PRequestDto input) async {
    final data = await _apiClient.post('/p2p-requests', body: input.toJson()) as Map<String, dynamic>;
    return P2PRequestDto.fromJson(data);
  }

  Future<P2PRequestDto> fulfill(String id) async {
    final data = await _apiClient.post('/p2p-requests/$id/fulfill') as Map<String, dynamic>;
    return P2PRequestDto.fromJson(data);
  }

  Future<P2PRequestDto> cancel(String id) async {
    final data = await _apiClient.post('/p2p-requests/$id/cancel') as Map<String, dynamic>;
    return P2PRequestDto.fromJson(data);
  }
}

final p2pRequestServiceProvider = Provider<P2PRequestService>((ref) => P2PRequestService(ref.watch(apiClientProvider)));
