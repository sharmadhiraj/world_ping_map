import "dart:ui";

import "package:flutter/rendering.dart";

import "land.dart";
import "map_projection.dart";
import "ping_map_style.dart";

/// Paints the land once per size; pings repaint without it.
class LandPainter extends CustomPainter {
  const LandPainter({
    required this.projection,
    required this.style,
    required this.color,
  });

  final MapProjection projection;
  final PingMapStyle style;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    switch (style.land) {
      case LandStyle.dots:
        _paintDots(canvas, size);
      case LandStyle.solid:
        _paintSolid(canvas);
      case LandStyle.none:
        break;
    }
  }

  void _paintDots(Canvas canvas, Size size) {
    canvas.drawRawPoints(
      PointMode.points,
      Land.instance.dots(projection, size, style.dotSpacing),
      Paint()
        ..color = color
        ..strokeWidth = style.dotSize
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintSolid(Canvas canvas) {
    canvas
      ..save()
      ..translate(projection.origin.dx, projection.origin.dy)
      ..scale(projection.scale)
      ..drawPath(Land.instance.path, Paint()..color = color);
    final Color? coastColor = style.coastColor;
    if (coastColor != null) {
      canvas.drawPath(
        Land.instance.path,
        Paint()
          ..color = coastColor
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = style.coastWidth / projection.scale,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(LandPainter oldDelegate) =>
      oldDelegate.projection != projection ||
      oldDelegate.color != color ||
      oldDelegate.style != style;
}
