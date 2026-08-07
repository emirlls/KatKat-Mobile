import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/active_complex/active_complex_state.dart';
import '../../../core/models/common.dart';
import '../../../core/network/api_client.dart';
import '../../../core/realtime/katkat_hub_events.dart';
import '../../../core/realtime/signalr_service.dart';
import '../../../core/widgets/widgets.dart';
import '../models/p2p_request.dart';
import '../services/p2p_request_service.dart';

/// Mirrors `P2PRequestsPage.tsx`, with live updates via KatKatHub for the active complex.
class P2PRequestsPage extends ConsumerStatefulWidget {
  const P2PRequestsPage({super.key});

  @override
  ConsumerState<P2PRequestsPage> createState() => _P2PRequestsPageState();
}

class _P2PRequestsPageState extends ConsumerState<P2PRequestsPage> {
  Future<List<P2PRequestDto>>? _future;
  String? _complexId;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _neededUntilController = TextEditingController();
  String? _createError;

  final List<void Function()> _unsubscribes = [];

  @override
  void dispose() {
    for (final unsubscribe in _unsubscribes) {
      unsubscribe();
    }
    if (_complexId != null) ref.read(signalRServiceProvider).leaveComplexGroup(_complexId!);
    _titleController.dispose();
    _descriptionController.dispose();
    _neededUntilController.dispose();
    super.dispose();
  }

  void _bindComplex(String complexId) {
    if (_complexId == complexId) return;
    _complexId = complexId;
    final signalR = ref.read(signalRServiceProvider);
    signalR.joinComplexGroup(complexId);
    for (final event in [KatKatHubEvents.p2pRequestCreated, KatKatHubEvents.p2pRequestFulfilled, KatKatHubEvents.p2pRequestCancelled]) {
      _unsubscribes.add(signalR.onHubEvent(event, (_) => _reload()));
    }
    _reload();
  }

  void _reload() {
    if (_complexId == null) return;
    setState(() {
      _future = ref.read(p2pRequestServiceProvider).listByComplex(_complexId!);
    });
  }

  Future<void> _handleCreate() async {
    final complexId = _complexId;
    if (complexId == null) return;
    setState(() => _createError = null);
    try {
      await ref.read(p2pRequestServiceProvider).create(
            CreateP2PRequestDto(
              complexId: complexId,
              title: _titleController.text,
              description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
              neededUntil: _neededUntilController.text.isEmpty ? null : _neededUntilController.text,
            ),
          );
      _titleController.clear();
      _descriptionController.clear();
      _neededUntilController.clear();
      _reload();
    } on ApiException catch (e) {
      setState(() => _createError = e.message);
    } catch (_) {
      setState(() => _createError = 'Talep oluşturulamadı.');
    }
  }

  Future<void> _handleFulfill(String id) async {
    try {
      await ref.read(p2pRequestServiceProvider).fulfill(id);
      _reload();
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('İşlem başarısız.');
    }
  }

  Future<void> _handleCancel(String id) async {
    try {
      await ref.read(p2pRequestServiceProvider).cancel(id);
      _reload();
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('İşlem başarısız.');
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
    final activeComplexAsync = ref.watch(activeComplexProvider);

    return KatKatPage(
      child: activeComplexAsync.when(
        loading: () => const Center(child: KatKatSpinner()),
        error: (error, stack) => const KatKatEmptyState(message: 'Site bilgisi yüklenemedi.'),
        data: (activeComplex) {
          final complexId = activeComplex.id;
          if (complexId == null) {
            return const KatKatEmptyState(message: 'Önce Siteler sayfasından bir site seçin.');
          }
          WidgetsBinding.instance.addPostFrameCallback((_) => _bindComplex(complexId));

          return KatKatStack(
            children: [
              const KatKatPageHeader(title: 'Komşu Talepleri'),
              KatKatCard(
                child: KatKatStack(
                  children: [
                    const Text('Yardım/İhtiyaç Talebi Oluştur', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    if (_createError != null) KatKatErrorBanner(message: _createError!),
                    KatKatInput(controller: _titleController, label: 'Başlık'),
                    KatKatTextarea(controller: _descriptionController, label: 'Açıklama'),
                    KatKatInput(controller: _neededUntilController, label: 'İhtiyacın Bitiş Zamanı (opsiyonel, YYYY-AA-GG SS:DD)'),
                    Align(alignment: Alignment.centerLeft, child: KatKatButton(label: 'Talep Oluştur', onPressed: _handleCreate)),
                  ],
                ),
              ),
              FutureBuilder<List<P2PRequestDto>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
                  if (snapshot.hasError) return const KatKatErrorBanner(message: 'Talepler yüklenemedi.');
                  final requests = snapshot.data ?? [];
                  if (requests.isEmpty) return const KatKatEmptyState(message: 'Henüz açık bir talep yok.');
                  return KatKatStack(
                    children: [
                      for (final request in requests)
                        KatKatCard(
                          child: KatKatStack(
                            gap: 6,
                            children: [
                              Text(request.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                              if (request.buildingName != null && request.flatNumber != null)
                                KatKatBadge(label: '${request.buildingName} - Daire ${request.flatNumber}'),
                              if (request.description != null) Text(request.description!),
                              KatKatBadge(
                                tone: switch (request.status) {
                                  P2PRequestStatus.fulfilled => KatKatBadgeTone.success,
                                  P2PRequestStatus.cancelled => KatKatBadgeTone.danger,
                                  P2PRequestStatus.open => KatKatBadgeTone.normal,
                                },
                                label: request.status.label,
                              ),
                              if (request.status == P2PRequestStatus.open)
                                KatKatRow(
                                  children: [
                                    KatKatButton(label: 'Karşılıyorum', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.secondary, onPressed: () => _handleFulfill(request.id)),
                                    KatKatButton(label: 'İptal Et', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.danger, onPressed: () => _handleCancel(request.id)),
                                  ],
                                ),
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
