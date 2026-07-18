import 'package:flutter/material.dart';

import '../theme/katkat_colors.dart';

/// Mirrors `components/EmptyState.tsx` (`.empty-state`): centered, muted placeholder text.
class KatKatEmptyState extends StatelessWidget {
  final String message;

  const KatKatEmptyState({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      child: Center(
        child: Text(message, textAlign: TextAlign.center, style: TextStyle(color: context.colors.textMuted)),
      ),
    );
  }
}
