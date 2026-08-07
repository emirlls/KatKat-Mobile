import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../models/resident_invitation.dart';

/// Mirrors `residentInvitationService.ts`'s `create` (manager-side generation); redemption is a
/// separate, anonymous flow handled by `features/invite`.
class ResidentInvitationService {
  final ApiClient _apiClient;

  ResidentInvitationService(this._apiClient);

  Future<ResidentInvitationDto> create(String flatId) async {
    final data = await _apiClient.post('/resident-invitations', body: {'flatId': flatId}) as Map<String, dynamic>;
    return ResidentInvitationDto.fromJson(data);
  }
}

final residentInvitationServiceProvider =
    Provider<ResidentInvitationService>((ref) => ResidentInvitationService(ref.watch(apiClientProvider)));
