import 'package:flutter/material.dart';

import '../theme/katkat_colors.dart';

enum KatKatBadgeTone { normal, success, danger }

/// Mirrors `components/Badge.tsx` (`.badge`): a small pill, colored by tone.
class KatKatBadge extends StatelessWidget {
  final String label;
  final KatKatBadgeTone tone;

  const KatKatBadge({super.key, required this.label, this.tone = KatKatBadgeTone.normal});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (tone) {
      KatKatBadgeTone.success => (colors.successBg, colors.success),
      KatKatBadgeTone.danger => (colors.dangerBg, colors.danger),
      KatKatBadgeTone.normal => (colors.accentBg, colors.accent),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(color: foreground, fontSize: 12, fontWeight: FontWeight.w500)),
    );
  }
}
