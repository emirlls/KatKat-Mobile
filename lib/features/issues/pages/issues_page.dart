import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/active_complex/active_complex_state.dart';
import '../../../core/network/api_client.dart';
import '../../../core/models/common.dart';
import '../../../core/permissions/permission_state.dart';
import '../../../core/permissions/permissions.dart';
import '../../../core/realtime/katkat_hub_events.dart';
import '../../../core/realtime/signalr_service.dart';
import '../../../core/widgets/widgets.dart';
import '../../management/models/building.dart';
import '../../management/services/building_service.dart';
import '../models/issue.dart';
import '../services/issue_service.dart';

/// Mirrors `IssuesPage.tsx`, including live updates via KatKatHub for the active complex.
class IssuesPage extends ConsumerStatefulWidget {
  const IssuesPage({super.key});

  @override
  ConsumerState<IssuesPage> createState() => _IssuesPageState();
}

class _IssuesPageState extends ConsumerState<IssuesPage> {
  Future<List<IssueDto>>? _future;
  String? _complexId;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _buildingId;
  Future<List<BuildingDto>>? _buildingsFuture;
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
    super.dispose();
  }

  void _bindComplex(String complexId) {
    if (_complexId == complexId) return;
    _complexId = complexId;
    ref.read(signalRServiceProvider).joinComplexGroup(complexId);
    final signalR = ref.read(signalRServiceProvider);
    for (final event in [KatKatHubEvents.issueCreated, KatKatHubEvents.issueInProgress, KatKatHubEvents.issueResolved]) {
      _unsubscribes.add(signalR.onHubEvent(event, (_) => _reload()));
    }
    _buildingsFuture = ref.read(buildingServiceProvider).listByComplex(complexId);
    _reload();
  }

  void _reload() {
    if (_complexId == null) return;
    setState(() {
      _future = ref.read(issueServiceProvider).listByComplex(_complexId!);
    });
  }

  Future<void> _handleCreate() async {
    final complexId = _complexId;
    if (complexId == null) return;
    setState(() => _createError = null);
    try {
      await ref.read(issueServiceProvider).create(
            CreateIssueDto(
              complexId: complexId,
              buildingId: _buildingId,
              title: _titleController.text,
              description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
            ),
          );
      _titleController.clear();
      _descriptionController.clear();
      setState(() => _buildingId = null);
      _reload();
    } on ApiException catch (e) {
      setState(() => _createError = e.message);
    } catch (_) {
      setState(() => _createError = 'Arıza bildirilemedi.');
    }
  }

  Future<void> _handleStartProgress(String id) async {
    try {
      await ref.read(issueServiceProvider).startProgress(id);
      _reload();
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('İşlem başarısız.');
    }
  }

  Future<void> _handleResolve(String id) async {
    try {
      await ref.read(issueServiceProvider).resolve(id);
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
    final canResolve = ref.watch(hasPermissionProvider(Permissions.issuesResolve));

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
              const KatKatPageHeader(title: 'Arızalar'),
              KatKatCard(
                child: KatKatStack(
                  children: [
                    const Text('Arıza Bildir', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    if (_createError != null) KatKatErrorBanner(message: _createError!),
                    KatKatInput(controller: _titleController, label: 'Başlık'),
                    KatKatTextarea(controller: _descriptionController, label: 'Açıklama'),
                    FutureBuilder<List<BuildingDto>>(
                      future: _buildingsFuture,
                      builder: (context, snapshot) {
                        final buildings = snapshot.data ?? [];
                        return KatKatSelect<String>(
                          label: 'Blok (opsiyonel)',
                          value: _buildingId,
                          items: [
                            const DropdownMenuItem(value: null, child: Text('Genel (blok seçilmedi)')),
                            for (final building in buildings) DropdownMenuItem(value: building.id, child: Text(building.name)),
                          ],
                          onChanged: (value) => setState(() => _buildingId = value),
                        );
                      },
                    ),
                    Align(alignment: Alignment.centerLeft, child: KatKatButton(label: 'Bildir', onPressed: _handleCreate)),
                  ],
                ),
              ),
              FutureBuilder<List<IssueDto>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
                  if (snapshot.hasError) return const KatKatErrorBanner(message: 'Arızalar yüklenemedi.');
                  final issues = snapshot.data ?? [];
                  if (issues.isEmpty) return const KatKatEmptyState(message: 'Henüz arıza bildirilmemiş.');
                  return KatKatStack(
                    children: [
                      for (final issue in issues)
                        KatKatCard(
                          child: KatKatStack(
                            gap: 6,
                            children: [
                              KatKatRow(
                                children: [
                                  Text(issue.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  if (issue.buildingName != null) KatKatBadge(label: issue.buildingName!),
                                ],
                              ),
                              if (issue.description != null) Text(issue.description!),
                              KatKatBadge(
                                tone: switch (issue.statuses) {
                                  IssueStatus.resolved => KatKatBadgeTone.success,
                                  IssueStatus.inProgress => KatKatBadgeTone.normal,
                                  IssueStatus.open => KatKatBadgeTone.danger,
                                },
                                label: issue.statuses.label,
                              ),
                              if (canResolve)
                                KatKatRow(
                                  children: [
                                    if (issue.statuses == IssueStatus.open)
                                      KatKatButton(label: 'İşleme Al', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.secondary, onPressed: () => _handleStartProgress(issue.id)),
                                    if (issue.statuses == IssueStatus.inProgress)
                                      KatKatButton(label: 'Çözüldü', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.secondary, onPressed: () => _handleResolve(issue.id)),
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
