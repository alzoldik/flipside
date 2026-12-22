import 'dart:math' as math;
import 'dart:ui';

import 'package:vector_math/vector_math_64.dart';

import 'package:flipside/core/solid/prop.dart';
import 'package:flipside/core/solid/solid.dart';

const gold = Color(0xFFFFC93C);
const goldSide = Color(0xFFE59A1C);

/// A coin that hangs in the air, turns around and bobs.
List<Prop> floatingCoin(
  Offset ground,
  double height,
  double radius, {
  Color color = gold,
  Color side = goldSide,
  double speed = 1,
  double phase = 0,
}) {
  Matrix4 place(double time) =>
      moved(0, 0, 3 * math.sin(time * 1.4 + phase)) *
      turned(Vector3(0, 0, 1), time * speed + phase) *
      turned(Vector3(1, 0, 0), math.pi / 2) *
      moved(0, 0, -radius * .15);
  return [
    Prop(
      Solid.cylinder(radius, radius * .3, side: side, top: color),
      ground: ground,
      height: height,
      place: place,
    ),
    // The ring on both of its faces.
    for (final z in [-.02, radius * .3])
      Prop(
        Solid.cylinder(radius * .62, .02, side: side, top: color),
        ground: ground,
        height: height,
        order: z > 0 ? .01 : .005,
        place: (time) => place(time) * moved(0, 0, z),
      ),
  ];
}

/// A tidy pile of coins, lying down.
List<Prop> coinPile(
  Offset ground,
  int count,
  double radius, {
  Color color = gold,
  Color side = goldSide,
  double height = 0,
  double thickness = 6,
}) => [
  for (var i = 0; i < count; i++)
    Prop(
      Solid.cylinder(
        radius,
        thickness,
        side: i.isEven ? side : color,
        top: color,
      ),
      ground: ground,
      height: height + i * thickness,
      // Never perfectly straight.
      place: (_) => moved(math.sin(i * 2.4) * .8, math.cos(i * 1.7) * .8, 0),
    ),
];
