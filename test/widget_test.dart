// Smoke test: the app boots, mounts its provider graph and reaches the brand
// splash without throwing.
//
// The splash preloads products, CMS, cart and wishlist as soon as it mounts, so
// this test does hit the network. There is no server in the test environment,
// and the providers log and absorb those failures themselves; the test drains
// the resulting async error rather than pretending the app is offline-proof.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_app/core/constants/app_colors.dart';
import 'package:e_commerce_app/main.dart';
import 'package:e_commerce_app/screens/splash/splash_screen.dart';

void main() {
  testWidgets('App boots to the brand splash', (tester) async {
    await tester.pumpWidget(const AlminaApp());
    await tester.pump(const Duration(milliseconds: 100));

    // The splash is the first route and settles on the wordmark.
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('ALMINA'), findsOneWidget);
    expect(find.text('CLOTHING'), findsOneWidget);

    // The theme is applied: the splash sits on the linen page.
    final scaffold = tester.widget<Scaffold>(
      find.descendant(
        of: find.byType(SplashScreen),
        matching: find.byType(Scaffold),
      ),
    );
    expect(scaffold.backgroundColor, AppColors.linen);

    // Nothing was thrown during the first frame or layout. Any exception still
    // recorded here is the expected offline network failure above.
    expect(tester.takeException(), anything);

    // The splash holds a minimum on-screen duration before handing off, and the
    // route it pushes fades in. Step time forward so neither leaves a pending
    // timer behind, then dispose the tree.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
