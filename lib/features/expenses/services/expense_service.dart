import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../models/expense.dart';

/// Mirrors `expenseService.ts`.
class ExpenseService {
  final ApiClient _apiClient;

  ExpenseService(this._apiClient);

  Future<List<ExpenseDto>> listByComplex(String complexId) async {
    final data = await _apiClient.get('/expenses', params: {'complexId': complexId}) as List<dynamic>;
    return data.map((e) => ExpenseDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ExpenseDto> create(CreateExpenseDto input) async {
    final data = await _apiClient.post('/expenses', body: input.toJson()) as Map<String, dynamic>;
    return ExpenseDto.fromJson(data);
  }

  Future<List<ExpenseShareDto>> getSharesByExpense(String expenseId) async {
    final data = await _apiClient.get('/expenses/$expenseId/shares') as List<dynamic>;
    return data.map((e) => ExpenseShareDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<ExpenseShareDto>> getSharesByFlat(String flatId) async {
    final data = await _apiClient.get('/expenses/shares/by-flat/$flatId') as List<dynamic>;
    return data.map((e) => ExpenseShareDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ExpenseShareDto> payShare(String shareId) async {
    final data = await _apiClient.post('/expenses/shares/$shareId/pay') as Map<String, dynamic>;
    return ExpenseShareDto.fromJson(data);
  }
}

final expenseServiceProvider = Provider<ExpenseService>((ref) => ExpenseService(ref.watch(apiClientProvider)));
