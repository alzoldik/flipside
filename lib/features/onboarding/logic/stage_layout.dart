import 'dart:math' as math;
import 'dart:ui';

import 'package:flipside/core/math/ranges.dart';

/// Places and sizes for one screen. Every page has the same white sheet, tall
/// enough for its text, and the phone gets the rest.
class StageLayout {
  const StageLayout(this.size, this.padding, {this.textScale = 1});

  final Size size;

  /// Room for the status bar and the home indicator.
  final ({double top, double bottom}) padding;
  final double textScale;

  /// Text and buttons are drawn for a screen of 402 points wide.
  double get unit => math.min(size.width / 402, size.height / 760);

  /// Width of the text and the buttons on wide screens.
  double get columnWidth => math.min(size.width, 402 * unit * 1.1);

  static const _phoneWidth = 100.0, _phoneLength = 208.0, _rim = 4.5;

  /// Pushes the round corners of the phone off the screen.
  static const _corner = 2.6;

  double get _pictureFit => size.height / 956;

  /// The points of the first picture in one unit of the phone.
  double get pictureScale => scale(0) / _pictureFit;

  /// How far the first picture moves up, so the buttons don't cover the coin.
  double get pictureLift {
    const lowest = 306.0;
    final free = size.height / 2 - bottomBar - 28 * unit;
    return math.max(0, lowest - free / _pictureFit);
  }

  double scale(double shrink) {
    final full = math.max(
      size.width / (_phoneWidth - 2 * (_rim + _corner)),
      size.height / (_phoneLength - 2 * (_rim + _corner)),
    );
    final room = _restingTop - padding.top;
    final small = math.min(size.width * .84 / 222, room / 218);
    // Even steps in size look better than even steps in points.
    return full * math.pow(small / full, shrink);
  }

  Offset centre(double shrink) => Offset.lerp(
    size.center(Offset.zero),
    Offset(size.width / 2, _restingTop - 82 * scale(1)),
    shrink,
  )!;

  double get bottomBar => padding.bottom + 86 * unit;

  double get _restingTop {
    final wanted = size.height * .47;
    final text = 286 * unit * textScale + bottomBar;
    return math.max(size.height * .25, math.min(wanted, size.height - text));
  }

  double sheetTop(double amount) => mix(size.height, _restingTop, amount);

  @override
  bool operator ==(Object other) =>
      other is StageLayout &&
      other.size == size &&
      other.padding == padding &&
      other.textScale == textScale;

  @override
  int get hashCode => Object.hash(size, padding, textScale);
}
