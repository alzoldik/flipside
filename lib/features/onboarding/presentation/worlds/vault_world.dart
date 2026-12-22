import 'dart:math' as math;
import 'dart:ui';

import 'package:vector_math/vector_math_64.dart';

import 'package:flipside/core/solid/prop.dart';
import 'package:flipside/core/solid/solid.dart';
import 'package:flipside/features/onboarding/presentation/worlds/coins.dart';

const _blue = Color(0xFF7C8CFF);
const _blueDark = Color(0xFF5A67F0);
const _lime = Color(0xFFD5F45B);
const _limeDark = Color(0xFFA6C92B);
const _cream = Color(0xFFFFF4DF);
const _pink = Color(0xFFFF7FB6);

/// A safe with a turning lock, and coins under an umbrella.
List<Prop> vaultWorld() => [
  ..._safe(const Offset(-10, 44)),
  ..._umbrella(const Offset(-6, -48)),
  ..._padlock(const Offset(34, -8)),
  ..._post(const Offset(36, 84)),
  ..._post(const Offset(36, -86), phase: 1.5),
  ...floatingCoin(const Offset(-40, -92), 78, 9, phase: .6),
  ...floatingCoin(
    const Offset(34, 60),
    104,
    8,
    color: _lime,
    side: _limeDark,
    speed: -1.1,
    phase: 2,
  ),
  Prop.ball(
    3.4,
    _cream,
    ground: const Offset(-40, 0),
    height: 96,
    place: (time) => moved(0, 0, 4 * math.sin(time * 1.2)),
  ),
  Prop.ball(
    2.6,
    _lime,
    ground: const Offset(42, -46),
    height: 52,
    place: (time) => moved(0, 0, 4 * math.sin(time + 1)),
  ),
];

/// Puts a shape that lies flat against the front, facing along x.
Matrix4 _onFront(double x, double y, double z) =>
    moved(x, y, z) * turned(Vector3(0, 1, 0), math.pi / 2);

List<Prop> _safe(Offset ground) => [
  for (final (x, y) in const [(-20.0, -24.0), (20.0, -24.0), (20.0, 24.0)])
    Prop(
      Solid.cylinder(5, 6, side: _blueDark),
      ground: ground,
      order: -.1,
      place: (_) => moved(x, y, 0),
    ),
  Prop(
    Solid.box(56, 66, 68, side: _blue, top: const Color(0xFFA3AEFF)),
    ground: ground,
    height: 6,
  ),
  Prop(
    Solid.prism(Solid.roundedRect(54, 52, 7), 3, side: _blueDark, top: _blue),
    ground: ground,
    height: 6,
    order: .1,
    place: (_) => _onFront(28, 0, 34),
  ),
  Prop(
    Solid.cylinder(17, 4, side: _limeDark, top: _lime),
    ground: ground,
    height: 6,
    order: .2,
    place: (_) => _onFront(31, 0, 36),
  ),
  Prop(
    Solid.cylinder(10.5, 3, side: _cream, top: _cream),
    ground: ground,
    height: 6,
    order: .21,
    place: (_) => _onFront(35, 0, 36),
  ),
  // The handle turns, waits, and turns back.
  for (var i = 0; i < 3; i++)
    Prop(
      Solid.box(26, 3.4, 2.6, side: _pink, top: _pink),
      ground: ground,
      height: 6,
      order: .22 + i * .001,
      place: (time) =>
          _onFront(38, 0, 36) *
          turned(
            Vector3(0, 0, 1),
            i * math.pi / 3 + 1.4 * _pausing(time * .35),
          ),
    ),
  Prop(
    Solid.cylinder(4, 4, side: _cream, top: _cream),
    ground: ground,
    height: 6,
    order: .23,
    place: (_) => _onFront(40.6, 0, 36),
  ),
];

/// Goes from 0 to 1 and back, and rests at both ends.
double _pausing(double t) {
  final wave = math.sin(t * 2 * math.pi) * 1.8;
  final held = (wave.clamp(-1.0, 1.0) + 1) / 2;
  return held * held * (3 - 2 * held);
}

List<Prop> _umbrella(Offset ground) {
  const radius = 36.0, rise = 25.0;
  final dome = [
    for (var i = 0; i <= 6; i++)
      Offset(
        radius * math.cos(i / 6 * math.pi / 2),
        rise * math.sin(i / 6 * math.pi / 2),
      ),
  ];
  return [
    ...coinPile(ground + const Offset(-10, 8), 5, 11),
    ...coinPile(
      ground + const Offset(10, -14),
      3,
      11,
      color: _pink,
      side: const Color(0xFFD14C8B),
    ),
    Prop(Solid.cylinder(1.8, 74, side: _cream), ground: ground, order: .05),
    Prop(
      Solid.lathe(dome, const [_lime, _lime, _cream, _cream], panels: 24),
      ground: ground,
      height: 62,
      order: 40,
      place: (time) =>
          turned(Vector3(1, .4, 0)..normalize(), .05 * math.sin(time * 1.3)) *
          turned(Vector3(0, 0, 1), time * .25),
    ),
    Prop.ball(2.8, _pink, ground: ground, height: 89, order: 41),
  ];
}

List<Prop> _padlock(Offset ground) => [
  Prop(
    Solid.prism(
      [
        const Offset(9, 0),
        for (var i = 0; i <= 12; i++)
          const Offset(0, 9) + Offset.fromDirection(i / 12 * math.pi, 9),
        const Offset(-9, 0),
        const Offset(-5.4, 0),
        for (var i = 12; i >= 0; i--)
          const Offset(0, 9) + Offset.fromDirection(i / 12 * math.pi, 5.4),
        const Offset(5.4, 0),
      ],
      4,
      side: _cream,
      round: true,
      convex: false,
    ),
    ground: ground,
    height: 21,
    place: (time) =>
        moved(2, 0, 2.5 * _pausing(time * .35)) *
        turned(Vector3(0, 0, 1), math.pi / 2) *
        turned(Vector3(1, 0, 0), math.pi / 2),
  ),
  Prop(
    Solid.box(12, 28, 22, side: gold, top: const Color(0xFFFFDC7A)),
    ground: ground,
    order: .1,
  ),
  Prop(
    Solid.cylinder(3.6, .6, side: const Color(0xFF17122B)),
    ground: ground,
    order: .2,
    place: (_) => _onFront(6, 0, 12),
  ),
];

/// A small post with a light on top.
List<Prop> _post(Offset ground, {double phase = 0}) => [
  Prop(Solid.cylinder(4, 20, side: _blueDark, taper: .7), ground: ground),
  Prop.ball(
    5,
    _lime,
    ground: ground,
    height: 23,
    order: .01,
    place: (time) =>
        Matrix4.identity()
          ..scaleByVector3(Vector3.all(1 + .1 * math.sin(time * 3 + phase))),
  ),
];
