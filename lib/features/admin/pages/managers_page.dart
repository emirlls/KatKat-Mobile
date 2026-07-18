import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/widgets.dart';
import '../../management/widgets/neighborhood_picker.dart';
import '../models/manager.dart';
import '../services/manager_service.dart';
import '../widgets/location_filter.dart';

class _CreateManagerForm {
  String userName = '';
  String email = '';
  String phoneNumber = '';
  String password = '';
  String siteName = '';
  int? siteNeighborhoodId;
  String siteAddress = '';
  String siteLatitude = '';
  String siteLongitude = '';
  String siteSubscriptionStartDate = DateTime.now().toIso8601String().substring(0, 10);
}

/// Mirrors `ManagersPage.tsx`: admin creates a Manager and their site together in one form, plus
/// a filterable list with edit/activate-deactivate/delete. Reachable only for the host "admin"
/// superuser.
class ManagersPage extends ConsumerStatefulWidget {
  const ManagersPage({super.key});

  @override
  ConsumerState<ManagersPage> createState() => _ManagersPageState();
}

class _ManagersPageState extends ConsumerState<ManagersPage> {
  _CreateManagerForm _form = _CreateManagerForm();
  String? _createError;
  String? _createMessage;
  bool _isCreating = false;

  Future<List<ManagerListItemDto>>? _future;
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
      _future = ref.read(managerServiceProvider).list(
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

  Future<void> _handleCreate() async {
    setState(() {
      _createError = null;
      _createMessage = null;
    });
    if (_form.siteNeighborhoodId == null) {
      setState(() => _createError = 'Lütfen sitenin il / ilçe / mahallesini seçin.');
      return;
    }
    setState(() => _isCreating = true);
    try {
      await ref.read(managerServiceProvider).create(CreateManagerDto(
            userName: _form.userName,
            email: _form.email,
            phoneNumber: _form.phoneNumber,
            password: _form.password,
            site: CreateComplexSiteDto(
              name: _form.siteName,
              neighborhoodId: _form.siteNeighborhoodId!,
              address: _form.siteAddress.isEmpty ? null : _form.siteAddress,
              latitude: double.tryParse(_form.siteLatitude) ?? 0,
              longitude: double.tryParse(_form.siteLongitude) ?? 0,
              subscriptionStartDate: _form.siteSubscriptionStartDate,
            ),
          ));
      setState(() {
        _createMessage = '"${_form.userName}" yönetici hesabı ve sitesi oluşturuldu.';
        _form = _CreateManagerForm();
      });
      _reload();
    } on ApiException catch (e) {
      setState(() => _createError = e.message);
    } catch (_) {
      setState(() => _createError = 'Yönetici oluşturulamadı.');
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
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
          const KatKatPageHeader(title: 'Yöneticiler'),
          KatKatCard(
            child: KatKatStack(
              children: [
                const Text('Yeni Yönetici Ekle', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const Text(
                  'Bir yönetici, sitesiyle birlikte oluşturulur; siteler ve daireler diğer yöneticilerden tamamen ayrıdır. '
                  'Yönetici kendi sitesini oluşturamaz - sitesi burada, hesabıyla birlikte oluşturulur.',
                ),
                if (_createError != null) KatKatErrorBanner(message: _createError!),
                if (_createMessage != null) Text(_createMessage!),
                KatKatInput(label: 'Kullanıcı Adı', initialValue: _form.userName, onChanged: (v) => _form.userName = v),
                KatKatInput(label: 'E-posta', initialValue: _form.email, onChanged: (v) => _form.email = v),
                KatKatInput(label: 'Telefon', initialValue: _form.phoneNumber, onChanged: (v) => _form.phoneNumber = v),
                KatKatInput(label: 'Şifre', isPassword: true, initialValue: _form.password, onChanged: (v) => _form.password = v),
                const Text('Site Bilgileri', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                KatKatInput(label: 'Site Adı', initialValue: _form.siteName, onChanged: (v) => _form.siteName = v),
                NeighborhoodPicker(
                  neighborhoodId: _form.siteNeighborhoodId,
                  onChanged: (id) => setState(() => _form.siteNeighborhoodId = id),
                ),
                KatKatInput(label: 'Adres', initialValue: _form.siteAddress, onChanged: (v) => _form.siteAddress = v),
                KatKatRow(
                  children: [
                    SizedBox(
                      width: 160,
                      child: KatKatInput(
                        label: 'Enlem (Latitude)',
                        initialValue: _form.siteLatitude,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        onChanged: (v) => _form.siteLatitude = v,
                      ),
                    ),
                    SizedBox(
                      width: 160,
                      child: KatKatInput(
                        label: 'Boylam (Longitude)',
                        initialValue: _form.siteLongitude,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        onChanged: (v) => _form.siteLongitude = v,
                      ),
                    ),
                  ],
                ),
                KatKatInput(
                  label: 'Abonelik Başlangıç Tarihi (YYYY-AA-GG)',
                  initialValue: _form.siteSubscriptionStartDate,
                  onChanged: (v) => _form.siteSubscriptionStartDate = v,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: KatKatButton(
                    label: _isCreating ? 'Oluşturuluyor…' : 'Yönetici ve Site Oluştur',
                    onPressed: _isCreating ? null : _handleCreate,
                  ),
                ),
              ],
            ),
          ),
          KatKatCard(
            child: KatKatStack(
              children: [
                const Text('Yöneticiler', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                KatKatRow(
                  children: [
                    SizedBox(
                      width: 220,
                      child: KatKatInput(label: 'İsim veya e-posta ara', initialValue: _nameFilter, onChanged: _onNameFilterChanged),
                    ),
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
                FutureBuilder<List<ManagerListItemDto>>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
                    if (snapshot.hasError) return const KatKatErrorBanner(message: 'Yöneticiler yüklenemedi.');
                    final managers = snapshot.data ?? [];
                    if (managers.isEmpty) return const KatKatEmptyState(message: 'Kriterlere uyan yönetici bulunamadı.');
                    return KatKatStack(
                      children: [for (final manager in managers) _ManagerRow(manager: manager, onSaved: _reload)],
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

class _ManagerRow extends ConsumerStatefulWidget {
  final ManagerListItemDto manager;
  final VoidCallback onSaved;

  const _ManagerRow({required this.manager, required this.onSaved});

  @override
  ConsumerState<_ManagerRow> createState() => _ManagerRowState();
}

class _ManagerRowState extends ConsumerState<_ManagerRow> {
  bool _isEditing = false;
  final _userNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _error;
  bool _isSaving = false;

  @override
  void dispose() {
    _userNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _startEdit() {
    setState(() {
      _error = null;
      _userNameController.text = widget.manager.userName;
      _emailController.text = widget.manager.email;
      _phoneController.text = widget.manager.phoneNumber ?? '';
      _isEditing = true;
    });
  }

  Future<void> _handleSave() async {
    setState(() {
      _error = null;
      _isSaving = true;
    });
    try {
      await ref.read(managerServiceProvider).update(
            widget.manager.tenantId,
            UpdateManagerDto(userName: _userNameController.text, email: _emailController.text, phoneNumber: _phoneController.text),
          );
      setState(() => _isEditing = false);
      widget.onSaved();
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Yönetici güncellenemedi.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(
          '"${widget.manager.userName}" yöneticisini silmek istediğinize emin misiniz? Bu işlem yöneticinin kiracısını ve içindeki tüm kullanıcıları (sakinler dahil) kalıcı olarak siler.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Sil')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(managerServiceProvider).delete(widget.manager.tenantId);
      widget.onSaved();
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('Yönetici silinemedi.');
    }
  }

  Future<void> _handleToggleActive() async {
    if (widget.manager.isActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          content: Text(
            '"${widget.manager.userName}" yöneticisini pasifleştirmek istediğinize emin misiniz? Bu işlem yöneticinin ve kiracısındaki tüm kullanıcıların giriş yapmasını engeller.',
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
      await ref.read(managerServiceProvider).setActive(widget.manager.tenantId, !widget.manager.isActive);
      widget.onSaved();
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('Yönetici durumu güncellenemedi.');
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
            KatKatRow(
              children: [
                SizedBox(width: 160, child: KatKatInput(controller: _userNameController, label: 'Kullanıcı Adı')),
                SizedBox(width: 200, child: KatKatInput(controller: _emailController, label: 'E-posta')),
                SizedBox(width: 160, child: KatKatInput(controller: _phoneController, label: 'Telefon')),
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

    final manager = widget.manager;
    final location = (manager.city != null && manager.district != null && manager.neighborhood != null)
        ? '${manager.city!.name} / ${manager.district!.name} / ${manager.neighborhood!.name}'
        : '-';

    return KatKatCard(
      child: KatKatStack(
        gap: 6,
        children: [
          KatKatRow(
            children: [
              Text(manager.userName, style: const TextStyle(fontWeight: FontWeight.w700)),
              KatKatBadge(tone: manager.isActive ? KatKatBadgeTone.success : KatKatBadgeTone.danger, label: manager.isActive ? 'Aktif' : 'Pasif'),
            ],
          ),
          Text(manager.email),
          if (manager.phoneNumber != null) Text(manager.phoneNumber!),
          Text(manager.complexName ?? 'Henüz site oluşturmadı'),
          Text(location),
          KatKatRow(
            children: [
              KatKatButton(label: 'Düzenle', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.secondary, onPressed: _startEdit),
              KatKatButton(
                label: manager.isActive ? 'Pasifleştir' : 'Aktifleştir',
                size: KatKatButtonSize.sm,
                variant: KatKatButtonVariant.secondary,
                onPressed: _handleToggleActive,
              ),
              KatKatButton(label: 'Sil', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.danger, onPressed: _handleDelete),
            ],
          ),
        ],
      ),
    );
  }
}
