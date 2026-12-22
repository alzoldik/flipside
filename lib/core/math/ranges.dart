import 'package:flutter/animation.dart';

/// How far [value] is on the way from [start] to [end], from 0 to 1.
double progress(double value, double start, double end) =>
    ((value - start) / (end - start)).clamp(0.0, 1.0);

/// Like [progress], with a soft start and end.
double eased(
  double value,
  double start,
  double end, [
  Curve curve = Curves.easeInOutCubic,
]) => curve.transform(progress(value, start, end));

double mix(double from, double to, double amount) =>
    from + (to - from) * amount;

Color mixColor(Color from, Color to, double amount) =>
    Color.lerp(from, to, amount)!;
