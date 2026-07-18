import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/active_complex/active_complex_state.dart';
import '../../../core/models/common.dart';
import '../../../core/network/api_client.dart';
import '../../../core/permissions/permission_state.dart';
import '../../../core/permissions/permissions.dart';
import '../../../core/realtime/katkat_hub_events.dart';
import '../../../core/realtime/signalr_service.dart';
import '../../../core/toast/toast_state.dart';
import '../../../core/widgets/widgets.dart';
import '../../management/models/flat.dart';
import '../../management/services/flat_service.dart';
import '../models/sos_alert.dart';
import '../services/sos_alert_service.dart';

/// Mirrors `SosPage.tsx`: report own status, and a live per-flat alert matrix. Resolved alerts
/// are excluded by `getActiveByComplex` on the backend, so they disappear immediately once
/// marked resolved (matching the backend fix that keeps this list active-only).
class SosPage extends ConsumerStatefulWidget {
  const SosPage({super.key});

  @override
  ConsumerState<SosPage> createState() => _SosPageState();
}

class _SosPageState extends ConsumerState<SosPage> {
  Future<List<SosAlertDto>>? _alertsFuture;
  Future<List<FlatDto>>? _myFlatsFuture;
  String? _complexId;
  String? _selectedFlatId;
  String? _reportError;

  final List<void Function()> _unsubscribes = [];

  @override
  void dispose() {
    for (final unsubscribe in _unsubscribes) {
      unsubscribe();
    }
    if (_complexId != null) ref.read(signalRServiceProvider).leaveComplexGroup(_complexId!);
    super.dispose();
  }

  void _bindComplex(String complexId) {
    if (_complexId == complexId) return;
    _complexId = complexId;
    final signalR = ref.read(signalRServiceProvider);
    signalR.joinComplexGroup(complexId);
    for (final event in [KatKatHubEvents.sosAlert, KatKatHubEvents.sosAlertResolved]) {
      _unsubscribes.add(signalR.onHubEvent(event, (_) => _reloadAlerts()));
    }
    _myFlatsFuture = ref.read(flatServiceProvider).getMyFlats(complexId)
      ..then((flats) {
        if (mounted && flats.length == 1) setState(() => _selectedFlatId = flats.first.id);
      });
    _reloadAlerts();
  }

  void _reloadAlerts() {
    if (_complexId == null) return;
    setState(() {
      _alertsFuture = ref.read(sosAlertServiceProvider).getActiveByComplex(_complexId!);
    });
  }

  Future<void> _report(SosStatus status) async {
    final complexId = _complexId;
    final flatId = _selectedFlatId;
    if (complexId == null || flatId == null) {
      setState(() => _reportError = 'Daireniz belirlenemedi.');
      return;
    }
    setState(() => _reportError = null);
    try {
      await ref.read(sosAlertServiceProvider).report(complexId, flatId, status);
      _reloadAlerts();
    } on ApiException catch (e) {
      setState(() => _reportError = e.message);
    } catch (_) {
      setState(() => _reportError = 'Durum bildirilemedi.');
    }
  }

  Future<void> _handleResolve(String id) async {
    try {
      await ref.read(sosAlertServiceProvider).resolve(id);
      _reloadAlerts();
      ref.read(toastProvider.notifier).show('Sakinin durumu "yardım ulaştı" olarak işaretlendi.', tone: ToastTone.success);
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
    final canMarkHelpArrived = ref.watch(hasPermissionProvider(Permissions.sosAlertsResolve));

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
              const KatKatPageHeader(title: 'SOS / Kriz Modu'),
              KatKatCard(
                child: KatKatStack(
                  children: [
                    const Text('Durumumu Bildir', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    FutureBuilder<List<FlatDto>>(
                      future: _myFlatsFuture,
                      builder: (context, snapshot) {
                        final flats = snapshot.data;
                        if (flats == null) return const Center(child: KatKatSpinner());
                        if (flats.isEmpty) {
                          return const KatKatEmptyState(
                            message: 'Bu sitede bir daireniz bulunmuyor. Bina yöneticinizden sizi bir daireye eklemesini isteyin.',
                          );
                        }
                        if (flats.length == 1) {
                          return Text.rich(TextSpan(children: [
                            const TextSpan(text: 'Daireniz: '),
                            TextSpan(text: flats.first.flatNumber, style: const TextStyle(fontWeight: FontWeight.w700)),
                          ]));
                        }
                        return KatKatSelect<String>(
                          label: 'Daireniz',
                          value: _selectedFlatId,
                          items: [
                            const DropdownMenuItem(value: null, child: Text('Seçiniz')),
                            for (final flat in flats) DropdownMenuItem(value: flat.id, child: Text('Daire ${flat.flatNumber}')),
                          ],
                          onChanged: (id) => setState(() => _selectedFlatId = id),
                        );
                      },
                    ),
                    if (_reportError != null) KatKatErrorBanner(message: _reportError!),
                    KatKatRow(
                      children: [
                        KatKatButton(
                          label: 'Güvendeyim',
                          variant: KatKatButtonVariant.secondary,
                          onPressed: _selectedFlatId == null ? null : () => _report(SosStatus.safeConfirmed),
                        ),
                        KatKatButton(
                          label: 'Yardım Lazım',
                          variant: KatKatButtonVariant.danger,
                          onPressed: _selectedFlatId == null ? null : () => _report(SosStatus.helpNeeded),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              KatKatCard(
                child: KatKatStack(
                  children: [
                    const Text('Canlı Kat Matrisi', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    FutureBuilder<List<SosAlertDto>>(
                      future: _alertsFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
                        if (snapshot.hasError) return const KatKatErrorBanner(message: 'Uyarılar yüklenemedi.');
                        final alerts = snapshot.data ?? [];
                        if (alerts.isEmpty) return const KatKatEmptyState(message: 'Aktif bir uyarı yok.');
                        return KatKatStack(
                          gap: 6,
                          children: [
                            for (final alert in alerts)
                              KatKatRow(
                                children: [
                                  Text('${alert.buildingName} - Daire: ${alert.flatNumber}'),
                                  KatKatBadge(
                                    tone: alert.status == SosStatus.helpNeeded ? KatKatBadgeTone.danger : KatKatBadgeTone.success,
                                    label: alert.status.label,
                                  ),
                                  if (canMarkHelpArrived && alert.status == SosStatus.helpNeeded)
                                    KatKatButton(
                                      label: 'Yardım Ulaştı',
                                      size: KatKatButtonSize.sm,
                                      variant: KatKatButtonVariant.secondary,
                                      onPressed: () => _handleResolve(alert.id),
                                    ),
                                ],
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
