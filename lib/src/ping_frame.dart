import "dart:ui";

import "ping.dart";

/// Draws one ping for one frame.
typedef PingPainter = void Function(Canvas canvas, PingFrame frame);

/// Everything needed to draw a ping at one moment.
class PingFrame {
  /// Creates a frame.
  const PingFrame({
    required this.ping,
    required this.center,
    required this.color,
    required this.size,
    required this.rippleSize,
    required this.ripple,
    required this.opacity,
  });

  /// The ping being drawn.
  final Ping ping;

  /// Where it is on the canvas.
  final Offset center;

  /// Its color, before [opacity].
  final Color color;

  /// Its dot diameter.
  final double size;

  /// Diameter a full ripple reaches.
  final double rippleSize;

  /// Ripple progress from 0 to 1, or null between ripples.
  final double? ripple;

  /// From 0 to 1 while the ping appears and fades.
  final double opacity;

  /// Draws the default dot and ripple, to build on in a custom painter.
  void paintDefault(Canvas canvas) {
    final double? ripple = this.ripple;
    if (ripple != null) {
      final double eased = 1 - (1 - ripple) * (1 - ripple);
      final double radius = (size + (rippleSize - size) * eased) / 2;
      final double strength = (1 - ripple) * opacity;
      canvas
        ..drawCircle(
          center,
          radius,
          Paint()..color = color.withValues(alpha: 0.25 * strength),
        )
        ..drawCircle(
          center,
          radius,
          Paint()
            ..color = color.withValues(alpha: 0.8 * strength)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
    }
    canvas.drawCircle(
      center,
      size / 2,
      Paint()..color = color.withValues(alpha: opacity),
    );
  }
}
