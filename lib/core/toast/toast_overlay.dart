import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/katkat_colors.dart';
import 'toast_state.dart';

/// Renders the current toast queue, stacked at the bottom of the screen - mirrors
/// `ToastContext.tsx`'s `.toast-container`. Mount once, above the app's [Navigator], e.g. via
/// [MaterialApp.builder].
class ToastOverlay extends ConsumerWidget {
  final Widget child;

  const ToastOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toasts = ref.watch(toastProvider);
    final colors = context.colors;

    return Stack(
      children: [
        child,
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: toasts
                  .map((toast) => Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: _ToastCard(toast: toast, colors: colors),
                      ))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }
}

class _ToastCard extends StatelessWidget {
  final ToastMessage toast;
  final KatKatColors colors;

  const _ToastCard({required this.toast, required this.colors});

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (toast.tone) {
      ToastTone.success => (colors.successBg, colors.success),
      ToastTone.danger => (colors.dangerBg, colors.danger),
      ToastTone.normal => (colors.surface, colors.text),
    };

    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.border),
        ),
        child: Text(toast.message, style: TextStyle(color: foreground)),
      ),
    );
  }
}
