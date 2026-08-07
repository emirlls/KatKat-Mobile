import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/realtime/global_hub_notifications.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_state.dart';
import 'core/toast/toast_overlay.dart';

/// Root widget - mirrors `App.tsx`'s provider nesting (theme, auth, toast, permissions,
/// active-complex, global hub notifications, routes), collapsed onto Riverpod: most of those are
/// already app-wide providers rather than context providers that need explicit nesting here.
class KatKatApp extends ConsumerWidget {
  const KatKatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'KatKat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) => ToastOverlay(child: GlobalHubNotifications(child: child ?? const SizedBox.shrink())),
    );
  }
}
