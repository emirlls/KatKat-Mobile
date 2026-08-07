import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/widgets.dart';

/// Mirrors `NotFoundPage.tsx`.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KatKatPage(
        child: KatKatStack(
          children: [
            const KatKatPageHeader(title: 'Sayfa bulunamadı'),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: () => context.go('/'), child: const Text('Panele dön')),
            ),
          ],
        ),
      ),
    );
  }
}
