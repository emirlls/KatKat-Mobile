import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/theme/katkat_colors.dart';
import '../../../core/widgets/widgets.dart';

/// Mirrors `LoginPage.tsx`: username/password form inside a centered auth card. Keeping an
/// already-authenticated caller off this page is handled centrally by the go_router redirect,
/// not here, to avoid a duplicate/racing redirect.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _userNameController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _userNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    setState(() {
      _error = null;
      _isSubmitting = true;
    });
    try {
      await ref.read(authStateProvider.notifier).login(_userNameController.text, _passwordController.text);
      if (mounted) context.go('/');
    } on AuthException {
      setState(() => _error = 'Kullanıcı adı veya parola hatalı.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'KatKat',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: colors.textHeading),
                  ),
                  const SizedBox(height: 16),
                  if (_error != null) ...[
                    KatKatErrorBanner(message: _error!),
                    const SizedBox(height: 12),
                  ],
                  KatKatInput(
                    label: 'Kullanıcı Adı',
                    controller: _userNameController,
                    enabled: !_isSubmitting,
                  ),
                  const SizedBox(height: 12),
                  KatKatInput(
                    label: 'Parola',
                    controller: _passwordController,
                    isPassword: true,
                    enabled: !_isSubmitting,
                  ),
                  const SizedBox(height: 16),
                  KatKatButton(
                    label: _isSubmitting ? 'Giriş yapılıyor…' : 'Giriş Yap',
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
