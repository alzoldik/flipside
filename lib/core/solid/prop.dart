import 'dart:ui';

import 'package:vector_math/vector_math_64.dart' show Matrix4, Vector3;

import 'package:flipside/core/solid/solid.dart';

/// Something that stands on a tray or floats above it.
class Prop {
  Prop(
    this.shape, {
    this.ground = Offset.zero,
    this.height = 0,
    this.place,
    this.order = 0,
  }) : ball = null;

  /// A sphere. It looks like a circle from everywhere.
  Prop.ball(
    double radius,
    Color color, {
    double opacity = 1,
    this.ground = Offset.zero,
    this.height = 0,
    this.place,
    this.order = 0,
  }) : shape = null,
       ball = Ball(radius, color, opacity);

  final Solid? shape;
  final Ball? ball;

  /// The spot on the tray that decides what is in front of what.
  final Offset ground;

  /// How high above the tray it starts.
  final double height;

  /// Turns and movement at a time in seconds, around its own base.
  final Matrix4 Function(double time)? place;

  /// Moves it forward in the drawing order, or back when negative.
  final double order;
}

class Ball {
  const Ball(this.radius, this.color, this.opacity);

  final double radius;
  final Color color;
  final double opacity;
}

/// Shorthand for the movements of props.
Matrix4 moved(double x, double y, double z) =>
    Matrix4.translationValues(x, y, z);

Matrix4 turned(Vector3 axis, double angle) =>
    Matrix4.identity()..rotate(axis, angle);
