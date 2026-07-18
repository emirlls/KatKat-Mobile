import 'package:flutter/material.dart';

import '../theme/katkat_colors.dart';

/// Mirrors `components/ErrorBanner.tsx` (`.error-banner`).
class KatKatErrorBanner extends StatelessWidget {
  final String message;

  const KatKatErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: colors.dangerBg, borderRadius: BorderRadius.circular(8)),
      child: Text(message, style: TextStyle(color: colors.danger, fontSize: 14)),
    );
  }
}
