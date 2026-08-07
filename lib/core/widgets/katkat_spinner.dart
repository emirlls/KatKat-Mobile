import 'package:flutter/material.dart';

import '../theme/katkat_colors.dart';

/// Mirrors `components/Spinner.tsx` (`.spinner`): a small accent-colored ring.
class KatKatSpinner extends StatelessWidget {
  const KatKatSpinner({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(strokeWidth: 2, color: context.colors.accent),
    );
  }
}
