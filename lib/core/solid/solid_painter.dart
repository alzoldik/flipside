import 'package:flutter/painting.dart';
import 'package:vector_math/vector_math_64.dart' show Matrix4, Vector3;

import 'package:flipside/core/solid/hull.dart';
import 'package:flipside/core/solid/prop.dart';
import 'package:flipside/core/solid/solid.dart';

/// Draws solids with flat colours and ink lines, without perspective.
///
/// A frame is a matrix from the space of a tray to the space of the viewer:
/// x goes right, y goes up and z comes closer. [origin] is where 0,0 lands.
class SolidPainter {
  SolidPainter(this.canvas, {required this.origin, required this.ink});

  final Canvas canvas;
  final Offset origin;
  final Color ink;

  static final Vector3 _light = Vector3(-.45, .75, .6)..normalize();

  Offset project(Vector3 p) => Offset(origin.dx + p.x, origin.dy - p.y);

  Paint _line(double width, [Color? color]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..color = color ?? ink;

  /// Light from the upper left. Dark sides keep their colour.
  Color shade(Color color, Vector3 normal) {
    final light = normal.dot(_light).clamp(-.2, 1.0);
    final dark = Color.lerp(color, ink, .32)!;
    return Color.lerp(dark, color, (.38 + light).clamp(0.0, 1.0))!;
  }

  /// Draws [props] from the back to the front. They grow with [growth].
  void props(
    List<Prop> props,
    Matrix4 frame, {
    required double growth,
    required double time,
    required double lineWidth,
  }) {
    if (growth <= .01) return;
    double depth(Prop p) =>
        frame.transformed3(Vector3(p.ground.dx, p.ground.dy, 0)).z +
        p.order +
        p.height * .001;
    final sorted = [for (final p in props) (depth(p), p)]
      ..sort((a, b) => a.$1.compareTo(b.$1));
    final wide = growth.clamp(0.0, 1.0);
    for (final (_, prop) in sorted) {
      final matrix = frame.clone()
        ..translateByVector3(Vector3(prop.ground.dx, prop.ground.dy, 0))
        ..scaleByVector3(Vector3(wide, wide, growth))
        ..translateByVector3(Vector3(0, 0, prop.height));
      if (prop.place case final place?) matrix.multiply(place(time));
      if (prop.shape case final shape?) solid(shape, matrix, lineWidth);
      if (prop.ball case final ball?) _ball(ball, matrix, wide, lineWidth);
    }
  }

  void solid(Solid solid, Matrix4 matrix, double lineWidth) {
    final faces = <(double, Face, Vector3, List<Offset>)>[];
    final all = <Offset>[];
    for (final face in solid.faces) {
      final points = [for (final p in face.points) matrix.transformed3(p)];
      final flat = [for (final p in points) project(p)];
      if (solid.convex) all.addAll(flat);
      final normal = _normal(points);
      if (normal.z <= .0001) continue;
      final depth = points.fold(0.0, (sum, p) => sum + p.z) / points.length;
      faces.add((depth, face, normal, flat));
    }
    if (!solid.convex) faces.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (_, face, normal, flat) in faces) {
      final path = Path()..addPolygon(flat, true);
      final color = shade(face.color, normal);
      canvas.drawPath(path, Paint()..color = color);
      // Round sides hide the gaps between their panels.
      canvas.drawPath(
        path,
        face.smooth ? _line(solid.convex ? .7 : .3, color) : _line(lineWidth),
      );
      // Without a line around everything, round sides need their long edges.
      if (face.smooth && !solid.convex) {
        canvas.drawLine(flat[0], flat[1], _line(lineWidth));
        canvas.drawLine(flat[2], flat[3], _line(lineWidth));
      }
    }
    if (solid.convex && all.isNotEmpty) {
      canvas.drawPath(
        Path()..addPolygon(convexHull(all), true),
        _line(lineWidth * 1.15),
      );
    }
  }

  void _ball(Ball ball, Matrix4 matrix, double growth, double lineWidth) {
    final centre = project(matrix.transformed3(Vector3.zero()));
    final radius = ball.radius * growth * frameScale(matrix) / growth;
    if (radius < .3) return;
    canvas.drawCircle(
      centre,
      radius,
      Paint()..color = ball.color.withValues(alpha: ball.opacity),
    );
    canvas.drawCircle(centre, radius, _line(lineWidth));
    if (radius > 5) {
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: radius * .7),
        3.5,
        .9,
        false,
        _line(radius * .13, const Color(0xCCFFFFFF))
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  /// How much a frame enlarges things.
  static double frameScale(Matrix4 m) =>
      Vector3(m.entry(0, 0), m.entry(1, 0), m.entry(2, 0)).length;

  /// Works for any flat polygon, also when it is not convex.
  static Vector3 _normal(List<Vector3> p) {
    final n = Vector3.zero();
    for (var i = 0; i < p.length; i++) {
      final a = p[i], b = p[(i + 1) % p.length];
      n
        ..x += (a.y - b.y) * (a.z + b.z)
        ..y += (a.z - b.z) * (a.x + b.x)
        ..z += (a.x - b.x) * (a.y + b.y);
    }
    return n.length2 == 0 ? n : (n..normalize());
  }
}
