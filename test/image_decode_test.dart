// Decode budgets:
//   * a photograph is decoded at the size it is drawn, never at the size it
//     was uploaded
//   * an image that fills its frame measures no wider than the content column,
//     however large the window grows
//
// Run with: flutter test test/image_decode_test.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e_commerce_app/widgets/common/arch_image.dart';

void main() {
  /// Pumps [image] in a window of [width] logical pixels at [dpr] and returns
  /// the decode budget the image widget was handed.
  Future<int?> decodeWidthFor(
    WidgetTester tester, {
    required ArchImage image,
    double width = 412,
    double dpr = 3,
  }) async {
    tester.view.physicalSize = Size(width * dpr, 915 * dpr);
    tester.view.devicePixelRatio = dpr;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Center(child: image)),
      ),
    );
    // A single frame: the budget is decided during build, and the placeholder
    // keeps a ticker running, so nothing here waits for animation to settle.
    await tester.pump();

    return tester
        .widget<CachedNetworkImage>(find.byType(CachedNetworkImage))
        .memCacheWidth;
  }

  testWidgets('a tile decodes at its own width, not at the source size', (
    tester,
  ) async {
    final budget = await decodeWidthFor(
      tester,
      image: const ArchImage(
        imageUrl: 'https://example.com/dept.jpg',
        width: 156,
        height: 150,
      ),
    );

    // 156 logical pixels at 3x — a fraction of a 1600px upload.
    expect(budget, 468);
  });

  testWidgets('a filling image decodes at a screenful', (tester) async {
    final budget = await decodeWidthFor(
      tester,
      image: const ArchImage(imageUrl: 'https://example.com/hero.jpg'),
    );

    expect(budget, 412 * 3);
  });

  testWidgets('a filling image never measures wider than the content column', (
    tester,
  ) async {
    final budget = await decodeWidthFor(
      tester,
      width: 2000,
      dpr: 1,
      image: const ArchImage(imageUrl: 'https://example.com/hero.jpg'),
    );

    // The window is 2000 wide but the window builder caps every page at 720,
    // so nothing ever needs more than that to be drawn.
    expect(budget, 720);
  });

  testWidgets('an explicitly infinite width falls back to the same budget', (
    tester,
  ) async {
    // The auth screens say `width: double.infinity` to mean "fill the page".
    // It must be read as a filling image, not handed to the decoder.
    final budget = await decodeWidthFor(
      tester,
      image: const ArchImage(
        imageUrl: 'https://example.com/hero.jpg',
        width: double.infinity,
      ),
    );

    expect(budget, 412 * 3);
    expect(tester.takeException(), isNull);
  });
}
