import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:vector_math/vector_math_64.dart';

import 'package:flipside/core/math/ranges.dart';
import 'package:flipside/features/onboarding/data/stories.dart';

/// Where everything is for any position between the pages: 0 is the first page,
/// and 1.5 is halfway from the second to the third. Dragging back and forth
/// plays the flip back and forth.
class Flip {
  const Flip(this.page);

  final double page;

  /// The two pages on both sides of the phone at this moment.
  int get outgoing => page.floor().clamp(0, stories.length - 1);
  int get incoming => (outgoing + 1).clamp(0, stories.length - 1);

  static final Quaternion _front = Quaternion.identity();

  /// Seen from above, with the long side going up to the right.
  static final Quaternion _above =
      Quaternion.axisAngle(Vector3(1, 0, 0), -.95) *
      Quaternion.axisAngle(Vector3(0, 0, 1), -.86);

  static Quaternion _between(Quaternion a, Quaternion b, double t) {
    final dot = a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w;
    final angle = math.acos(dot.abs().clamp(0.0, 1.0));
    if (angle < 1e-6) return b.clone();
    final from = math.sin((1 - t) * angle) / math.sin(angle);
    final to = math.sin(t * angle) / math.sin(angle) * (dot < 0 ? -1 : 1);
    return Quaternion(
      a.x * from + b.x * to,
      a.y * from + b.y * to,
      a.z * from + b.z * to,
      a.w * from + b.w * to,
    )..normalize();
  }

  /// How the side of the phone that belongs to page [index] is turned. The
  /// phone turns half around between two pages, so its other side comes up.
  Matrix4 turn(int index) {
    final view = _between(_front, _above, page.clamp(0.0, 1.0));
    final half = Quaternion.axisAngle(
      Vector3(0, 1, 0),
      -math.pi * (page - index),
    );
    return Matrix4.compose(Vector3.zero(), view * half, Vector3.all(1));
  }

  /// Whether page [index] is on the side that faces the viewer.
  bool faces(int index) => turn(index).entry(2, 2) > 0;

  /// The size of what stands on page [index], from 0 to a little over 1.
  double growth(int index) {
    final distance = page - index;
    if (distance >= 0) return 1 - eased(distance, .02, .34, Curves.easeIn);
    return eased(distance, -.54, 0, _grow);
  }

  static const _grow = Cubic(.3, 1.35, .6, 1);

  /// 0 while the first page fills the screen, 1 once the phone is small.
  double get shrink => eased(page, 0, 1, const Cubic(.7, 0, .3, 1));

  /// 0 while there is no white sheet, 1 once it is up.
  double get sheet => eased(page, .5, 1, Curves.easeOutCubic);

  /// How well the text of page [index] can be read. The first two texts are
  /// never there together, and the second waits until the sheet is up.
  double textOpacity(int index) {
    if (index == 0) return 1 - progress(page, 0, .22);
    if (index == 1 && page < 1) return progress(page, .7, .95);
    return 1 - progress((page - index).abs(), .3, .8);
  }

  /// 1 while the buttons are over the dark background.
  double get darkness =>
      progress(page, .2, .32) * (1 - progress(page, .5, .57));

  Color get background {
    final from = outgoing == 0 ? night : stories[outgoing].background;
    return mixColor(
      from,
      stories[incoming].background,
      eased(page - outgoing, .55, .95, Curves.easeInOut),
    );
  }
}
