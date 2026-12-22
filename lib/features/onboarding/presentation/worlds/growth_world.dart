import 'dart:math' as math;
import 'dart:ui';

import 'package:vector_math/vector_math_64.dart';

import 'package:flipside/core/solid/prop.dart';
import 'package:flipside/core/solid/solid.dart';
import 'package:flipside/features/onboarding/presentation/worlds/coins.dart';

const _cream = Color(0xFFFFF1DC);
const _pink = Color(0xFFFF6F91);
const _plum = Color(0xFFD23C6B);
const _leaf = Color(0xFF38C98B);
const _leafDark = Color(0xFF1E9E6C);

/// Piles of coins that climb, with something green on top of each.
List<Prop> growthWorld() => [
  _chart(-39, const [18, 34, 28, 52, 44, 74, 66, 96], _plum),
  for (final (i, y) in const [-72.0, -40.0, -6.0, 32.0].indexed) ...[
    ...coinPile(
      Offset(-4, y),
      const [2, 4, 7, 11][i],
      const [12.5, 13.0, 14.0, 15.0][i],
      thickness: 7,
      color: i.isEven ? gold : _pink,
      side: i.isEven ? goldSide : _plum,
    ),
    ..._sprout(Offset(-4, y), const [14.0, 28.0, 49.0, 77.0][i], .7 + i * .22),
  ],
  Prop(
    Solid.box(24, 24, 30, side: _cream, top: _cream),
    ground: const Offset(-6, 74),
  ),
  ..._sprout(const Offset(-6, 74), 30, 1.1, phase: 2),
  _chart(33, const [10, 22, 16, 30, 22, 14], _pink, from: -20, to: 88),
  Prop.ball(8, _leaf, ground: const Offset(32, -48), height: 8),
  Prop.ball(5, _leafDark, ground: const Offset(36, -62), height: 5),
  ...coinPile(const Offset(30, -80), 1, 10),
  ...floatingCoin(const Offset(20, 74), 112, 13, speed: .9),
  ...floatingCoin(
    const Offset(-34, -62),
    62,
    9.5,
    color: const Color(0xFF8C7BFF),
    side: const Color(0xFF5B47E0),
    speed: -1.2,
    phase: 1,
  ),
  ...floatingCoin(
    const Offset(-46, 30),
    118,
    8,
    color: const Color(0xFF6FE0FF),
    side: const Color(0xFF2A9CC9),
    speed: 1.4,
    phase: 2.2,
  ),
  _dot(const Offset(-30, -20), 92, 3, _cream, 0),
  _dot(const Offset(50, 60), 62, 4, gold, 1.6),
  _dot(const Offset(-10, 96), 84, 2.6, _leaf, 3),
];

Prop _dot(
  Offset ground,
  double height,
  double radius,
  Color color,
  double at,
) => Prop.ball(
  radius,
  color,
  ground: ground,
  height: height,
  place: (time) => moved(0, 0, 4 * math.sin(time * 1.1 + at)),
);

/// A line chart that is cut out and stands up, along the long side.
Prop _chart(
  double x,
  List<double> values,
  Color color, {
  double from = -88,
  double to = 88,
}) {
  final top = <Offset>[];
  const steps = 5;
  for (var i = 0; i < values.length - 1; i++) {
    for (var s = 0; s < steps; s++) {
      final t = s / steps, soft = t * t * (3 - 2 * t);
      top.add(
        Offset(
          from + (to - from) * (i + t) / (values.length - 1),
          values[i] + (values[i + 1] - values[i]) * soft,
        ),
      );
    }
  }
  top.add(Offset(to, values.last));
  return Prop(
    Solid.prism(
      [Offset(from, 0), Offset(to, 0), ...top.reversed],
      6,
      side: color,
      round: true,
      convex: false,
    ),
    ground: Offset(x, 0),
    // Lying shape: its x runs along the tray, its y goes up.
    place: (_) =>
        turned(Vector3(0, 0, 1), math.pi / 2) *
        turned(Vector3(1, 0, 0), math.pi / 2) *
        moved(0, 0, -3),
  );
}

/// A stem with two leaves that sway.
List<Prop> _sprout(
  Offset ground,
  double height,
  double size, {
  double phase = 0,
}) {
  final leaf = [
    for (var i = 0; i <= 6; i++)
      Offset(i / 6 * 15, -math.sin(i / 6 * math.pi) * 4.6) * size,
    for (var i = 5; i > 0; i--)
      Offset(i / 6 * 15, math.sin(i / 6 * math.pi) * 4.6) * size,
  ];
  return [
    Prop(
      Solid.cylinder(1.2 * size, 9 * size, side: _leafDark),
      ground: ground,
      height: height,
      order: .02,
    ),
    for (final (i, angle) in const [.4, 3.8].indexed)
      Prop(
        Solid.prism(leaf, 1.6, side: _leafDark, top: _leaf),
        ground: ground,
        height: height + 8 * size,
        order: .03 + i * .01,
        place: (time) =>
            turned(Vector3(0, 0, 1), angle) *
            turned(
              Vector3(0, 1, 0),
              -.5 + .09 * math.sin(time * 1.8 + phase + i),
            ),
      ),
  ];
}
