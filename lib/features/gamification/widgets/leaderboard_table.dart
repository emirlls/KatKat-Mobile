import 'package:flutter/material.dart';

import '../../../core/theme/katkat_colors.dart';
import '../models/leaderboard.dart';

Color _scoreColor(BuildContext context, double score) {
  final colors = context.colors;
  if (score >= 75) return colors.success;
  if (score >= 50) return const Color(0xFFEAB308);
  return colors.danger;
}

/// Mirrors `LeaderboardTable.tsx`: a ranked list of Complexes, with a Mesafe (distance) column
/// shown only when entries carry one (the nearby-radius view).
class LeaderboardTableWidget extends StatelessWidget {
  final List<LeaderboardDto> entries;

  const LeaderboardTableWidget({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Text('Bu grupta henüz puanlanmış site yok.');
    }
    final colors = context.colors;
    final showDistance = entries.first.distanceKm != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in entries)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.border))),
            child: Row(
              children: [
                SizedBox(width: 28, child: Text('${entry.rank}', style: TextStyle(color: colors.textMuted))),
                Expanded(
                  flex: 3,
                  child: Text(entry.complexName, style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  flex: 3,
                  child: Text('${entry.district.name} / ${entry.neighborhood.name}', style: TextStyle(color: colors.textMuted)),
                ),
                if (showDistance)
                  SizedBox(width: 70, child: Text('${entry.distanceKm!.toStringAsFixed(1)} km')),
                SizedBox(
                  width: 56,
                  child: Text(
                    entry.score.toStringAsFixed(1),
                    textAlign: TextAlign.end,
                    style: TextStyle(fontWeight: FontWeight.w700, color: _scoreColor(context, entry.score)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
