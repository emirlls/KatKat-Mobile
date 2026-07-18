import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/widgets.dart';
import '../../management/models/complex.dart';
import '../../management/widgets/neighborhood_picker.dart';
import '../models/admin_complex.dart';
import '../services/admin_complex_service.dart';
import '../widgets/location_filter.dart';

/// Mirrors `AllSitesPage.tsx`: every site (active and inactive) across every tenant, with a
/// name+location filter, edit/delete/activate actions, and a buildings -> flats -> residents
/// detail drill-down. Reachable only for the host "admin" superuser.
class AllSitesPage extends ConsumerStatefulWidget {
  const AllSitesPage({super.key});

  @override
  ConsumerState<AllSitesPage> createState() => _AllSitesPageState();
}

class _AllSitesPageState extends ConsumerState<AllSitesPage> {
  Future<List<AdminComplexListItemDto>>? _future;
  String _nameFilter = '';
  String _debouncedNameFilter = '';
  Timer? _debounceTimer;
  LocationFilterValue _locationFilter = LocationFilterValue.empty;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _future = ref.read(adminComplexServiceProvider).searchAcrossAllTenants(
            cityId: _locationFilter.cityId,
            districtId: _locationFilter.districtId,
            neighborhoodId: _locationFilter.neighborhoodId,
            name: _debouncedNameFilter,
          );
    });
  }

  void _onNameFilterChanged(String value) {
    setState(() => _nameFilter = value);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() => _debouncedNameFilter = value);
      _reload();
    });
  }

  void _resetFilters() {
    setState(() {
      _nameFilter = '';
      _debouncedNameFilter = '';
      _locationFilter = LocationFilterValue.empty;
    });
    _reload();
  }

  void _showDetail(String complexId) {
    showKatKatModal(
      context: context,
      title: 'Site Detayı',
      builder: (context) => _SiteDetailView(complexId: complexId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authStateProvider).user?.isAdmin ?? false;
    if (!isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/');
      });
      return const SizedBox.shrink();
    }

    return KatKatPage(
      child: KatKatStack(
        children: [
          const KatKatPageHeader(title: 'Tüm Siteler'),
          KatKatCard(
            child: KatKatStack(
              children: [
                KatKatRow(
                  children: [
                    SizedBox(width: 220, child: KatKatInput(label: 'Site adı ara', initialValue: _nameFilter, onChanged: _onNameFilterChanged)),
                    KatKatButton(label: 'Filtreyi Sıfırla', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.secondary, onPressed: _resetFilters),
                  ],
                ),
                LocationFilter(
                  value: _locationFilter,
                  onChanged: (value) {
                    setState(() => _locationFilter = value);
                    _reload();
                  },
                ),
                FutureBuilder<List<AdminComplexListItemDto>>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
                    if (snapshot.hasError) return const KatKatErrorBanner(message: 'Siteler yüklenemedi.');
                    final sites = snapshot.data ?? [];
                    if (sites.isEmpty) return const KatKatEmptyState(message: 'Kriterlere uyan site bulunamadı.');
                    return KatKatStack(
                      children: [for (final site in sites) _SiteRow(site: site, onSaved: _reload, onShowDetail: _showDetail)],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SiteRow extends ConsumerStatefulWidget {
  final AdminComplexListItemDto site;
  final VoidCallback onSaved;
  final ValueChanged<String> onShowDetail;

  const _SiteRow({required this.site, required this.onSaved, required this.onShowDetail});

  @override
  ConsumerState<_SiteRow> createState() => _SiteRowState();
}

class _SiteRowState extends ConsumerState<_SiteRow> {
  bool _isEditing = false;
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  int? _neighborhoodId;
  String? _error;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  void _startEdit() {
    final complex = widget.site.complex;
    setState(() {
      _error = null;
      _nameController.text = complex.name;
      _addressController.text = complex.address ?? '';
      _latitudeController.text = complex.latitude.toString();
      _longitudeController.text = complex.longitude.toString();
      _neighborhoodId = complex.neighborhood.id;
      _isEditing = true;
    });
  }

  Future<void> _handleSave() async {
    if (_neighborhoodId == null) return;
    setState(() {
      _error = null;
      _isSaving = true;
    });
    try {
      await ref.read(adminComplexServiceProvider).updateAcrossAllTenants(
            widget.site.complex.id,
            UpdateComplexDto(
              name: _nameController.text,
              neighborhoodId: _neighborhoodId!,
              address: _addressController.text.isEmpty ? null : _addressController.text,
              latitude: double.tryParse(_latitudeController.text) ?? 0,
              longitude: double.tryParse(_longitudeController.text) ?? 0,
            ),
          );
      setState(() => _isEditing = false);
      widget.onSaved();
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Site güncellenemedi.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text('"${widget.site.complex.name}" sitesini silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Sil')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(adminComplexServiceProvider).deleteAcrossAllTenants(widget.site.complex.id);
      widget.onSaved();
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('Site silinemedi.');
    }
  }

  Future<void> _handleExtendSubscription() async {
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
      await ref.read(adminComplexServiceProvider).extendSubscriptionAcrossAllTenants(widget.site.complex.id, ExtendComplexSubscriptionDto(newEndDate: newEndDate));
      widget.onSaved();
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('Abonelik uzatılamadı.');
    }
  }

  Future<void> _handleToggleActive() async {
    if (widget.site.complex.isActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          content: Text(
            '"${widget.site.complex.name}" sitesini pasifleştirmek istediğinize emin misiniz? Bu işlem siteyi lider tablosu ve yakınımdaki siteler görünümünden kaldırır.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Vazgeç')),
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Pasifleştir')),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    try {
      await ref.read(adminComplexServiceProvider).setActiveAcrossAllTenants(widget.site.complex.id, !widget.site.complex.isActive);
      widget.onSaved();
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('Site durumu güncellenemedi.');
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
    if (_isEditing) {
      return KatKatCard(
        child: KatKatStack(
          children: [
            if (_error != null) KatKatErrorBanner(message: _error!),
            KatKatInput(controller: _nameController, label: 'Site Adı'),
            NeighborhoodPicker(neighborhoodId: _neighborhoodId, onChanged: (id) => setState(() => _neighborhoodId = id)),
            KatKatInput(controller: _addressController, label: 'Adres'),
            KatKatRow(
              children: [
                SizedBox(width: 160, child: KatKatInput(controller: _latitudeController, label: 'Enlem (Latitude)')),
                SizedBox(width: 160, child: KatKatInput(controller: _longitudeController, label: 'Boylam (Longitude)')),
              ],
            ),
            KatKatRow(
              children: [
                KatKatButton(label: _isSaving ? 'Kaydediliyor…' : 'Kaydet', size: KatKatButtonSize.sm, onPressed: _isSaving ? null : _handleSave),
                KatKatButton(label: 'Vazgeç', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.secondary, onPressed: () => setState(() => _isEditing = false)),
              ],
            ),
          ],
        ),
      );
    }

    final complex = widget.site.complex;
    return KatKatCard(
      child: KatKatStack(
        gap: 6,
        children: [
          KatKatRow(
            children: [
              Text(complex.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              KatKatBadge(tone: complex.isActive ? KatKatBadgeTone.success : KatKatBadgeTone.danger, label: complex.isActive ? 'Aktif' : 'Pasif'),
            ],
          ),
          Text('${complex.city.name} / ${complex.district.name} / ${complex.neighborhood.name}'),
          Text(complex.address ?? '-'),
          Text('${complex.subscriptionStartDate.substring(0, 10)} – ${complex.subscriptionEndDate?.substring(0, 10) ?? 'Süresiz'}'),
          KatKatRow(
            children: [
              KatKatButton(label: 'Detay Gör', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.secondary, onPressed: () => widget.onShowDetail(complex.id)),
              KatKatButton(label: 'Düzenle', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.secondary, onPressed: _startEdit),
              KatKatButton(
                label: complex.isActive ? 'Pasifleştir' : 'Aktifleştir',
                size: KatKatButtonSize.sm,
                variant: KatKatButtonVariant.secondary,
                onPressed: _handleToggleActive,
              ),
              KatKatButton(label: 'Aboneliği Uzat', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.secondary, onPressed: _handleExtendSubscription),
              KatKatButton(label: 'Sil', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.danger, onPressed: _handleDelete),
            ],
          ),
        ],
      ),
    );
  }
}

class _SiteDetailView extends ConsumerWidget {
  final String complexId;

  const _SiteDetailView({required this.complexId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<AdminSiteDetailDto>(
      future: ref.read(adminComplexServiceProvider).getDetailAcrossAllTenants(complexId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
        if (snapshot.hasError) return const KatKatErrorBanner(message: 'Site detayı yüklenemedi.');
        final detail = snapshot.data;
        if (detail == null) return const SizedBox.shrink();

        return SizedBox(
          width: double.maxFinite,
          child: KatKatStack(
            children: [
              if (detail.complex.address != null) Text(detail.complex.address!),
              Text('Konum: ${detail.complex.latitude}, ${detail.complex.longitude}'),
              KatKatRow(
                children: [
                  KatKatBadge(label: 'Abonelik başlangıcı: ${detail.complex.subscriptionStartDate.substring(0, 10)}'),
                  KatKatBadge(
                    tone: detail.complex.subscriptionEndDate == null ? KatKatBadgeTone.success : KatKatBadgeTone.normal,
                    label: 'Bitiş: ${detail.complex.subscriptionEndDate?.substring(0, 10) ?? 'Süresiz'}',
                  ),
                ],
              ),
              if (detail.buildings.isEmpty) const KatKatEmptyState(message: 'Bu sitede henüz blok yok.'),
              for (final building in detail.buildings)
                KatKatCard(
                  child: KatKatStack(
                    children: [
                      Text(
                        '${building.name}${building.floorCount != null ? ' — ${building.floorCount} Kat' : ''}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (building.flats.isEmpty) const KatKatEmptyState(message: 'Bu blokta henüz daire yok.'),
                      for (final flat in building.flats)
                        KatKatStack(
                          gap: 4,
                          children: [
                            Text(
                              'Daire ${flat.flatNumber}${flat.floorNumber != null ? ' — Kat ${flat.floorNumber}' : ''} — Arsa Payı: ${flat.shareFactor}',
                            ),
                            if (flat.residents.isEmpty)
                              const KatKatEmptyState(message: 'Bu dairede henüz sakin yok.')
                            else
                              KatKatRow(
                                children: [for (final resident in flat.residents) KatKatBadge(label: '${resident.userName} — ${resident.role.label}')],
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
