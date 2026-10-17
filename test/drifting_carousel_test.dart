// DriftingCarousel — the home page's Shop by department rail.
//
// Covers the marquee contract: the rail advances on its own at rest, holds
// still under reduced motion, and only starts once its surface has actually
// scrolled into view.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_app/widgets/common/drifting_carousel.dart';
import 'package:e_commerce_app/widgets/common/scroll_visibility.dart';

void main() {
  /// A rail whose loop is 3 * (100 + 8) = 324px, drifting at 60px/s.
  Widget rail() => DriftingCarousel(
    itemCount: 3,
    itemWidth: 100,
    itemGap: 8,
    height: 200,
    speed: 60,
    itemBuilder: (_, _) => const Text('Department'),
  );

  Widget harness(WidgetTester tester, Widget child, {bool reduced = false}) {
    final app = MaterialApp(home: Scaffold(body: child));
    // The reduced-motion flag is read through MediaQuery, the way the OS
    // "remove animations" switch reaches the app. The viewport size rides
    // along too, since the rail measures itself against it.
    return MediaQuery(
      data: MediaQueryData(
        size: tester.view.physicalSize / tester.view.devicePixelRatio,
        devicePixelRatio: tester.view.devicePixelRatio,
        disableAnimations: reduced,
      ),
      child: app,
    );
  }

  ScrollableState railState(WidgetTester tester) =>
      tester.state<ScrollableState>(find.byType(Scrollable).last);

  testWidgets('drifts forward on its own at rest', (tester) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(harness(tester, rail()));
    await tester.pump(); // the first frame; the ticker arms
    await tester.pump(const Duration(seconds: 1)); // clock anchors
    await tester.pump(const Duration(seconds: 1)); // +60px

    final position = railState(tester).position;
    expect(position.pixels, greaterThan(0));
    expect(position.pixels, lessThanOrEqualTo(position.maxScrollExtent));
  });

  testWidgets('holds still when motion is reduced', (tester) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(harness(tester, rail(), reduced: true));
    await tester.pump(const Duration(seconds: 3));

    expect(railState(tester).position.pixels, 0);
  });

  testWidgets('waits for its surface to scroll into view', (tester) async {
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final feed = ValueNotifier<double>(0);
    addTearDown(feed.dispose);

    await tester.pumpWidget(
      harness(
        tester,
        ScrollVisibilityScope(
          pixels: feed,
          child: ListView(children: [const SizedBox(height: 1000), rail()]),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    // Below the fold: the rail never arms.
    expect(railState(tester).position.pixels, 0);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await tester.pump(const Duration(milliseconds: 400));

    // The page reports its new offset; the rail measures itself once and
    // starts drifting.
    feed.value = 600;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(railState(tester).position.pixels, greaterThan(0));
  });
}
