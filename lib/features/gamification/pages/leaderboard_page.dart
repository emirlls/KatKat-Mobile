import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/active_complex/active_complex_state.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/widgets.dart';
import '../../management/services/complex_service.dart';
import '../models/leaderboard.dart';
import '../services/leaderboard_service.dart';
import '../widgets/leaderboard_table.dart';
import '../widgets/nearby_map.dart';

enum _LeaderboardTab { overall, district, neighborhood, nearby }

const _tabs = [
  (_LeaderboardTab.overall, 'Şehrim'),
  (_LeaderboardTab.district, 'İlçe Bazlı'),
  (_LeaderboardTab.neighborhood, 'Mahalle Bazlı'),
  (_LeaderboardTab.nearby, 'Yakınımdakiler (Harita)'),
];

const _defaultCenter = LatLng(41.0082, 28.9784);
const _defaultRadiusKm = 5.0;
const _radiusDebounce = Duration(milliseconds: 400);

/// Mirrors `LeaderboardPage.tsx`: 4 tabs (city-scoped overall, district, neighborhood, and a
/// nearby-radius map), plus a manual "Şimdi Hesapla" recalculation trigger.
class LeaderboardPage extends ConsumerStatefulWidget {
  const LeaderboardPage({super.key});

  @override
  ConsumerState<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends ConsumerState<LeaderboardPage> {
  _LeaderboardTab _tab = _LeaderboardTab.overall;
  bool _isRecalculating = false;
  String? _recalcError;
  String? _recalcMessage;
  int _recalcKey = 0;

  Future<void> _handleRecalculate() async {
    setState(() {
      _isRecalculating = true;
      _recalcError = null;
      _recalcMessage = null;
    });
    try {
      await ref.read(complexServiceProvider).recalculateScores();
      setState(() {
        _recalcMessage = 'Puanlar yeniden hesaplandı.';
        _recalcKey++;
      });
    } on ApiException catch (e) {
      setState(() => _recalcError = e.message);
    } catch (_) {
      setState(() => _recalcError = 'Puanlar hesaplanamadı.');
    } finally {
      if (mounted) setState(() => _isRecalculating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return KatKatPage(
      child: KatKatStack(
        children: [
          KatKatPageHeader(
            title: 'KatKat Score Liderlik Tablosu',
            actions: [
              KatKatButton(
                label: _isRecalculating ? 'Hesaplanıyor…' : 'Şimdi Hesapla',
                size: KatKatButtonSize.sm,
                variant: KatKatButtonVariant.secondary,
                onPressed: _isRecalculating ? null : _handleRecalculate,
              ),
            ],
          ),
          if (_recalcError != null) KatKatErrorBanner(message: _recalcError!),
          if (_recalcMessage != null) Text(_recalcMessage!),
          KatKatRow(
            children: [
              for (final (tab, label) in _tabs)
                KatKatButton(
                  label: label,
                  size: KatKatButtonSize.sm,
                  variant: _tab == tab ? KatKatButtonVariant.primary : KatKatButtonVariant.secondary,
                  onPressed: () => setState(() => _tab = tab),
                ),
            ],
          ),
          KatKatCard(
            key: ValueKey(_recalcKey),
            child: switch (_tab) {
              _LeaderboardTab.overall => const _OverallTab(),
              _LeaderboardTab.district => const _DistrictTab(),
              _LeaderboardTab.neighborhood => const _NeighborhoodTab(),
              _LeaderboardTab.nearby => const _NearbyTab(),
            },
          ),
        ],
      ),
    );
  }
}

class _OverallTab extends ConsumerWidget {
  const _OverallTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeComplexAsync = ref.watch(activeComplexProvider);
    return activeComplexAsync.when(
      loading: () => const Center(child: KatKatSpinner()),
      error: (error, stack) => const KatKatEmptyState(message: 'Site bilgisi yüklenemedi.'),
      data: (activeComplex) {
        if (activeComplex.cityId == null) {
          return const KatKatEmptyState(message: 'Bu liderlik tablosunu görebilmek için bir siteniz olmalı.');
        }
        return FutureBuilder<List<LeaderboardDto>>(
          future: ref.read(leaderboardServiceProvider).getLeaderboard(cityId: activeComplex.cityId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
            if (snapshot.hasError) return const KatKatErrorBanner(message: 'Liderlik tablosu yüklenemedi.');
            return LeaderboardTableWidget(entries: snapshot.data ?? []);
          },
        );
      },
    );
  }
}

class _DistrictTab extends ConsumerWidget {
  const _DistrictTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<List<DistrictLeaderboardDto>>(
      future: ref.read(leaderboardServiceProvider).getAllDistrictLeaderboards(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
        if (snapshot.hasError) return const KatKatErrorBanner(message: 'İlçe verileri yüklenemedi.');
        final groups = snapshot.data ?? [];
        if (groups.isEmpty) return const KatKatEmptyState(message: 'Henüz puanlanmış ilçe yok.');
        return KatKatStack(
          children: [
            for (final group in groups)
              KatKatCard(
                child: KatKatStack(
                  children: [
                    Text(group.district.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    LeaderboardTableWidget(entries: group.entries),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NeighborhoodTab extends ConsumerWidget {
  const _NeighborhoodTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<List<NeighborhoodLeaderboardDto>>(
      future: ref.read(leaderboardServiceProvider).getAllNeighborhoodLeaderboards(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
        if (snapshot.hasError) return const KatKatErrorBanner(message: 'Mahalle verileri yüklenemedi.');
        final groups = snapshot.data ?? [];
        if (groups.isEmpty) return const KatKatEmptyState(message: 'Henüz puanlanmış mahalle yok.');
        return KatKatStack(
          children: [
            for (final group in groups)
              KatKatCard(
                child: KatKatStack(
                  children: [
                    Text.rich(
                      TextSpan(children: [
                        TextSpan(text: group.neighborhood.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        TextSpan(text: ' (${group.district.name})'),
                      ]),
                    ),
                    LeaderboardTableWidget(entries: group.entries),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NearbyTab extends ConsumerStatefulWidget {
  const _NearbyTab();

  @override
  ConsumerState<_NearbyTab> createState() => _NearbyTabState();
}

class _NearbyTabState extends ConsumerState<_NearbyTab> {
  double _radiusKm = _defaultRadiusKm;
  double _debouncedRadiusKm = _defaultRadiusKm;
  Timer? _debounceTimer;

  void _onRadiusChanged(double value) {
    setState(() => _radiusKm = value);
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_radiusDebounce, () {
      if (mounted) setState(() => _debouncedRadiusKm = value);
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeComplexAsync = ref.watch(activeComplexProvider);

    return activeComplexAsync.when(
      loading: () => const Center(child: KatKatSpinner()),
      error: (error, stack) => const KatKatEmptyState(message: 'Site bilgisi yüklenemedi.'),
      data: (activeComplex) {
        if (activeComplex.id == null) {
          return _buildBody(context, center: _defaultCenter, selfComplex: null, showNoActiveComplexNotice: true);
        }
        return FutureBuilder(
          future: ref.read(complexServiceProvider).get(activeComplex.id!),
          builder: (context, complexSnapshot) {
            final complex = complexSnapshot.data;
            final center = complex != null ? LatLng(complex.latitude, complex.longitude) : _defaultCenter;
            final selfComplex = complex != null
                ? SelfComplex(id: complex.id, name: complex.name, latitude: complex.latitude, longitude: complex.longitude)
                : null;
            return _buildBody(context, center: center, selfComplex: selfComplex, showNoActiveComplexNotice: false);
          },
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, {required LatLng center, required SelfComplex? selfComplex, required bool showNoActiveComplexNotice}) {
    return KatKatStack(
      children: [
        if (showNoActiveComplexNotice)
          const KatKatErrorBanner(message: 'Aktif bir site seçilmedi - İstanbul merkezli varsayılan konum kullanılıyor.'),
        KatKatStack(
          gap: 4,
          children: [
            Text('Arama Yarıçapı: ${_radiusKm.round()} km'),
            Slider(min: 1, max: 50, divisions: 49, value: _radiusKm, onChanged: _onRadiusChanged),
          ],
        ),
        FutureBuilder<List<LeaderboardDto>>(
          future: ref.read(leaderboardServiceProvider).getNearbyLeaderboard(center.latitude, center.longitude, radiusKm: _debouncedRadiusKm),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
            if (snapshot.hasError) return const KatKatErrorBanner(message: 'Yakın çevre verileri yüklenemedi.');
            final entries = snapshot.data ?? [];
            return KatKatStack(
              children: [
                NearbyMapWidget(center: center, entries: entries, selfComplex: selfComplex),
                LeaderboardTableWidget(entries: entries),
              ],
            );
          },
        ),
      ],
    );
  }
}
