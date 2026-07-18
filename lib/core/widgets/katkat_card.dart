import 'package:flutter/material.dart';

import '../theme/katkat_colors.dart';

/// Mirrors `components/Card.tsx` (`.card`): surface background, bordered, rounded, padded.
class KatKatCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const KatKatCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 3, offset: const Offset(0, 1))],
      ),
      child: child,
    );
  }
}
