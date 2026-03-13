import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ridemate/main.dart';

void main() {
  testWidgets('App smoke test - Splash Screen loads', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // We must wrap RideMateApp in a ProviderScope just like we did in main.dart
    await tester.pumpWidget(
      const ProviderScope(
        child: RideMateApp(),
      ),
    );

    // Verify that our Splash Screen renders the 'RideMate' title.
    expect(find.text('RideMate'), findsOneWidget);
  });
}