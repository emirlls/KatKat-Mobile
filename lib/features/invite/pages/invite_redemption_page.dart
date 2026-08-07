import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/katkat_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../services/resident_invitation_redemption_service.dart';

/// Mirrors `InviteRedemptionPage.tsx`: a public, unauthenticated registration form for a resident
/// redeeming a manager-issued invite code, followed by an automatic login.
class InviteRedemptionPage extends ConsumerStatefulWidget {
  final String code;

  const InviteRedemptionPage({super.key, required this.code});

  @override
  ConsumerState<InviteRedemptionPage> createState() => _InviteRedemptionPageState();
}

class _InviteRedemptionPageState extends ConsumerState<InviteRedemptionPage> {
  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _userNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _userNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    setState(() {
      _error = null;
      _isSubmitting = true;
    });
    try {
      await ref.read(residentInvitationRedemptionServiceProvider).redeem(
            code: widget.code,
            userName: _userNameController.text,
            name: _nameController.text,
            surname: _surnameController.text,
            email: _emailController.text,
            phoneNumber: _phoneController.text,
            password: _passwordController.text,
          );
      await ref.read(authStateProvider.notifier).login(_userNameController.text, _passwordController.text);
      if (mounted) context.go('/');
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Kayıt tamamlanamadı.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (widget.code.isEmpty) {
      return Scaffold(
        body: Center(
          child: Padding(padding: const EdgeInsets.all(24), child: KatKatErrorBanner(message: 'Geçersiz davet linki.')),
        ),
      );
    }

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: colors.border)),
              child: KatKatStack(
                children: [
                  Text('KatKat', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: colors.textHeading)),
                  Text('Daire Sakini Kaydı', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: colors.textHeading)),
                  if (_error != null) KatKatErrorBanner(message: _error!),
                  KatKatInput(label: 'Ad', controller: _nameController, enabled: !_isSubmitting),
                  KatKatInput(label: 'Soyad', controller: _surnameController, enabled: !_isSubmitting),
                  KatKatInput(label: 'Kullanıcı Adı', controller: _userNameController, enabled: !_isSubmitting),
                  KatKatInput(label: 'E-posta', controller: _emailController, enabled: !_isSubmitting, keyboardType: TextInputType.emailAddress),
                  KatKatInput(label: 'Telefon', controller: _phoneController, enabled: !_isSubmitting, keyboardType: TextInputType.phone),
                  KatKatInput(label: 'Parola', controller: _passwordController, isPassword: true, enabled: !_isSubmitting),
                  KatKatButton(
                    label: _isSubmitting ? 'Kaydediliyor…' : 'Kaydı Tamamla',
                    onPressed: _isSubmitting ? null : _handleSubmit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
