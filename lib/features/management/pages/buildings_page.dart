import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/active_complex/active_complex_state.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/widgets.dart';
import '../models/building.dart';
import '../services/building_service.dart';

/// Mirrors `BuildingsPage.tsx`.
class BuildingsPage extends ConsumerStatefulWidget {
  const BuildingsPage({super.key});

  @override
  ConsumerState<BuildingsPage> createState() => _BuildingsPageState();
}

class _BuildingsPageState extends ConsumerState<BuildingsPage> {
  Future<List<BuildingDto>>? _future;
  String? _loadedForComplexId;

  final _nameController = TextEditingController();
  final _floorCountController = TextEditingController();
  String? _createError;
  bool _isCreating = false;

  String? _editingBuildingId;
  final _editNameController = TextEditingController();
  final _editFloorCountController = TextEditingController();
  String? _editError;

  @override
  void dispose() {
    _nameController.dispose();
    _floorCountController.dispose();
    _editNameController.dispose();
    _editFloorCountController.dispose();
    super.dispose();
  }

  void _reload(String complexId) {
    _loadedForComplexId = complexId;
    setState(() {
      _future = ref.read(buildingServiceProvider).listByComplex(complexId);
    });
  }

  Future<void> _handleCreate(String complexId) async {
    setState(() {
      _createError = null;
      _isCreating = true;
    });
    try {
      await ref.read(buildingServiceProvider).create(
            CreateBuildingDto(
              complexId: complexId,
              name: _nameController.text,
              floorCount: _floorCountController.text.isEmpty ? null : int.tryParse(_floorCountController.text),
            ),
          );
      _nameController.clear();
      _floorCountController.clear();
      _reload(complexId);
    } on ApiException catch (e) {
      setState(() => _createError = e.message);
    } catch (_) {
      setState(() => _createError = 'Blok oluşturulamadı.');
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  void _startEdit(BuildingDto building) {
    setState(() {
      _editingBuildingId = building.id;
      _editError = null;
      _editNameController.text = building.name;
      _editFloorCountController.text = building.floorCount?.toString() ?? '';
    });
  }

  Future<void> _handleSaveEdit(String complexId) async {
    final id = _editingBuildingId;
    if (id == null) return;
    setState(() => _editError = null);
    try {
      await ref.read(buildingServiceProvider).update(
            id,
            UpdateBuildingDto(
              name: _editNameController.text,
              floorCount: _editFloorCountController.text.isEmpty ? null : int.tryParse(_editFloorCountController.text),
            ),
          );
      setState(() => _editingBuildingId = null);
      _reload(complexId);
    } on ApiException catch (e) {
      setState(() => _editError = e.message);
    } catch (_) {
      setState(() => _editError = 'Blok güncellenemedi.');
    }
  }

  Future<void> _handleDelete(String complexId, BuildingDto building) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text('"${building.name}" bloğunu silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Sil')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(buildingServiceProvider).delete(building.id);
      _reload(complexId);
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('Blok silinemedi.');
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
          if (_loadedForComplexId != complexId) {
            _reload(complexId);
          }

          return KatKatStack(
            children: [
              const KatKatPageHeader(title: 'Bloklar'),
              KatKatCard(
                child: KatKatStack(
                  children: [
                    const Text('Yeni Blok Ekle', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    if (_createError != null) KatKatErrorBanner(message: _createError!),
                    KatKatRow(
                      children: [
                        SizedBox(width: 180, child: KatKatInput(controller: _nameController, label: 'Blok adı (örn. A Blok)')),
                        SizedBox(
                          width: 120,
                          child: KatKatInput(
                            controller: _floorCountController,
                            label: 'Kat sayısı',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        KatKatButton(
                          label: 'Ekle',
                          onPressed: _isCreating ? null : () => _handleCreate(complexId),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              KatKatCard(
                child: FutureBuilder<List<BuildingDto>>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: KatKatSpinner());
                    }
                    if (snapshot.hasError) {
                      final message = snapshot.error is ApiException ? (snapshot.error as ApiException).message : 'Bloklar yüklenemedi.';
                      return KatKatErrorBanner(message: message);
                    }
                    final buildings = snapshot.data ?? [];
                    if (buildings.isEmpty) {
                      return const KatKatEmptyState(message: 'Henüz blok eklenmemiş.');
                    }
                    return KatKatStack(
                      children: [
                        if (_editError != null) KatKatErrorBanner(message: _editError!),
                        for (final building in buildings)
                          _editingBuildingId == building.id
                              ? KatKatRow(
                                  children: [
                                    SizedBox(width: 160, child: KatKatInput(controller: _editNameController, label: 'Blok adı')),
                                    SizedBox(
                                      width: 120,
                                      child: KatKatInput(
                                        controller: _editFloorCountController,
                                        label: 'Kat sayısı',
                                        keyboardType: TextInputType.number,
                                      ),
                                    ),
                                    KatKatButton(label: 'Kaydet', onPressed: () => _handleSaveEdit(complexId)),
                                    KatKatButton(
                                      label: 'Vazgeç',
                                      variant: KatKatButtonVariant.secondary,
                                      onPressed: () => setState(() => _editingBuildingId = null),
                                    ),
                                  ],
                                )
                              : Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text('${building.name} — ${building.floorCount != null ? '${building.floorCount} kat' : '-'}'),
                                      ),
                                      TextButton(
                                        onPressed: () => context.go('/buildings/${building.id}/flats'),
                                        child: const Text('Daireleri Gör'),
                                      ),
                                      KatKatButton(
                                        label: 'Düzenle',
                                        size: KatKatButtonSize.sm,
                                        variant: KatKatButtonVariant.secondary,
                                        onPressed: () => _startEdit(building),
                                      ),
                                      const SizedBox(width: 4),
                                      KatKatButton(
                                        label: 'Sil',
                                        size: KatKatButtonSize.sm,
                                        variant: KatKatButtonVariant.danger,
                                        onPressed: () => _handleDelete(complexId, building),
                                      ),
                                    ],
                                  ),
                                ),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
