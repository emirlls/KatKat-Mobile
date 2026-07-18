import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/permissions/permission_state.dart';
import '../../../core/permissions/permissions.dart';
import '../../../core/widgets/widgets.dart';

class _Shortcut {
  final String to;
  final String title;
  final String description;
  final String? permission;

  const _Shortcut({required this.to, required this.title, required this.description, this.permission});
}

const _shortcuts = [
  _Shortcut(
    to: '/leaderboard',
    title: 'Liderlik Tablosu',
    description: 'KatKat Score sıralamalarını ve yakın çevre haritasını gör.',
  ),
  _Shortcut(
    to: '/complexes',
    title: 'Sitem',
    description: 'Site bilgilerini düzenle, aboneliği uzat.',
    permission: Permissions.complexesUpdate,
  ),
  _Shortcut(to: '/expenses', title: 'Giderler', description: 'Ortak giderleri ve daire paylarını takip et.'),
  _Shortcut(to: '/issues', title: 'Arızalar', description: 'Arıza bildir, işleme al, çözüldü olarak işaretle.'),
  _Shortcut(
    to: '/p2p-requests',
    title: 'Komşu Talepleri',
    description: 'Anlık yardımlaşma taleplerini gör ve karşıla.',
  ),
  _Shortcut(to: '/reservations', title: 'Rezervasyonlar', description: 'Otopark ve ortak alan rezervasyonu yap.'),
  _Shortcut(to: '/sos', title: 'SOS', description: 'Kriz anında durum bildir ve kat matrisini izle.'),
];

/// Mirrors `DashboardPage.tsx`.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).user;
    final grantedPolicies = ref.watch(grantedPoliciesProvider).valueOrNull ?? const {};
    final isAdmin = user?.isAdmin ?? false;

    final shortcuts = _shortcuts.where((s) => s.permission == null || grantedPolicies[s.permission] == true).toList();

    return KatKatPage(
      child: KatKatStack(
        children: [
          KatKatPageHeader(title: 'Hoş geldin, ${user?.userName ?? ''}'),
          if (isAdmin)
            KatKatCard(
              child: Wrap(
                children: [
                  const Text('Yönetici hesabı oluşturmak için '),
                  GestureDetector(
                    onTap: () => context.go('/admin/managers'),
                    child: const Text('Yöneticiler', style: TextStyle(decoration: TextDecoration.underline)),
                  ),
                  const Text(' sayfasına git.'),
                ],
              ),
            ),
          for (final shortcut in shortcuts)
            KatKatCard(
              child: InkWell(
                onTap: () => context.go(shortcut.to),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(shortcut.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(shortcut.description),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
