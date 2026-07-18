import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/active_complex/active_complex_state.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/katkat_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../models/complex.dart';
import '../services/complex_service.dart';
import '../widgets/neighborhood_picker.dart';

/// Mirrors `ComplexPage.tsx`: view/edit the caller's own site, extend its subscription, or delete
/// it. If the caller has no site yet (a Manager whose admin-provisioned site is somehow missing),
/// shows the same "contact your admin" notice the web app does - since sites are only ever
/// created together with a Manager account by admin.
class ComplexPage extends ConsumerStatefulWidget {
  const ComplexPage({super.key});

  @override
  ConsumerState<ComplexPage> createState() => _ComplexPageState();
}

class _ComplexPageState extends ConsumerState<ComplexPage> {
  Future<ComplexDto>? _future;
  String? _loadedForId;
  bool _isEditing = false;
  String? _editError;
  bool _isSaving = false;

  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  int? _neighborhoodId;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  void _load(String id) {
    _loadedForId = id;
    _future = ref.read(complexServiceProvider).get(id);
    _future!.then((complex) {
      if (!mounted) return;
      setState(() {
        _isEditing = false;
        _nameController.text = complex.name;
        _addressController.text = complex.address ?? '';
        _latitudeController.text = complex.latitude.toString();
        _longitudeController.text = complex.longitude.toString();
        _neighborhoodId = complex.neighborhood.id;
      });
    });
  }

  Future<void> _handleSaveEdit(String complexId) async {
    if (_neighborhoodId == null) return;
    setState(() {
      _editError = null;
      _isSaving = true;
    });
    try {
      await ref.read(complexServiceProvider).update(
            complexId,
            UpdateComplexDto(
              name: _nameController.text,
              neighborhoodId: _neighborhoodId!,
              address: _addressController.text.isEmpty ? null : _addressController.text,
              latitude: double.tryParse(_latitudeController.text) ?? 0,
              longitude: double.tryParse(_longitudeController.text) ?? 0,
            ),
          );
      ref.invalidate(activeComplexProvider);
      setState(() => _load(complexId));
    } on ApiException catch (e) {
      setState(() => _editError = e.message);
    } catch (_) {
      setState(() => _editError = 'Site güncellenemedi.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleDelete(ComplexDto complex) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text('"${complex.name}" sitesini silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Sil')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(complexServiceProvider).delete(complex.id);
      ref.invalidate(activeComplexProvider);
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('Site silinemedi.');
    }
  }

  Future<void> _handleExtendSubscription(ComplexDto complex) async {
    final controller = TextEditingController();
    final newEndDate = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Yeni abonelik bitiş tarihi'),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'YYYY-AA-GG')),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(controller.text), child: const Text('Tamam')),
        ],
      ),
    );
    if (newEndDate == null || newEndDate.isEmpty) return;
    try {
      await ref.read(complexServiceProvider).extendSubscription(complex.id, ExtendComplexSubscriptionDto(newEndDate: newEndDate));
      _load(complex.id);
      setState(() {});
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('Abonelik uzatılamadı.');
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
    final colors = context.colors;

    return KatKatPage(
      child: KatKatStack(
        children: [
          const KatKatPageHeader(title: 'Sitem'),
          activeComplexAsync.when(
            loading: () => const Center(child: KatKatSpinner()),
            error: (error, stack) => const KatKatEmptyState(message: 'Site bilgisi yüklenemedi.'),
            data: (activeComplex) {
              if (activeComplex.id == null) {
                return KatKatCard(
                  child: KatKatStack(
                    children: [
                      Text('Siteniz Bulunamadı', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: colors.textHeading)),
                      const Text(
                        'Bir sitenin oluşturulması yalnızca admin tarafından, yönetici hesabınızla birlikte yapılır. '
                        'Sitenizin oluşturulması için lütfen sizi hesabınızı oluşturan admin ile iletişime geçin.',
                      ),
                    ],
                  ),
                );
              }

              if (_loadedForId != activeComplex.id) {
                _load(activeComplex.id!);
              }

              return FutureBuilder<ComplexDto>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: KatKatSpinner());
                  }
                  if (snapshot.hasError) {
                    final message = snapshot.error is ApiException ? (snapshot.error as ApiException).message : 'Site yüklenemedi.';
                    return KatKatErrorBanner(message: message);
                  }
                  final complex = snapshot.data!;
                  return KatKatCard(
                    child: KatKatStack(
                      children: [
                        KatKatPageHeader(
                          title: 'Site Bilgileri',
                          actions: _isEditing
                              ? []
                              : [
                                  KatKatButton(
                                    label: 'Düzenle',
                                    size: KatKatButtonSize.sm,
                                    variant: KatKatButtonVariant.secondary,
                                    onPressed: () => setState(() => _isEditing = true),
                                  ),
                                  KatKatButton(
                                    label: 'Sil',
                                    size: KatKatButtonSize.sm,
                                    variant: KatKatButtonVariant.danger,
                                    onPressed: () => _handleDelete(complex),
                                  ),
                                ],
                        ),
                        if (!_isEditing) ...[
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: complex.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                TextSpan(text: ' — ${complex.city.name} / ${complex.district.name} / ${complex.neighborhood.name}'),
                              ],
                            ),
                          ),
                          if (complex.address != null) Text(complex.address!),
                          Text('Konum: ${complex.latitude}, ${complex.longitude}'),
                          KatKatRow(
                            children: [
                              KatKatBadge(label: 'Abonelik başlangıcı: ${complex.subscriptionStartDate.substring(0, 10)}'),
                              KatKatBadge(
                                tone: complex.subscriptionEndDate == null ? KatKatBadgeTone.success : KatKatBadgeTone.normal,
                                label: 'Bitiş: ${complex.subscriptionEndDate?.substring(0, 10) ?? 'Süresiz'}',
                              ),
                            ],
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: KatKatButton(
                              label: 'Aboneliği Uzat',
                              size: KatKatButtonSize.sm,
                              variant: KatKatButtonVariant.secondary,
                              onPressed: () => _handleExtendSubscription(complex),
                            ),
                          ),
                        ] else ...[
                          if (_editError != null) KatKatErrorBanner(message: _editError!),
                          KatKatInput(label: 'Site Adı', controller: _nameController),
                          NeighborhoodPicker(
                            neighborhoodId: _neighborhoodId,
                            onChanged: (id) => setState(() => _neighborhoodId = id),
                          ),
                          KatKatInput(label: 'Adres', controller: _addressController),
                          KatKatRow(
                            children: [
                              SizedBox(
                                width: 160,
                                child: KatKatInput(
                                  label: 'Enlem (Latitude)',
                                  controller: _latitudeController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                ),
                              ),
                              SizedBox(
                                width: 160,
                                child: KatKatInput(
                                  label: 'Boylam (Longitude)',
                                  controller: _longitudeController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                ),
                              ),
                            ],
                          ),
                          KatKatRow(
                            children: [
                              KatKatButton(
                                label: _isSaving ? 'Kaydediliyor…' : 'Kaydet',
                                onPressed: _isSaving ? null : () => _handleSaveEdit(complex.id),
                              ),
                              KatKatButton(
                                label: 'Vazgeç',
                                variant: KatKatButtonVariant.secondary,
                                onPressed: () => setState(() => _isEditing = false),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
