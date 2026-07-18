import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../active_complex/active_complex_state.dart';
import '../auth/auth_state.dart';
import '../permissions/permission_state.dart';
import '../theme/katkat_colors.dart';
import '../theme/theme_state.dart';
import '../widgets/katkat_badge.dart';
import '../widgets/katkat_button.dart';
import 'nav_items.dart';

/// The authenticated app's navigation chrome - mirrors `AppLayout.tsx`: the same nav list for
/// every role (filtered per item by permission/admin-only), a header showing the caller's site
/// (or a "no site yet" notice for a Manager who hasn't created one), the caller's username, a
/// light/dark toggle, and logout. A [Drawer] is the natural mobile stand-in for the web app's
/// always-visible sidebar.
class AppShell extends ConsumerWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final grantedPolicies = ref.watch(grantedPoliciesProvider).valueOrNull ?? const {};
    final activeComplex = ref.watch(activeComplexProvider).valueOrNull ?? ActiveComplex.none;
    final themeMode = ref.watch(themeModeProvider);
    final colors = context.colors;

    final isAdmin = authState.user?.isAdmin ?? false;
    final visibleItems = kNavItems.where((item) {
      if (item.adminOnly) return isAdmin;
      if (item.permission != null) return grantedPolicies[item.permission] == true;
      return true;
    }).toList();

    final currentPath = GoRouterState.of(context).uri.path;
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system && MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KatKat'),
        actions: [
          if (activeComplex.id != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
              child: KatKatBadge(label: 'Site: ${activeComplex.name ?? activeComplex.id}'),
            )
          else if (!isAdmin)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 12),
              child: KatKatBadge(label: 'Henüz bir site oluşturulmadı'),
            ),
          IconButton(
            tooltip: isDark ? 'Açık Tema' : 'Koyu Tema',
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => ref.read(themeModeProvider.notifier).toggleTheme(),
          ),
          IconButton(
            tooltip: 'Çıkış Yap',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authStateProvider.notifier).logout(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: colors.surface),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('KatKat', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: colors.accent)),
                    const SizedBox(height: 4),
                    if (authState.user != null) Text(authState.user!.userName, style: TextStyle(color: colors.textMuted)),
                  ],
                ),
              ),
              for (final item in visibleItems)
                ListTile(
                  title: Text(item.label),
                  selected: currentPath == item.path,
                  selectedTileColor: colors.accentBg,
                  selectedColor: colors.accent,
                  onTap: () {
                    Navigator.of(context).pop();
                    context.go(item.path);
                  },
                ),
            ],
          ),
        ),
      ),
      body: SafeArea(child: child),
    );
  }
}

/// Standalone secondary action row (theme toggle + logout), for screens that want it inline
/// instead of relying on [AppShell]'s app bar - kept for parity with the web app exposing the
/// same two actions via [KatKatButton] rather than icon buttons, where a screen wants that.
class AppShellHeaderActions extends ConsumerWidget {
  const AppShellHeaderActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system && MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        KatKatButton(
          label: isDark ? 'Açık Tema' : 'Koyu Tema',
          size: KatKatButtonSize.sm,
          variant: KatKatButtonVariant.secondary,
          onPressed: () => ref.read(themeModeProvider.notifier).toggleTheme(),
        ),
        const SizedBox(width: 8),
        KatKatButton(
          label: 'Çıkış Yap',
          size: KatKatButtonSize.sm,
          variant: KatKatButtonVariant.secondary,
          onPressed: () => ref.read(authStateProvider.notifier).logout(),
        ),
      ],
    );
  }
}
