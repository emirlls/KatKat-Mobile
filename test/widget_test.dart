import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:katkat_mobile/app.dart';
import 'package:katkat_mobile/core/theme/theme_state.dart';

void main() {
  testWidgets('KatKat app boots to the login screen when signed out', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const KatKatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Giriş Yap'), findsOneWidget);
  });
}
