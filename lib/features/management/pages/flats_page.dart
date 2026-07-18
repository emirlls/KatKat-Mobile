import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/common.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/widgets.dart';
import '../models/flat.dart';
import '../services/flat_service.dart';
import '../services/resident_invitation_service.dart';

/// Mirrors `FlatsPage.tsx`: list/create/edit/delete Flats for one Building, plus per-flat
/// resident-invitation generation, self-join requests, and an expandable FlatMembers section
/// (approve/promote/remove/edit-info).
class FlatsPage extends ConsumerStatefulWidget {
  final String buildingId;

  const FlatsPage({super.key, required this.buildingId});

  @override
  ConsumerState<FlatsPage> createState() => _FlatsPageState();
}

class _FlatsPageState extends ConsumerState<FlatsPage> {
  Future<List<FlatDto>>? _future;
  int _refreshKey = 0;
  String? _expandedFlatId;

  String? _editingFlatId;
  final _editFlatNumberController = TextEditingController();
  final _editFloorNumberController = TextEditingController();
  final _editShareFactorController = TextEditingController(text: '1');
  String? _editError;

  final _flatNumberController = TextEditingController();
  final _floorNumberController = TextEditingController();
  final _shareFactorController = TextEditingController(text: '1');
  String? _createError;

  final Map<String, String> _inviteLinksByFlatId = {};
  final Map<String, String> _inviteErrorsByFlatId = {};

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _editFlatNumberController.dispose();
    _editFloorNumberController.dispose();
    _editShareFactorController.dispose();
    _flatNumberController.dispose();
    _floorNumberController.dispose();
    _shareFactorController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _refreshKey++;
      _future = ref.read(flatServiceProvider).listByBuilding(widget.buildingId);
    });
  }

  Future<void> _handleCreate() async {
    setState(() => _createError = null);
    try {
      await ref.read(flatServiceProvider).create(
            CreateFlatDto(
              buildingId: widget.buildingId,
              flatNumber: _flatNumberController.text,
              floorNumber: _floorNumberController.text.isEmpty ? null : int.tryParse(_floorNumberController.text),
              shareFactor: double.tryParse(_shareFactorController.text) ?? 1,
            ),
          );
      _flatNumberController.clear();
      _floorNumberController.clear();
      _shareFactorController.text = '1';
      _reload();
    } on ApiException catch (e) {
      setState(() => _createError = e.message);
    } catch (_) {
      setState(() => _createError = 'Daire oluşturulamadı.');
    }
  }

  Future<void> _handleJoin(String flatId) async {
    try {
      await ref.read(flatServiceProvider).requestToJoin(flatId);
      setState(() => _expandedFlatId = flatId);
      _reload();
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('Katılım isteği gönderilemedi.');
    }
  }

  void _startEdit(FlatDto flat) {
    setState(() {
      _editingFlatId = flat.id;
      _editError = null;
      _editFlatNumberController.text = flat.flatNumber;
      _editFloorNumberController.text = flat.floorNumber?.toString() ?? '';
      _editShareFactorController.text = flat.shareFactor.toString();
    });
  }

  Future<void> _handleSaveEdit() async {
    final id = _editingFlatId;
    if (id == null) return;
    setState(() => _editError = null);
    try {
      await ref.read(flatServiceProvider).update(
            id,
            UpdateFlatDto(
              flatNumber: _editFlatNumberController.text,
              floorNumber: _editFloorNumberController.text.isEmpty ? null : int.tryParse(_editFloorNumberController.text),
              shareFactor: double.tryParse(_editShareFactorController.text) ?? 1,
            ),
          );
      setState(() => _editingFlatId = null);
      _reload();
    } on ApiException catch (e) {
      setState(() => _editError = e.message);
    } catch (_) {
      setState(() => _editError = 'Daire güncellenemedi.');
    }
  }

  Future<void> _handleDelete(FlatDto flat) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text('"${flat.flatNumber}" numaralı daireyi silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Sil')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(flatServiceProvider).delete(flat.id);
      _reload();
    } on ApiException catch (e) {
      _showAlert(e.message);
    } catch (_) {
      _showAlert('Daire silinemedi.');
    }
  }

  Future<void> _handleCreateInvite(String flatId) async {
    setState(() => _inviteErrorsByFlatId[flatId] = '');
    try {
      final invitation = await ref.read(residentInvitationServiceProvider).create(flatId);
      setState(() => _inviteLinksByFlatId[flatId] = invitation.code);
    } on ApiException catch (e) {
      setState(() => _inviteErrorsByFlatId[flatId] = e.message);
    } catch (_) {
      setState(() => _inviteErrorsByFlatId[flatId] = 'Davet oluşturulamadı.');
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
    return KatKatPage(
      child: KatKatStack(
        children: [
          const KatKatPageHeader(title: 'Daireler'),
          KatKatCard(
            child: KatKatStack(
              children: [
                const Text('Yeni Daire Ekle', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                if (_createError != null) KatKatErrorBanner(message: _createError!),
                KatKatRow(
                  children: [
                    SizedBox(width: 120, child: KatKatInput(controller: _flatNumberController, label: 'Daire No')),
                    SizedBox(width: 100, child: KatKatInput(controller: _floorNumberController, label: 'Kat', keyboardType: TextInputType.number)),
                    SizedBox(
                      width: 120,
                      child: KatKatInput(
                        controller: _shareFactorController,
                        label: 'Arsa Payı',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    KatKatButton(label: 'Ekle', onPressed: _handleCreate),
                  ],
                ),
              ],
            ),
          ),
          FutureBuilder<List<FlatDto>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: KatKatSpinner());
              }
              if (snapshot.hasError) {
                final message = snapshot.error is ApiException ? (snapshot.error as ApiException).message : 'Daireler yüklenemedi.';
                return KatKatErrorBanner(message: message);
              }
              final flats = snapshot.data ?? [];
              if (flats.isEmpty) {
                return const KatKatEmptyState(message: 'Bu blokta henüz daire yok.');
              }
              return KatKatStack(
                children: [for (final flat in flats) _buildFlatCard(flat)],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFlatCard(FlatDto flat) {
    final isEditing = _editingFlatId == flat.id;
    final isExpanded = _expandedFlatId == flat.id;
    final inviteLink = _inviteLinksByFlatId[flat.id];
    final inviteError = _inviteErrorsByFlatId[flat.id];

    return KatKatCard(
      child: KatKatStack(
        children: [
          if (isEditing) ...[
            if (_editError != null) KatKatErrorBanner(message: _editError!),
            KatKatRow(
              children: [
                SizedBox(width: 120, child: KatKatInput(controller: _editFlatNumberController, label: 'Daire No')),
                SizedBox(width: 100, child: KatKatInput(controller: _editFloorNumberController, label: 'Kat', keyboardType: TextInputType.number)),
                SizedBox(
                  width: 120,
                  child: KatKatInput(
                    controller: _editShareFactorController,
                    label: 'Arsa Payı',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            KatKatRow(
              children: [
                KatKatButton(label: 'Kaydet', onPressed: _handleSaveEdit),
                KatKatButton(label: 'Vazgeç', variant: KatKatButtonVariant.secondary, onPressed: () => setState(() => _editingFlatId = null)),
              ],
            ),
          ] else
            KatKatPageHeader(
              title: 'Daire ${flat.flatNumber}${flat.floorNumber != null ? ' — Kat ${flat.floorNumber}' : ''}',
              actions: [
                KatKatButton(label: 'Sakin Davet Et', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.secondary, onPressed: () => _handleCreateInvite(flat.id)),
                KatKatButton(label: 'Bu Daireye Katıl', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.secondary, onPressed: () => _handleJoin(flat.id)),
                KatKatButton(
                  label: isExpanded ? 'Gizle' : 'Sakinleri Gör',
                  size: KatKatButtonSize.sm,
                  variant: KatKatButtonVariant.secondary,
                  onPressed: () => setState(() => _expandedFlatId = isExpanded ? null : flat.id),
                ),
                KatKatButton(label: 'Düzenle', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.secondary, onPressed: () => _startEdit(flat)),
                KatKatButton(label: 'Sil', size: KatKatButtonSize.sm, variant: KatKatButtonVariant.danger, onPressed: () => _handleDelete(flat)),
              ],
            ),
          if (inviteError != null && inviteError.isNotEmpty) KatKatErrorBanner(message: inviteError),
          if (inviteLink != null)
            KatKatRow(
              children: [
                Text(inviteLink, style: const TextStyle(fontWeight: FontWeight.w600)),
                KatKatButton(
                  label: 'Kopyala',
                  size: KatKatButtonSize.sm,
                  variant: KatKatButtonVariant.secondary,
                  onPressed: () => Clipboard.setData(ClipboardData(text: inviteLink)),
                ),
              ],
            ),
          if (isExpanded) _FlatMembersSection(flatId: flat.id, refreshKey: _refreshKey),
        ],
      ),
    );
  }
}

class _FlatMembersSection extends ConsumerStatefulWidget {
  final String flatId;
  final int refreshKey;

  const _FlatMembersSection({required this.flatId, required this.refreshKey});

  @override
  ConsumerState<_FlatMembersSection> createState() => _FlatMembersSectionState();
}

class _FlatMembersSectionState extends ConsumerState<_FlatMembersSection> {
  Future<List<FlatMemberDto>>? _future;
  String? _actionError;
  String? _editingMemberId;
  final _userNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _residentInfoError;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(covariant _FlatMembersSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshKey != widget.refreshKey) _reload();
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _future = ref.read(flatServiceProvider).listMembersByFlat(widget.flatId);
    });
  }

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() => _actionError = null);
    try {
      await action();
      _reload();
    } on ApiException catch (e) {
      setState(() => _actionError = e.message);
    } catch (_) {
      setState(() => _actionError = 'İşlem başarısız.');
    }
  }

  Future<void> _handleRemove(FlatMemberDto member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text('"${member.userName}" adlı sakini bu daireden çıkarmak istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Çıkar')),
        ],
      ),
    );
    if (confirmed != true) return;
    await _runAction(() => ref.read(flatServiceProvider).removeMember(member.id));
  }

  Future<void> _startEditResidentInfo(String memberId) async {
    setState(() => _residentInfoError = null);
    try {
      final info = await ref.read(flatServiceProvider).getResidentInfo(memberId);
      setState(() {
        _userNameController.text = info.userName;
        _emailController.text = info.email;
        _phoneController.text = info.phoneNumber;
        _editingMemberId = memberId;
      });
    } on ApiException catch (e) {
      setState(() => _actionError = e.message);
    } catch (_) {
      setState(() => _actionError = 'Sakin bilgisi alınamadı.');
    }
  }

  Future<void> _handleSaveResidentInfo() async {
    final id = _editingMemberId;
    if (id == null) return;
    setState(() => _residentInfoError = null);
    try {
      await ref.read(flatServiceProvider).updateResidentInfo(
            id,
            UpdateResidentInfoDto(userName: _userNameController.text, email: _emailController.text, phoneNumber: _phoneController.text),
          );
      setState(() => _editingMemberId = null);
      _reload();
    } on ApiException catch (e) {
      setState(() => _residentInfoError = e.message);
    } catch (_) {
      setState(() => _residentInfoError = 'Sakin bilgisi güncellenemedi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FlatMemberDto>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: KatKatSpinner());
        }
        if (snapshot.hasError) {
          final message = snapshot.error is ApiException ? (snapshot.error as ApiException).message : 'Sakinler yüklenemedi.';
          return KatKatErrorBanner(message: message);
        }
        final members = snapshot.data ?? [];
        if (members.isEmpty) {
          return const KatKatEmptyState(message: 'Bu dairede henüz sakin yok.');
        }
        return KatKatStack(
          children: [
            if (_actionError != null) KatKatErrorBanner(message: _actionError!),
            for (final member in members)
              _editingMemberId == member.id
                  ? KatKatStack(
                      children: [
                        if (_residentInfoError != null) KatKatErrorBanner(message: _residentInfoError!),
                        KatKatRow(
                          children: [
                            SizedBox(width: 140, child: KatKatInput(controller: _userNameController, label: 'Kullanıcı Adı')),
                            SizedBox(width: 180, child: KatKatInput(controller: _emailController, label: 'E-posta')),
                            SizedBox(width: 140, child: KatKatInput(controller: _phoneController, label: 'Telefon')),
                          ],
                        ),
                        KatKatRow(
                          children: [
                            KatKatButton(label: 'Kaydet', onPressed: _handleSaveResidentInfo),
                            KatKatButton(label: 'Vazgeç', variant: KatKatButtonVariant.secondary, onPressed: () => setState(() => _editingMemberId = null)),
                          ],
                        ),
                      ],
                    )
                  : KatKatRow(
                      children: [
                        KatKatBadge(label: member.role.label),
                        Text(member.userName),
                        if (member.role == FlatMemberRole.unverifiedResident)
                          KatKatButton(
                            label: 'Onayla',
                            size: KatKatButtonSize.sm,
                            variant: KatKatButtonVariant.secondary,
                            onPressed: () => _runAction(() => ref.read(flatServiceProvider).approve(member.id)),
                          ),
                        if (member.role == FlatMemberRole.resident)
                          KatKatButton(
                            label: 'Yönetici Yap',
                            size: KatKatButtonSize.sm,
                            variant: KatKatButtonVariant.secondary,
                            onPressed: () => _runAction(() => ref.read(flatServiceProvider).promoteToManager(member.id)),
                          ),
                        KatKatButton(
                          label: 'Bilgilerini Düzenle',
                          size: KatKatButtonSize.sm,
                          variant: KatKatButtonVariant.secondary,
                          onPressed: () => _startEditResidentInfo(member.id),
                        ),
                        KatKatButton(
                          label: 'Çıkar',
                          size: KatKatButtonSize.sm,
                          variant: KatKatButtonVariant.danger,
                          onPressed: () => _handleRemove(member),
                        ),
                      ],
                    ),
          ],
        );
      },
    );
  }
}
