import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:vector_math/vector_math_64.dart' show Vector3;

import 'package:flipside/core/math/ranges.dart';
import 'package:flipside/core/solid/solid.dart';
import 'package:flipside/core/solid/solid_painter.dart';
import 'package:flipside/features/onboarding/data/stories.dart';
import 'package:flipside/features/onboarding/logic/flip.dart';
import 'package:flipside/features/onboarding/logic/stage_layout.dart';
import 'package:flipside/features/onboarding/presentation/painters/welcome_picture.dart';
import 'package:flipside/features/onboarding/presentation/worlds/world.dart';

/// Draws the phone that turns over, what stands on it, and the white sheet.
class StagePainter extends CustomPainter {
  StagePainter({
    required this.page,
    required this.time,
    required this.spin,
    required this.layout,
  }) : super(repaint: Listenable.merge([page, time, spin]));

  final ValueNotifier<double> page;

  /// Seconds, for everything that moves by itself.
  final ValueNotifier<double> time;

  /// An extra turn of the phone, from 0 to 1.
  final Animation<double> spin;
  final StageLayout layout;

  static final _outside = Solid.roundedRect(trayWidth, trayLength, trayCorner);
  static final _inside = Solid.roundedRect(
    trayWidth - 2 * trayRim,
    trayLength - 2 * trayRim,
    trayCorner - trayRim,
  );
  static final _trays = [
    for (final story in stories)
      Solid.prism(_outside, trayHeight, side: story.tray, round: true),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final flip = Flip(page.value);
    canvas.drawRect(Offset.zero & size, Paint()..color = flip.background);

    final scale = layout.scale(flip.shrink);
    final painter = SolidPainter(
      canvas,
      origin: layout.centre(flip.shrink),
      ink: ink,
    );
    final line = mix(1.6, 1.15, flip.shrink);

    Matrix4 frame(int index) => Matrix4.identity()
      ..scaleByVector3(Vector3.all(scale))
      ..multiply(flip.turn(index))
      ..rotateY(2 * math.pi * Curves.easeInOutCubic.transform(spin.value));

    void world(int index) => painter.props(
      worlds[index],
      frame(index)..translateByVector3(Vector3(0, 0, trayHeight / 2)),
      growth: flip.growth(index),
      time: time.value,
      lineWidth: line,
    );

    final sides = {flip.outgoing, flip.incoming};
    final front = sides.firstWhere(
      (index) => frame(index).entry(2, 2) > 0,
      orElse: () => flip.outgoing,
    );
    for (final index in sides) {
      if (index != front) world(index);
    }
    _tray(canvas, painter, front, frame(front), line);
    world(front);
    _sheet(canvas, size, flip);
  }

  void _tray(
    Canvas canvas,
    SolidPainter painter,
    int index,
    Matrix4 frame,
    double line,
  ) {
    painter.solid(
      _trays[index],
      frame.clone()..translateByVector3(Vector3(0, 0, -trayHeight / 2)),
      line,
    );
    Path outline(double z) => Path()
      ..addPolygon([
        for (final p in _inside)
          painter.project(frame.transformed3(Vector3(p.dx, p.dy, z))),
      ], true);

    const top = trayHeight / 2;
    final hole = outline(top);
    canvas.save();
    canvas.clipPath(hole);
    if (index == 0) {
      _picture(canvas, painter, frame);
    } else {
      final floor = outline(top - trayDepth);
      final story = stories[index];
      canvas.drawPath(
        hole,
        Paint()..color = Color.lerp(story.floor, ink, .45)!,
      );
      canvas.drawPath(floor, Paint()..color = story.floor);
      canvas.drawPath(floor, _ink(line));
    }
    canvas.restore();
    canvas.drawPath(hole, _ink(line));
  }

  /// Lays the flat picture on the screen of the phone.
  void _picture(Canvas canvas, SolidPainter painter, Matrix4 frame) {
    Offset at(double x, double y) =>
        painter.project(frame.transformed3(Vector3(x, y, trayHeight / 2)));
    final origin = at(0, 0);
    final right = at(1, 0) - origin, down = at(0, -1) - origin;
    canvas.save();
    canvas.transform(
      (Matrix4.identity()
            ..setEntry(0, 0, right.dx)
            ..setEntry(1, 0, right.dy)
            ..setEntry(0, 1, down.dx)
            ..setEntry(1, 1, down.dy)
            ..setEntry(0, 3, origin.dx)
            ..setEntry(1, 3, origin.dy))
          .storage,
    );
    canvas.scale(1 / layout.pictureScale);
    canvas.translate(0, -layout.pictureLift);
    WelcomePicture(canvas, time.value).paint();
    canvas.restore();
  }

  void _sheet(Canvas canvas, Size size, Flip flip) {
    if (flip.sheet == 0) return;
    final top = layout.sheetTop(flip.sheet);
    canvas.drawRect(
      Rect.fromLTRB(0, top, size.width, size.height),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    canvas.drawLine(Offset(0, top), Offset(size.width, top), _ink(1.2));
  }

  Paint _ink(double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = ink;

  @override
  bool shouldRepaint(StagePainter old) =>
      old.layout != layout || old.page != page || old.time != time;
}
