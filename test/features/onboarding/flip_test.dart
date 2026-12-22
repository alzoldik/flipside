import 'package:flutter_test/flutter_test.dart';

import 'package:flipside/features/onboarding/data/stories.dart';
import 'package:flipside/features/onboarding/logic/flip.dart';

void main() {
  test('every page rests on the side that faces up, fully grown', () {
    for (var i = 0; i < stories.length; i++) {
      final flip = Flip(i.toDouble());
      expect(flip.faces(i), isTrue);
      expect(flip.growth(i), closeTo(1, .001));
      expect(flip.textOpacity(i), 1);
    }
  });

  test('only one side faces the viewer', () {
    for (var page = .05; page < 3; page += .1) {
      final flip = Flip(page);
      expect(flip.faces(flip.outgoing), isNot(flip.faces(flip.incoming)));
    }
  });

  test('the first two texts are never there together', () {
    for (var page = 0.0; page <= 1; page += .02) {
      final flip = Flip(page);
      expect(flip.textOpacity(0) * flip.textOpacity(1), 0);
    }
  });

  test('backgrounds arrive at the color of the page', () {
    for (var i = 1; i < stories.length; i++) {
      final color = Flip(i.toDouble()).background;
      expect(color.toARGB32(), stories[i].background.toARGB32());
    }
  });
}
