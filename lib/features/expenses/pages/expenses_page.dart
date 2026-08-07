import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/active_complex/active_complex_state.dart';
import '../../../core/models/common.dart';
import '../../../core/network/api_client.dart';
import '../../../core/permissions/permission_state.dart';
import '../../../core/permissions/permissions.dart';
import '../../../core/widgets/widgets.dart';
import '../models/expense.dart';
import '../services/expense_service.dart';

/// Mirrors `ExpensesPage.tsx`.
class ExpensesPage extends ConsumerStatefulWidget {
  const ExpensesPage({super.key});

  @override
  ConsumerState<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends ConsumerState<ExpensesPage> {
  Future<List<ExpenseDto>>? _future;
  String? _loadedForComplexId;
  String? _expandedExpenseId;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _totalAmountController = TextEditingController();
  ExpenseDistributionMode _distributionMode = ExpenseDistributionMode.bySharefactor;
  final _issuedAtController = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));
  String? _createError;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _totalAmountController.dispose();
    _issuedAtController.dispose();
    super.dispose();
  }

  void _reload(String complexId) {
    _loadedForComplexId = complexId;
    setState(() {
      _future = ref.read(expenseServiceProvider).listByComplex(complexId);
    });
  }

  Future<void> _handleCreate(String complexId) async {
    setState(() => _createError = null);
    try {
      await ref.read(expenseServiceProvider).create(
            CreateExpenseDto(
              complexId: complexId,
              title: _titleController.text,
              description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
              totalAmount: double.tryParse(_totalAmountController.text) ?? 0,
              distributionModes: _distributionMode,
              issuedAt: _issuedAtController.text,
            ),
          );
      _titleController.clear();
      _descriptionController.clear();
      _totalAmountController.clear();
      _reload(complexId);
    } on ApiException catch (e) {
      setState(() => _createError = e.message);
    } catch (_) {
      setState(() => _createError = 'Gider oluşturulamadı.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeComplexAsync = ref.watch(activeComplexProvider);
    final canManageExpenses = ref.watch(hasPermissionProvider(Permissions.expensesCreate));

    return KatKatPage(
      child: activeComplexAsync.when(
        loading: () => const Center(child: KatKatSpinner()),
        error: (error, stack) => const KatKatEmptyState(message: 'Site bilgisi yüklenemedi.'),
        data: (activeComplex) {
          final complexId = activeComplex.id;
          if (complexId == null) {
            return const KatKatEmptyState(message: 'Önce Siteler sayfasından bir site seçin.');
          }
          if (_loadedForComplexId != complexId) _reload(complexId);

          return KatKatStack(
            children: [
              const KatKatPageHeader(title: 'Giderler'),
              if (canManageExpenses)
                KatKatCard(
                  child: KatKatStack(
                    children: [
                      const Text('Yeni Gider Ekle', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      if (_createError != null) KatKatErrorBanner(message: _createError!),
                      KatKatInput(controller: _titleController, label: 'Başlık'),
                      KatKatTextarea(controller: _descriptionController, label: 'Açıklama'),
                      KatKatRow(
                        children: [
                          SizedBox(
                            width: 140,
                            child: KatKatInput(
                              controller: _totalAmountController,
                              label: 'Toplam Tutar',
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                          SizedBox(
                            width: 200,
                            child: KatKatSelect<ExpenseDistributionMode>(
                              label: 'Dağıtım Şekli',
                              value: _distributionMode,
                              items: [
                                for (final mode in ExpenseDistributionMode.values)
                                  DropdownMenuItem(value: mode, child: Text(mode.label)),
                              ],
                              onChanged: (mode) => setState(() => _distributionMode = mode ?? _distributionMode),
                            ),
                          ),
                          SizedBox(width: 140, child: KatKatInput(controller: _issuedAtController, label: 'Tarih (YYYY-AA-GG)')),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: KatKatButton(label: 'Gider Ekle', onPressed: () => _handleCreate(complexId)),
                      ),
                    ],
                  ),
                ),
              FutureBuilder<List<ExpenseDto>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
                  if (snapshot.hasError) {
                    final message = snapshot.error is ApiException ? (snapshot.error as ApiException).message : 'Giderler yüklenemedi.';
                    return KatKatErrorBanner(message: message);
                  }
                  final expenses = snapshot.data ?? [];
                  if (expenses.isEmpty) return const KatKatEmptyState(message: 'Henüz gider eklenmemiş.');
                  return KatKatStack(
                    children: [
                      for (final expense in expenses)
                        KatKatCard(
                          child: KatKatStack(
                            children: [
                              KatKatPageHeader(
                                title: '${expense.title} — ${expense.totalAmount.toStringAsFixed(2)} ₺',
                                actions: [
                                  KatKatButton(
                                    label: _expandedExpenseId == expense.id ? 'Gizle' : 'Payları Gör',
                                    size: KatKatButtonSize.sm,
                                    variant: KatKatButtonVariant.secondary,
                                    onPressed: () => setState(() => _expandedExpenseId = _expandedExpenseId == expense.id ? null : expense.id),
                                  ),
                                ],
                              ),
                              KatKatBadge(label: expense.distributionModes.label),
                              if (_expandedExpenseId == expense.id) _ExpenseSharesSection(expenseId: expense.id),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ExpenseSharesSection extends ConsumerStatefulWidget {
  final String expenseId;

  const _ExpenseSharesSection({required this.expenseId});

  @override
  ConsumerState<_ExpenseSharesSection> createState() => _ExpenseSharesSectionState();
}

class _ExpenseSharesSectionState extends ConsumerState<_ExpenseSharesSection> {
  Future<List<ExpenseShareDto>>? _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() => _future = ref.read(expenseServiceProvider).getSharesByExpense(widget.expenseId));
  }

  Future<void> _handlePay(String shareId) async {
    try {
      await ref.read(expenseServiceProvider).payShare(shareId);
      _reload();
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('Ödeme kaydedilemedi.');
    }
  }

  void _showAlert(String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(message),
        actions: [TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Tamam'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ExpenseShareDto>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
        if (snapshot.hasError) return const KatKatErrorBanner(message: 'Paylar yüklenemedi.');
        final shares = snapshot.data ?? [];
        if (shares.isEmpty) return const KatKatEmptyState(message: 'Pay bulunamadı.');
        return KatKatStack(
          gap: 6,
          children: [
            for (final share in shares)
              KatKatRow(
                children: [
                  Text(share.flatNumber),
                  Text('${share.amount.toStringAsFixed(2)} ₺'),
                  KatKatBadge(
                    tone: share.isPaid ? KatKatBadgeTone.success : KatKatBadgeTone.danger,
                    label: share.isPaid ? 'Ödendi' : 'Bekliyor',
                  ),
                  if (!share.isPaid)
                    KatKatButton(
                      label: 'Öde',
                      size: KatKatButtonSize.sm,
                      variant: KatKatButtonVariant.secondary,
                      onPressed: () => _handlePay(share.id),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}
