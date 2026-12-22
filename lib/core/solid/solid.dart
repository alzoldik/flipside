import 'dart:math' as math;
import 'dart:ui';

import 'package:vector_math/vector_math_64.dart';

/// One flat side of a solid. Seen from outside, its points go counterclockwise.
class Face {
  const Face(this.points, this.color, {this.smooth = false});

  final List<Vector3> points;
  final Color color;

  /// Part of a round side, so its edges are not drawn.
  final bool smooth;
}

/// A shape made of flat sides. It stands on z = 0, around the middle.
class Solid {
  const Solid(this.faces, {this.convex = true});

  final List<Face> faces;

  /// Convex shapes get one line around them, and need no sorting.
  final bool convex;

  /// A flat [base], pulled up by [height]. The base goes counterclockwise.
  factory Solid.prism(
    List<Offset> base,
    double height, {
    required Color side,
    Color? top,
    bool round = false,
    bool convex = true,
    double taper = 1,
  }) {
    Vector3 low(Offset p) => Vector3(p.dx, p.dy, 0);
    Vector3 high(Offset p) => Vector3(p.dx * taper, p.dy * taper, height);
    Offset at(int i) => base[i % base.length];
    // Sharp corners of a round shape still get a line.
    bool soft(int i) {
      final turn =
          (at(i + 1) - at(i)).direction -
          (at(i) - at(i + base.length - 1)).direction;
      return math.cos(turn) > .75;
    }

    return Solid([
      Face([for (final p in base.reversed) low(p)], side),
      for (var i = 0; i < base.length; i++)
        Face(
          [
            low(base[i]),
            low(base[(i + 1) % base.length]),
            high(base[(i + 1) % base.length]),
            high(base[i]),
          ],
          side,
          smooth: round && soft(i) && soft(i + 1),
        ),
      Face([for (final p in base) high(p)], top ?? side),
    ], convex: convex);
  }

  factory Solid.box(
    double width,
    double depth,
    double height, {
    required Color side,
    Color? top,
    double taper = 1,
  }) => Solid.prism(
    [
      Offset(-width / 2, -depth / 2),
      Offset(width / 2, -depth / 2),
      Offset(width / 2, depth / 2),
      Offset(-width / 2, depth / 2),
    ],
    height,
    side: side,
    top: top,
    taper: taper,
  );

  factory Solid.cylinder(
    double radius,
    double height, {
    required Color side,
    Color? top,
    double taper = 1,
  }) => Solid.prism(
    circle(radius),
    height,
    side: side,
    top: top,
    round: true,
    taper: taper,
  );

  /// Turns a [profile] of (radius, height) points, from low to high, around
  /// the middle. The [colors] repeat from panel to panel.
  factory Solid.lathe(
    List<Offset> profile,
    List<Color> colors, {
    int panels = 20,
    bool convex = true,
  }) {
    Vector3 at(Offset p, int panel) {
      final angle = panel * 2 * math.pi / panels;
      return Vector3(p.dx * math.cos(angle), p.dx * math.sin(angle), p.dy);
    }

    return Solid([
      for (var i = 0; i < profile.length - 1; i++)
        for (var n = 0; n < panels; n++)
          Face(
            [
              at(profile[i], n),
              at(profile[i], n + 1),
              at(profile[i + 1], n + 1),
              at(profile[i + 1], n),
            ],
            colors[n % colors.length],
            smooth: true,
          ),
    ], convex: convex);
  }

  static List<Offset> circle(double radius, [int steps = 24]) => [
    for (var i = 0; i < steps; i++)
      Offset.fromDirection(i * 2 * math.pi / steps, radius),
  ];

  /// A rectangle with round corners, around the middle.
  static List<Offset> roundedRect(double width, double height, double radius) {
    const steps = 7;
    final centres = [
      Offset(width / 2 - radius, height / 2 - radius),
      Offset(-width / 2 + radius, height / 2 - radius),
      Offset(-width / 2 + radius, -height / 2 + radius),
      Offset(width / 2 - radius, -height / 2 + radius),
    ];
    return [
      for (var corner = 0; corner < 4; corner++)
        for (var i = 0; i <= steps; i++)
          centres[corner] +
              Offset.fromDirection((corner + i / steps) * math.pi / 2, radius),
    ];
  }
}
