import 'dart:ui';

/// The smallest convex outline around [points].
List<Offset> convexHull(List<Offset> points) {
  if (points.length < 3) return points;
  final sorted = [
    ...points,
  ]..sort((a, b) => a.dx != b.dx ? a.dx.compareTo(b.dx) : a.dy.compareTo(b.dy));
  List<Offset> half(Iterable<Offset> along) {
    final line = <Offset>[];
    for (final p in along) {
      while (line.length > 1) {
        final a = line[line.length - 2], b = line.last;
        final turn =
            (b.dx - a.dx) * (p.dy - a.dy) - (b.dy - a.dy) * (p.dx - a.dx);
        if (turn > 0) break;
        line.removeLast();
      }
      line.add(p);
    }
    return line..removeLast();
  }

  return [...half(sorted), ...half(sorted.reversed)];
}
