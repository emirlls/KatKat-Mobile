import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/widgets/widgets.dart';
import '../models/user_preference.dart';
import '../services/user_preference_service.dart';

/// Mirrors `PreferencesPage.tsx`: a single notification toggle.
class PreferencesPage extends ConsumerStatefulWidget {
  const PreferencesPage({super.key});

  @override
  ConsumerState<PreferencesPage> createState() => _PreferencesPageState();
}

class _PreferencesPageState extends ConsumerState<PreferencesPage> {
  Future<UserPreferenceDto>? _future;
  bool _isSaving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() => _future = ref.read(userPreferenceServiceProvider).getMine());
  }

  Future<void> _toggle(UserPreferenceDto preference) async {
    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    try {
      await ref.read(userPreferenceServiceProvider).setMine(!preference.receiveNeighborRequestNotifications);
      _reload();
    } on ApiException catch (e) {
      setState(() => _saveError = e.message);
    } catch (_) {
      setState(() => _saveError = 'Kaydedilemedi.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return KatKatPage(
      child: KatKatStack(
        children: [
          const KatKatPageHeader(title: 'Bildirim Ayarları'),
          KatKatCard(
            child: FutureBuilder<UserPreferenceDto>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: KatKatSpinner());
                if (snapshot.hasError) return const KatKatErrorBanner(message: 'Tercihler yüklenemedi.');
                final preference = snapshot.data;
                if (preference == null) return const SizedBox.shrink();
                return KatKatStack(
                  children: [
                    if (_saveError != null) KatKatErrorBanner(message: _saveError!),
                    Row(
                      children: [
                        Checkbox(
                          value: preference.receiveNeighborRequestNotifications,
                          onChanged: _isSaving ? null : (_) => _toggle(preference),
                        ),
                        const Expanded(child: Text('Komşu yardım taleplerinde bildirim al')),
                        if (_isSaving) const KatKatSpinner(),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
