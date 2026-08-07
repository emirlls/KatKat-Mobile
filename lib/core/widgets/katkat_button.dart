import 'package:flutter/material.dart';

import '../theme/katkat_colors.dart';

enum KatKatButtonVariant { primary, secondary, danger }

enum KatKatButtonSize { md, sm }

/// Mirrors `components/Button.tsx`'s three variants/two sizes exactly.
class KatKatButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final KatKatButtonVariant variant;
  final KatKatButtonSize size;
  final Widget? icon;

  const KatKatButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = KatKatButtonVariant.primary,
    this.size = KatKatButtonSize.md,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final padding = size == KatKatButtonSize.sm
        ? const EdgeInsets.symmetric(horizontal: 10, vertical: 4)
        : const EdgeInsets.symmetric(horizontal: 14, vertical: 8);
    final fontSize = size == KatKatButtonSize.sm ? 13.0 : 14.0;

    final (background, foreground, side) = switch (variant) {
      KatKatButtonVariant.primary => (colors.accent, Colors.white, BorderSide.none),
      KatKatButtonVariant.secondary => (colors.surface, colors.text, BorderSide(color: colors.border)),
      KatKatButtonVariant.danger => (colors.dangerBg, colors.danger, BorderSide.none),
    };

    final child = icon == null
        ? Text(label, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [icon!, const SizedBox(width: 6), Text(label, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500))],
          );

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: background.withValues(alpha: 0.5),
        disabledForegroundColor: foreground.withValues(alpha: 0.5),
        side: side,
        padding: padding,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: child,
    );
  }
}
