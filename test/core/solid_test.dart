import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math_64.dart';

import 'package:flipside/core/solid/hull.dart';
import 'package:flipside/core/solid/solid.dart';

void main() {
  /// Every side has to look away from the middle, or it is not drawn.
  void looksOutward(Solid solid) {
    final all = [for (final face in solid.faces) ...face.points];
    final middle = all.fold(Vector3.zero(), (a, b) => a + b)
      ..scale(1 / all.length);
    for (final face in solid.faces) {
      final [a, b, c, ...] = face.points;
      final normal = (b - a).cross(c - b);
      expect(normal.dot(a - middle), greaterThan(0));
    }
  }

  test('a box, a cylinder and a tray look outward', () {
    const color = Color(0xFF000000);
    looksOutward(Solid.box(10, 20, 30, side: color));
    looksOutward(Solid.cylinder(10, 4, side: color, taper: .8));
    looksOutward(Solid.prism(Solid.roundedRect(100, 208, 13), 9, side: color));
  });

  test('the outline leaves out points inside', () {
    final hull = convexHull(const [
      Offset.zero,
      Offset(10, 0),
      Offset(5, 5),
      Offset(10, 10),
      Offset(0, 10),
    ]);
    expect(hull, hasLength(4));
    expect(hull, isNot(contains(const Offset(5, 5))));
  });
}
