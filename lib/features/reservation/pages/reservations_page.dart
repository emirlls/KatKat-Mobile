import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/active_complex/active_complex_state.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/models/common.dart';
import '../../../core/network/api_client.dart';
import '../../../core/permissions/permission_state.dart';
import '../../../core/permissions/permissions.dart';
import '../../../core/realtime/katkat_hub_events.dart';
import '../../../core/realtime/signalr_service.dart';
import '../../../core/widgets/widgets.dart';
import '../models/reservation.dart';
import '../models/resource.dart';
import '../services/reservation_service.dart';
import '../services/resource_service.dart';

KatKatBadgeTone _statusTone(ReservationStatus status) => switch (status) {
      ReservationStatus.confirmed => KatKatBadgeTone.success,
      ReservationStatus.pending => KatKatBadgeTone.normal,
      ReservationStatus.cancelled || ReservationStatus.rejected => KatKatBadgeTone.danger,
    };

/// Mirrors `ReservationsPage.tsx`: resources (parking/common areas) with per-resource
/// reservation create/approve/reject(with reason)/cancel, live-updated via KatKatHub.
class ReservationsPage extends ConsumerStatefulWidget {
  const ReservationsPage({super.key});

  @override
  ConsumerState<ReservationsPage> createState() => _ReservationsPageState();
}

class _ReservationsPageState extends ConsumerState<ReservationsPage> {
  Future<List<ResourceDto>>? _future;
  String? _complexId;
  String? _expandedResourceId;

  final _nameController = TextEditingController();
  ResourceType _type = ResourceType.parking;
  String? _createError;

  final List<void Function()> _unsubscribes = [];

  @override
  void dispose() {
    for (final unsubscribe in _unsubscribes) {
      unsubscribe();
    }
    if (_complexId != null) ref.read(signalRServiceProvider).leaveComplexGroup(_complexId!);
    _nameController.dispose();
    super.dispose();
  }

  void _bindComplex(String complexId) {
    if (_complexId == complexId) return;
    _complexId = complexId;
    final signalR = ref.read(signalRServiceProvider);
    signalR.joinComplexGroup(complexId);
    for (final event in [
      KatKatHubEvents.resourceReservationCreated,
      KatKatHubEvents.resourceReservationCancelled,
      KatKatHubEvents.resourceReservationApproved,
      KatKatHubEvents.resourceReservationRejected,
    ]) {
      _unsubscribes.add(signalR.onHubEvent(event, (_) => _reload()));
    }
    _reload();
  }

  void _reload() {
    if (_complexId == null) return;
    setState(() {
      _future = ref.read(resourceServiceProvider).listByComplex(_complexId!);
    });
  }

  Future<void> _handleCreateResource() async {
    final complexId = _complexId;
    if (complexId == null) return;
    setState(() => _createError = null);
    try {
      await ref.read(resourceServiceProvider).create(CreateResourceDto(complexId: complexId, name: _nameController.text, type: _type));
      _nameController.clear();
      _reload();
    } on ApiException catch (e) {
      setState(() => _createError = e.message);
    } catch (_) {
      setState(() => _createError = 'Kaynak oluşturulamadı.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeComplexAsync = ref.watch(activeComplexProvider);
    final canManageResources = ref.watch(hasPermissionProvider(Permissions.resourcesCreate));
    final canApprove = ref.watch(hasPermissionProvider(Permissions.resourceReservationsApprove));
    final currentUserId = ref.watch(authStateProvider).user?.id;

    return KatKatPage(
      child: activeComplexAsync.when(
        loading: () => const Center(child: KatKatSpinner()),
        error: (error, stack) => const KatKatEmptyState(message: 'Site bilgisi yüklenemedi.'),
        data: (activeComplex) {
          final complexId = activeComplex.id;
          if (complexId == null) {
            return const KatKatEmptyState(message: 'Bu hesaba bağlı bir site bulunamadı.');
          }
          WidgetsBinding.instance.addPostFrameCallback((_) => _bindComplex(complexId));

          return KatKatStack(
            children: [
              const KatKatPageHeader(title: 'Otopark & Ortak Alan Rezervasyonları'),
              if (canManageResources)
                KatKatCard(
                  child: KatKatStack(
                    children: [
                      const Text('Yeni Kaynak Ekle', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      if (_createError != null) KatKatErrorBanner(message: _createError!),
                      KatKatRow(
                        children: [
                          SizedBox(width: 220, child: KatKatInput(controller: _nameController, label: 'Kaynak adı (örn. Misafir Otoparkı 3)')),
                          SizedBox(
                            width: 180,
                            child: KatKatSelect<ResourceType>(
                              value: _type,
                              items: [for (final t in ResourceType.values) DropdownMenuItem(value: t, child: Text(t.label))],
                              onChanged: (t) => setState(() => _type = t ?? _type),
                            ),
                          ),
                          KatKatButton(label: 'Ekle', onPressed: _handleCreateResource),
                        ],
                      ),
                    ],
                  ),
                ),
              FutureBuilder<List<ResourceDto>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
                  if (snapshot.hasError) return const KatKatErrorBanner(message: 'Kaynaklar yüklenemedi.');
                  final resources = snapshot.data ?? [];
                  if (resources.isEmpty) return const KatKatEmptyState(message: 'Henüz kaynak eklenmemiş.');
                  return KatKatStack(
                    children: [
                      for (final resource in resources)
                        KatKatCard(
                          child: KatKatStack(
                            children: [
                              KatKatPageHeader(
                                title: resource.name,
                                actions: [
                                  KatKatBadge(label: resource.type.label),
                                  KatKatButton(
                                    label: _expandedResourceId == resource.id ? 'Gizle' : 'Rezervasyonları Gör',
                                    size: KatKatButtonSize.sm,
                                    variant: KatKatButtonVariant.secondary,
                                    onPressed: () => setState(() => _expandedResourceId = _expandedResourceId == resource.id ? null : resource.id),
                                  ),
                                ],
                              ),
                              if (_expandedResourceId == resource.id)
                                _ResourceReservations(resourceId: resource.id, canApprove: canApprove, currentUserId: currentUserId),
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

class _ResourceReservations extends ConsumerStatefulWidget {
  final String resourceId;
  final bool canApprove;
  final String? currentUserId;

  const _ResourceReservations({required this.resourceId, required this.canApprove, required this.currentUserId});

  @override
  ConsumerState<_ResourceReservations> createState() => _ResourceReservationsState();
}

class _ResourceReservationsState extends ConsumerState<_ResourceReservations> {
  Future<List<ResourceReservationDto>>? _future;
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();
  String? _createError;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() => _future = ref.read(reservationServiceProvider).listByResource(widget.resourceId));
  }

  Future<void> _handleCreate() async {
    setState(() => _createError = null);
    try {
      await ref.read(reservationServiceProvider).create(
            CreateResourceReservationDto(resourceId: widget.resourceId, startTime: _startTimeController.text, endTime: _endTimeController.text),
          );
      _startTimeController.clear();
      _endTimeController.clear();
      _reload();
    } on ApiException catch (e) {
      setState(() => _createError = e.message);
    } catch (_) {
      setState(() => _createError = 'Rezervasyon oluşturulamadı.');
    }
  }

  Future<void> _runAction(Future<void> Function() action) async {
    try {
      await action();
      _reload();
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('İşlem başarısız.');
    }
  }

  Future<void> _handleReject(String reservationId) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reddetme sebebini yazın'),
        content: TextField(controller: controller, maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(controller.text), child: const Text('Reddet')),
        ],
      ),
    );
    if (reason == null || reason.isEmpty) return;
    await _runAction(() => ref.read(reservationServiceProvider).reject(reservationId, reason));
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
    return KatKatStack(
      children: [
        if (_createError != null) KatKatErrorBanner(message: _createError!),
        KatKatRow(
          children: [
            SizedBox(width: 200, child: KatKatInput(controller: _startTimeController, label: 'Başlangıç (YYYY-AA-GG SS:DD)')),
            SizedBox(width: 200, child: KatKatInput(controller: _endTimeController, label: 'Bitiş (YYYY-AA-GG SS:DD)')),
            KatKatButton(label: 'Rezerve Et', onPressed: _handleCreate),
          ],
        ),
        FutureBuilder<List<ResourceReservationDto>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
            if (snapshot.hasError) return const KatKatErrorBanner(message: 'Rezervasyonlar yüklenemedi.');
            final reservations = snapshot.data ?? [];
            if (reservations.isEmpty) return const KatKatEmptyState(message: 'Rezervasyon yok.');
            return KatKatStack(
              gap: 6,
              children: [
                for (final reservation in reservations)
                  Builder(builder: (context) {
                    final isOwner = widget.currentUserId != null && reservation.reservedByUserId == widget.currentUserId;
                    final isPending = reservation.status == ReservationStatus.pending;
                    final isConfirmed = reservation.status == ReservationStatus.confirmed;
                    return KatKatStack(
                      gap: 4,
                      children: [
                        Text('${reservation.startTime} — ${reservation.endTime}'),
                        if (reservation.buildingName != null && reservation.flatNumber != null)
                          Text('Sakin: ${reservation.buildingName} - Daire ${reservation.flatNumber}'),
                        KatKatRow(
                          children: [
                            KatKatBadge(tone: _statusTone(reservation.status), label: reservation.status.label),
                            if (reservation.rejectionReason != null) Text('Sebep: ${reservation.rejectionReason}'),
                          ],
                        ),
                        KatKatRow(
                          children: [
                            if (widget.canApprove && isPending) ...[
                              KatKatButton(
                                label: 'Onayla',
                                size: KatKatButtonSize.sm,
                                variant: KatKatButtonVariant.secondary,
                                onPressed: () => _runAction(() => ref.read(reservationServiceProvider).approve(reservation.id)),
                              ),
                              KatKatButton(
                                label: 'Reddet',
                                size: KatKatButtonSize.sm,
                                variant: KatKatButtonVariant.danger,
                                onPressed: () => _handleReject(reservation.id),
                              ),
                            ],
                            if (isOwner && (isPending || isConfirmed))
                              KatKatButton(
                                label: 'İptal Et',
                                size: KatKatButtonSize.sm,
                                variant: KatKatButtonVariant.danger,
                                onPressed: () => _runAction(() => ref.read(reservationServiceProvider).cancel(reservation.id)),
                              ),
                          ],
                        ),
                      ],
                    );
                  }),
              ],
            );
          },
        ),
      ],
    );
  }
}
