import 'package:flutter/material.dart';

import '../theme/katkat_colors.dart';
import 'katkat_button.dart';

/// Mirrors `components/Modal.tsx`: a centered dialog with a title/close header, dismissible by
/// tapping outside.
Future<T?> showKatKatModal<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
}) {
  final colors = context.colors;
  return showDialog<T>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(12)),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: colors.textHeading)),
                    ),
                    KatKatButton(
                      label: 'Kapat',
                      size: KatKatButtonSize.sm,
                      variant: KatKatButtonVariant.secondary,
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Builder(builder: builder),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
