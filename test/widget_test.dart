import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shopthoitrang/features/auth/presentation/providers/auth_provider.dart';
import 'package:shopthoitrang/main.dart';

void main() {
  testWidgets('App starts on splash screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const MyApp(),
      ),
    );

    expect(find.text('Shop Thời Trang'), findsOneWidget);

    // Let the splash timer finish so no pending timers remain
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });
}
