import 'dart:math' as math;
import 'dart:ui';

import 'package:vector_math/vector_math_64.dart';

import 'package:flipside/core/solid/prop.dart';
import 'package:flipside/core/solid/solid.dart';
import 'package:flipside/features/onboarding/presentation/worlds/coins.dart';

const _cream = Color(0xFFFFF4DF);
const _red = Color(0xFFFF6B4A);
const _redDark = Color(0xFFD9452B);
const _blue = Color(0xFF4D6BFF);
const _pink = Color(0xFFFF9CC2);

const _jar = Offset(-10, 28);
const _globe = 68.0;
const _beltHeight = 8.0;

/// A coin machine. Payments send their change along the belt and up into it.
List<Prop> jarWorld() => [
  ..._machine(),
  ..._belt(),
  ..._cup(const Offset(-20, -62)),
  ..._bag(const Offset(-24, -28)),
  ...floatingCoin(const Offset(-34, 88), 84, 9, speed: 1.1),
  ...floatingCoin(
    const Offset(-40, -80),
    66,
    7.5,
    color: _pink,
    side: const Color(0xFFD65C8C),
    speed: -1.3,
    phase: 1.4,
  ),
  Prop.ball(
    3.4,
    _blue,
    ground: const Offset(38, 84),
    height: 70,
    place: (time) => moved(0, 0, 4 * math.sin(time * 1.2)),
  ),
  Prop.ball(
    2.6,
    _red,
    ground: const Offset(-44, -20),
    height: 66,
    place: (time) => moved(0, 0, 4 * math.sin(time + 2)),
  ),
];

List<Prop> _machine() {
  final random = math.Random(4);
  const colors = [gold, _red, _blue, _pink, gold, Color(0xFF38C98B)];
  return [
    Prop(
      Solid.cylinder(31, 8, side: _redDark, top: _red),
      ground: _jar,
    ),
    Prop(
      Solid.cylinder(27, 32, side: _red, taper: .86),
      ground: _jar,
      height: 8,
    ),
    // The little door where coins come out.
    Prop(
      Solid.box(4, 15, 15, side: _cream, top: _cream),
      ground: _jar,
      height: 12,
      order: .1,
      place: (_) => moved(25, 0, 0),
    ),
    Prop(
      Solid.cylinder(4, 3, side: _redDark, top: _redDark),
      ground: _jar,
      height: 30,
      order: .11,
      place: (time) =>
          moved(24, 0, 0) *
          turned(Vector3(0, 1, 0), math.pi / 2) *
          turned(Vector3(0, 0, 1), time),
    ),
    // Coins in the globe, in layers from the bottom.
    for (var i = 0; i < 34; i++)
      () {
        final layer = i ~/ 9;
        final reach = [19.0, 25.0, 26.0, 22.0][layer];
        final angle = i * 2.4 + layer;
        final far = reach * math.sqrt(random.nextDouble());
        final spot = Offset.fromDirection(angle, far);
        return Prop.ball(
          5.6,
          colors[random.nextInt(colors.length)],
          ground: _jar,
          height: _globe - 20 + layer * 9.0,
          order: .2 + layer * .02 + (spot.dx - spot.dy) * .0002,
          place: (time) => moved(spot.dx, spot.dy, .7 * math.sin(time * 2 + i)),
        );
      }(),
    Prop.ball(
      32,
      const Color(0xFFE9FFF8),
      opacity: .34,
      ground: _jar,
      height: _globe,
      order: .4,
    ),
    Prop(
      Solid.cylinder(17, 6, side: _redDark, top: _red),
      ground: _jar,
      height: _globe + 28,
      order: .5,
    ),
    Prop.ball(5, gold, ground: _jar, height: _globe + 38, order: .51),
    // A coin drops in from above, again and again.
    Prop(
      Solid.cylinder(7, 2.2, side: goldSide, top: gold),
      ground: _jar,
      height: _globe + 44,
      order: .52,
      place: (time) {
        final t = (time / 2.4) % 1;
        final fall = (t / .55).clamp(0.0, 1.0);
        final size = t < .1 ? t * 10 : (1 - (t - .5) / .06).clamp(.001, 1.0);
        return moved(0, 0, 34 * (1 - fall * fall)) *
              turned(Vector3(0, 0, 1), time * 3) *
              turned(Vector3(1, 0, 0), math.pi / 2)
          ..scaleByVector3(Vector3.all(size));
      },
    ),
  ];
}

/// The belt along the front, with change riding on it.
List<Prop> _belt() {
  const x = 33.0, length = 176.0;
  return [
    Prop(
      Solid.prism(
        Solid.roundedRect(22, length, 11),
        _beltHeight,
        side: const Color(0xFF2D3A55),
        top: const Color(0xFF4A5B80),
        round: true,
      ),
      ground: const Offset(x, 0),
    ),
    for (var i = 0; i < 6; i++)
      Prop(
        Solid.cylinder(
          7.4,
          3,
          side: i % 3 == 1 ? _redDark : goldSide,
          top: i % 3 == 1 ? _red : gold,
        ),
        ground: const Offset(x, 0),
        height: _beltHeight,
        order: .1,
        place: (time) {
          final t = (time * .07 + i / 6) % 1;
          final edge = math.min(t, 1 - t) * 14;
          return moved(0, (t - .5) * (length - 20), 0)
            ..scaleByVector3(Vector3.all(edge.clamp(.001, 1.0)));
        },
      ),
  ];
}

List<Prop> _cup(Offset ground) => [
  Prop(Solid.cylinder(8.5, 8, side: _cream, taper: 1.1), ground: ground),
  Prop(
    Solid.cylinder(10, 7, side: _blue, taper: 1.08),
    ground: ground,
    height: 8,
    order: .01,
  ),
  Prop(
    Solid.cylinder(10.2, 7, side: _cream, taper: 1.06),
    ground: ground,
    height: 15,
    order: .015,
  ),
  Prop(
    Solid.cylinder(12, 3.4, side: _blue, top: _blue, taper: .92),
    ground: ground,
    height: 22,
    order: .02,
  ),
];

List<Prop> _bag(Offset ground) => [
  Prop(
    Solid.box(15, 22, 27, side: _pink, top: const Color(0xFF9E3D68)),
    ground: ground,
  ),
  Prop(
    Solid.prism(
      _arch(5.5, 7.6, 9),
      1.4,
      side: _cream,
      round: true,
      convex: false,
    ),
    ground: ground,
    height: 25,
    order: .02,
    place: (_) =>
        moved(4, 0, 0) *
        turned(Vector3(0, 0, 1), math.pi / 2) *
        turned(Vector3(1, 0, 0), math.pi / 2),
  ),
];

/// Half a ring that stands on its two ends.
List<Offset> _arch(double inner, double outer, double legs) => [
  Offset(outer, 0),
  for (var i = 0; i <= 10; i++)
    Offset(0, legs * .4) + Offset.fromDirection(i / 10 * math.pi, outer),
  Offset(-outer, 0),
  Offset(-inner, 0),
  for (var i = 10; i >= 0; i--)
    Offset(0, legs * .4) + Offset.fromDirection(i / 10 * math.pi, inner),
  Offset(inner, 0),
];
