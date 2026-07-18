import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/models/common.dart';
import '../../../core/network/api_client.dart';
import '../models/issue.dart';

/// Mirrors `issueService.ts`.
class IssueService {
  final ApiClient _apiClient;

  IssueService(this._apiClient);

  Future<List<IssueDto>> listByComplex(String complexId, {IssueStatus? status}) async {
    final data = await _apiClient.get('/issues', params: {
      'complexId': complexId,
      if (status != null) 'status': status.value,
    }) as List<dynamic>;
    return data.map((e) => IssueDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<IssueDto> create(CreateIssueDto input) async {
    final data = await _apiClient.post('/issues', body: input.toJson()) as Map<String, dynamic>;
    return IssueDto.fromJson(data);
  }

  Future<IssueDto> startProgress(String id) async {
    final data = await _apiClient.post('/issues/$id/start-progress') as Map<String, dynamic>;
    return IssueDto.fromJson(data);
  }

  Future<IssueDto> resolve(String id) async {
    final data = await _apiClient.post('/issues/$id/resolve') as Map<String, dynamic>;
    return IssueDto.fromJson(data);
  }
}

final issueServiceProvider = Provider<IssueService>((ref) => IssueService(ref.watch(apiClientProvider)));
