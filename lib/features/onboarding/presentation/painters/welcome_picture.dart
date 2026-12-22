import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'package:flipside/features/onboarding/data/stories.dart';
import 'package:flipside/features/onboarding/presentation/worlds/coins.dart';

/// The city on the first page. It is flat, so the phone can carry it on its
/// screen while it turns over.
///
/// It is drawn on a canvas of 440 x 956 points with 0,0 in the middle, and
/// goes on beyond the edges for wider screens.
class WelcomePicture {
  const WelcomePicture(this.canvas, this.time);

  static const _horizon = 150.0;
  static const _far = 2400.0;

  final Canvas canvas;
  final double time;

  static const _sky = Color(0xFFDCD6FF);
  static const _ground = Color(0xFFFFB58F);
  static const _groundLine = Color(0xFFE88F68);
  static const _violet = Color(0xFF7C5CFF);
  static const _violetDark = Color(0xFF4F35C9);
  static const _coral = Color(0xFFFF6B4A);
  static const _mint = Color(0xFF7FE3C4);
  static const _mintDark = Color(0xFF2FA98A);
  static const _pink = Color(0xFFF7A9D4);
  static const _cream = Color(0xFFFFF4DF);

  Paint _fill(Color color) => Paint()..color = color;
  Paint _line([double width = 1.4, Color color = ink]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..color = color;

  void _shape(Path path, Color color) {
    canvas.drawPath(path, _fill(color));
    canvas.drawPath(path, _line());
  }

  void _rect(
    double l,
    double t,
    double r,
    double b,
    Color color, [
    double c = 0,
  ]) => _shape(
    Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(c))),
    color,
  );

  void paint() {
    canvas.drawRect(const Rect.fromLTRB(-_far, -_far, _far, _far), _fill(_sky));
    _clouds();
    _skyline();
    canvas.drawRect(
      const Rect.fromLTRB(-_far, _horizon, _far, _far),
      _fill(_ground),
    );
    canvas.drawLine(
      const Offset(-_far, _horizon),
      const Offset(_far, _horizon),
      _line(),
    );
    _paving();
    _tree(-178, 178, 1);
    _tree(186, 184, 1.1);
    _person(-128, 206, .72, _mint, _violetDark, 0);
    _person(-108, 208, .72, _coral, ink, 1);
    _person(124, 214, .8, _violet, _coral, 2);
    _coin(const Offset(6, 196));
    _planter(-222, 262, 88);
    _planter(134, 262, 88);
    _person(-88, 300, 1.35, gold, _violet, 3);
    _person(92, 268, 1.05, _pink, _mintDark, 4);
  }

  void _clouds() {
    for (final (x, y, w, speed) in const [
      (-150.0, 2.0, 62.0, 5.0),
      (80.0, -26.0, 84.0, 3.4),
      (190.0, 26.0, 52.0, 6.0),
    ]) {
      final at = (x + time * speed + 320) % 640 - 320;
      canvas.drawRRect(
        RRect.fromLTRBR(at, y, at + w, y + 11, const Radius.circular(6)),
        _fill(const Color(0x99FFFFFF)),
      );
      canvas.drawRRect(
        RRect.fromLTRBR(
          at + w * .25,
          y - 8,
          at + w * .7,
          y + 6,
          const Radius.circular(7),
        ),
        _fill(const Color(0x99FFFFFF)),
      );
    }
  }

  void _skyline() {
    // Far away.
    for (final (x, w, top) in const [
      (-240.0, 34.0, 78.0),
      (-104.0, 24.0, 66.0),
      (-34.0, 20.0, 88.0),
      (28.0, 22.0, 72.0),
      (104.0, 28.0, 60.0),
      (208.0, 34.0, 84.0),
    ]) {
      canvas.drawRRect(
        RRect.fromLTRBR(x, top, x + w, _horizon, const Radius.circular(5)),
        _fill(const Color(0xFFB9ACFF)),
      );
    }
    _balloon(-70, 34, 1, _coral, 0);
    _balloon(66, 10, .8, _mint, 2);

    // Building with an awning.
    _rect(-214, 40, -140, _horizon, _violet, 4);
    for (var row = 0; row < 4; row++) {
      for (var column = 0; column < 3; column++) {
        final lit = math.sin(time * .6 + row * 3 + column * 5) > .2;
        _rect(
          -204 + column * 21,
          52 + row * 19,
          -192 + column * 21,
          63 + row * 19,
          lit ? gold : _violetDark,
          2,
        );
      }
    }
    _rect(-222, 128, -132, 138, _coral, 3);

    // Round tower with a dome.
    _rect(-92, 84, -78, _horizon, _cream);
    _shape(
      Path()
        ..moveTo(-116, 84)
        ..arcToPoint(const Offset(-54, 84), radius: const Radius.circular(31))
        ..close(),
      _mint,
    );
    _rect(-120, 82, -50, 90, _mintDark, 4);

    // A building like a pile of coins.
    for (var i = 0; i < 9; i++) {
      final shift = math.sin(i * 1.9) * 2.4;
      _rect(
        -30 + shift,
        _horizon - 11.0 * (i + 1),
        26 + shift,
        _horizon - 11.0 * i,
        i.isEven ? gold : goldSide,
        5,
      );
    }

    // Two towers that lean together.
    _shape(
      Path()..addPolygon(const [
        Offset(60, _horizon),
        Offset(70, 36),
        Offset(98, 58),
        Offset(100, _horizon),
      ], true),
      _pink,
    );
    for (var i = 0; i < 6; i++) {
      canvas.drawLine(
        Offset(68 - i * .6, 72.0 + i * 12),
        Offset(98, 78.0 + i * 11),
        _line(1.1),
      );
    }
    _rect(132, 60, 206, _horizon, _coral, 4);
    _rect(142, 72, 196, 104, _cream, 3);
    // A chart on the screen of the building.
    final chart = Path()..moveTo(147, 98);
    for (var i = 1; i <= 8; i++) {
      chart.lineTo(
        147 + i * 5.5,
        98 - i * 2.2 - 3.4 * math.sin(i * 2.1 + time * 1.2),
      );
    }
    canvas.drawPath(chart, _line(2.4, _mintDark));
    _rect(156, 120, 182, _horizon, _violetDark, 3);
  }

  void _balloon(double x, double y, double s, Color color, double phase) {
    canvas.save();
    canvas.translate(x, y + 5 * math.sin(time * .9 + phase));
    canvas.scale(s);
    canvas.drawLine(const Offset(-6, 16), const Offset(-4, 28), _line(1.1));
    canvas.drawLine(const Offset(6, 16), const Offset(4, 28), _line(1.1));
    _shape(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 19)),
      color,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 15, height: 38),
      _line(1.1),
    );
    _rect(-6, 28, 6, 37, _cream, 2);
    canvas.restore();
  }

  void _paving() {
    final line = _line(1.3, _groundLine);
    for (final x in const [-330.0, -150.0, -52.0, 52.0, 150.0, 330.0]) {
      canvas.drawLine(
        Offset(x * .55, _horizon + 26),
        Offset(x * 2.6, 640),
        line,
      );
    }
    for (final y in const [186.0, 236.0, 316.0, 440.0]) {
      canvas.drawLine(Offset(-_far, y), Offset(_far, y), line);
    }
  }

  void _tree(double x, double y, double s) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(s);
    _rect(-2, -26, 2, 0, _violetDark);
    canvas.rotate(.03 * math.sin(time * 1.1 + x));
    _shape(
      Path()..addOval(
        Rect.fromCenter(center: const Offset(0, -48), width: 32, height: 54),
      ),
      _mintDark,
    );
    canvas.drawLine(const Offset(0, -26), const Offset(0, -58), _line(1.2));
    canvas.drawLine(const Offset(0, -38), const Offset(8, -48), _line(1.2));
    canvas.restore();
  }

  void _planter(double x, double y, double w) {
    for (var i = 0; i < 5; i++) {
      final cx = x + 12 + i * (w - 24) / 4;
      _shape(
        Path()..addOval(
          Rect.fromCircle(
            center: Offset(cx, y - 6),
            radius: i.isEven ? 13 : 10,
          ),
        ),
        i.isEven ? _mint : _mintDark,
      );
    }
    _rect(x, y, x + w, y + 34, _violet, 4);
    _rect(x - 4, y - 5, x + w + 4, y + 7, _violetDark, 3);
  }

  /// The big coin in the middle, with the logo on it.
  void _coin(Offset at) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    _rect(-58, 62, 58, 92, _cream, 4);
    _rect(-44, 50, 44, 63, _cream, 3);
    canvas.drawOval(
      const Rect.fromLTRB(-66, 88, 78, 100),
      _fill(const Color(0x22000000)),
    );
    _rect(-58, 62, 58, 92, _cream, 4);
    _shape(
      Path()..addOval(Rect.fromCircle(center: const Offset(6, 0), radius: 56)),
      goldSide,
    );
    _shape(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 56)),
      gold,
    );
    canvas.drawCircle(Offset.zero, 44, _line(1.4));
    FlipsideMark.paint(canvas, 26);
    // A glint that passes over it now and then.
    final t = (time / 3.6) % 1;
    if (t < .3) {
      canvas.clipPath(
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 55)),
      );
      final x = -90 + t / .3 * 180;
      canvas.drawPath(
        Path()..addPolygon([
          Offset(x, -60),
          Offset(x + 16, -60),
          Offset(x - 14, 60),
          Offset(x - 30, 60),
        ], true),
        _fill(const Color(0x88FFFFFF)),
      );
    }
    canvas.restore();
  }

  void _person(
    double x,
    double y,
    double s,
    Color top,
    Color legs,
    double phase,
  ) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(s);
    final sway = math.sin(time * 1.6 + phase) * 1.2;
    canvas.drawOval(
      const Rect.fromLTRB(-10, -3, 14, 3),
      _fill(const Color(0x22000000)),
    );
    _rect(-7, -26, -1, 0, legs, 2);
    _rect(1, -26, 7, 0, legs, 2);
    canvas.translate(sway * .4, 0);
    _shape(
      Path()..addRRect(
        RRect.fromLTRBAndCorners(
          -9,
          -52,
          9,
          -23,
          topLeft: const Radius.circular(9),
          topRight: const Radius.circular(9),
          bottomLeft: const Radius.circular(2),
          bottomRight: const Radius.circular(2),
        ),
      ),
      top,
    );
    canvas.drawLine(const Offset(-5, -42), Offset(-6 + sway, -28), _line(1.2));
    const skins = [Color(0xFFB97A56), Color(0xFFF0BE9A), Color(0xFF8A5638)];
    _shape(
      Path()
        ..addOval(Rect.fromCircle(center: Offset(sway * .5, -59), radius: 6.6)),
      skins[phase.toInt() % 3],
    );
    // Seen from the back: mostly hair.
    _shape(
      Path()
        ..addArc(
          Rect.fromCircle(center: Offset(sway * .5, -60), radius: 7.4),
          math.pi * .95,
          math.pi * 1.1,
        )
        ..close(),
      ink,
    );
    canvas.restore();
  }
}

/// Two halves of a circle that have slipped past each other.
abstract final class FlipsideMark {
  static void paint(Canvas canvas, double radius, {Color color = ink}) {
    final fill = Paint()..color = color;
    final gap = radius * .09, slip = radius * .3;
    canvas.save();
    canvas.rotate(-.5);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(slip, -gap), radius: radius * .86),
      math.pi,
      math.pi,
      true,
      fill,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(-slip, gap), radius: radius * .86),
      0,
      math.pi,
      true,
      fill,
    );
    canvas.restore();
  }
}
