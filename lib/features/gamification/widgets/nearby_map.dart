import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/katkat_colors.dart';
import '../models/leaderboard.dart';

class SelfComplex {
  final String id;
  final String name;
  final double latitude;
  final double longitude;

  const SelfComplex({required this.id, required this.name, required this.latitude, required this.longitude});
}

Color _scoreColor(double score) {
  if (score >= 75) return const Color(0xFF16A34A);
  if (score >= 50) return const Color(0xFFEAB308);
  return const Color(0xFFDC2626);
}

/// Mirrors `NearbyMap.tsx`: an OpenStreetMap view centered on [center], with a circular marker
/// per leaderboard entry colored by score, and a distinct blue marker for the caller's own site
/// even if it's absent from `entries` (not yet scored).
class NearbyMapWidget extends StatelessWidget {
  final LatLng center;
  final List<LeaderboardDto> entries;
  final SelfComplex? selfComplex;

  const NearbyMapWidget({super.key, required this.center, required this.entries, this.selfComplex});

  void _showDetails(BuildContext context, {required String name, required double score, double? distanceKm, required bool isSelf}) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$name${isSelf ? ' (sizin siteniz)' : ''}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Puan: ${score.toStringAsFixed(1)}'),
            if (distanceKm != null) Text('${distanceKm.toStringAsFixed(1)} km uzaklıkta'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selfShownInEntries = selfComplex != null && entries.any((e) => e.complexId == selfComplex!.id);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 400,
        child: FlutterMap(
          options: MapOptions(initialCenter: center, initialZoom: 13),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.katkat.katkat_mobile',
            ),
            MarkerLayer(
              markers: [
                if (selfComplex != null && !selfShownInEntries)
                  Marker(
                    point: LatLng(selfComplex!.latitude, selfComplex!.longitude),
                    width: 26,
                    height: 26,
                    child: GestureDetector(
                      onTap: () => _showDetails(context, name: selfComplex!.name, score: 0, isSelf: true),
                      child: _Dot(color: const Color(0xFF2563EB), border: 3),
                    ),
                  ),
                for (final entry in entries)
                  Marker(
                    point: LatLng(entry.latitude, entry.longitude),
                    width: entry.complexId == selfComplex?.id ? 26 : 22,
                    height: entry.complexId == selfComplex?.id ? 26 : 22,
                    child: GestureDetector(
                      onTap: () => _showDetails(
                        context,
                        name: entry.complexName,
                        score: entry.score,
                        distanceKm: entry.distanceKm,
                        isSelf: entry.complexId == selfComplex?.id,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              border: Border.all(color: colors.border),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              entry.score.toStringAsFixed(0),
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: colors.text),
                            ),
                          ),
                          _Dot(
                            color: _scoreColor(entry.score),
                            border: entry.complexId == selfComplex?.id ? 3 : 1,
                            borderColor: entry.complexId == selfComplex?.id ? const Color(0xFF2563EB) : null,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  final double border;
  final Color? borderColor;

  const _Dot({required this.color, required this.border, this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.8),
        shape: BoxShape.circle,
        border: Border.all(color: borderColor ?? color, width: border),
      ),
    );
  }
}
