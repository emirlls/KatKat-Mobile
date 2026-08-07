import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';

/// Mirrors `residentInvitationService.ts`'s `redeem` (the anonymous, code-based redemption flow;
/// `create` - a manager generating the code - lives in the management feature).
class ResidentInvitationRedemptionService {
  final ApiClient _apiClient;

  ResidentInvitationRedemptionService(this._apiClient);

  Future<void> redeem({
    required String code,
    required String userName,
    required String name,
    required String surname,
    required String email,
    required String phoneNumber,
    required String password,
  }) {
    return _apiClient.post('/resident-invitations/redeem', body: {
      'code': code,
      'userName': userName,
      'name': name,
      'surname': surname,
      'email': email,
      'phoneNumber': phoneNumber,
      'password': password,
    });
  }
}

final residentInvitationRedemptionServiceProvider =
    Provider<ResidentInvitationRedemptionService>((ref) => ResidentInvitationRedemptionService(ref.watch(apiClientProvider)));
