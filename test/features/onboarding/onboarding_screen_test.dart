import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flipside/app/flipside_app.dart';
import 'package:flipside/features/onboarding/data/stories.dart';
import 'package:flipside/features/onboarding/logic/flip.dart';

void main() {
  // The letters of the real font are narrower than the ones in tests.
  setUpAll(
    () => (FontLoader(
      'HankenGrotesk',
    )..addFont(rootBundle.load('assets/fonts/HankenGrotesk.ttf'))).load(),
  );

  Future<void> open(WidgetTester tester, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 20, bottom: 20);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const FlipsideApp());
  }

  // The pictures never stop moving, so nothing ever settles.
  Future<void> wait(WidgetTester tester, [int ms = 2500]) async {
    for (var i = 0; i < ms; i += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  for (final size in const [
    Size(440, 956),
    Size(402, 874),
    Size(375, 667),
    Size(820, 1180),
    Size(1180, 820),
  ]) {
    testWidgets('all pages fit on $size', (tester) async {
      await open(tester, size);
      for (var i = 0; i < stories.length; i++) {
        final title = find.text(stories[i].title);
        expect(title.hitTestable(), findsOneWidget);
        final note = find.textContaining(stories[i].note);
        final dots = find.bySemanticsLabel('Page 1 of 4');
        expect(
          tester.getBottomLeft(note).dy,
          lessThanOrEqualTo(tester.getTopLeft(dots).dy + 14),
        );
        await tester.fling(find.byType(PageView), const Offset(-250, 0), 900);
        await wait(tester);
      }
    });
  }

  testWidgets('the flip follows the finger in both directions', (tester) async {
    await open(tester, const Size(402, 874));
    final page = tester.widget<PageView>(find.byType(PageView)).controller!;
    final finger = await tester.startGesture(const Offset(350, 300));
    await finger.moveBy(const Offset(-40, 0));
    await finger.moveBy(const Offset(-160, 0));
    await tester.pump();
    final there = page.page!;
    expect(there, inInclusiveRange(.3, .6));
    await finger.moveBy(const Offset(100, 0));
    await tester.pump();
    expect(page.page, lessThan(there));
    await finger.up();
    await wait(tester);
    expect(page.page! % 1, closeTo(0, .01));
  });

  testWidgets('a dot leads to its page', (tester) async {
    await open(tester, const Size(402, 874));
    await tester.tap(find.bySemanticsLabel('Page 4 of 4'));
    await wait(tester);
    expect(find.text(stories.last.title).hitTestable(), findsOneWidget);
  });

  testWidgets('nothing moves by itself with reduced motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester, const Size(402, 874));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Page 3 of 4'));
    await tester.pumpAndSettle();
    expect(find.text(stories[2].title).hitTestable(), findsOneWidget);
    expect(const Flip(2).growth(2), closeTo(1, .001));
  });
}
