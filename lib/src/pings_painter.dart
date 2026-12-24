import "dart:math";

import "package:flutter/widgets.dart";

import "map_projection.dart";
import "ping.dart";
import "ping_board.dart";
import "ping_frame.dart";
import "ping_map_style.dart";

const _fadeIn = Duration(milliseconds: 150);
const _fadeOut = Duration(milliseconds: 600);
const _cometLength = 0.35;
const _labelGap = 6.0;

/// Paints every ping, its arc and its label. Sizes stay the same when zoomed.
class PingsPainter extends CustomPainter {
  PingsPainter({
    required this.board,
    required this.projection,
    required this.transformation,
    required this.style,
    required this.labelStyle,
    required this.textScaler,
    required this.textDirection,
    required this.reduceMotion,
  }) : super(repaint: Listenable.merge([board, transformation]));

  final PingBoard board;
  final MapProjection projection;
  final TransformationController transformation;
  final PingMapStyle style;
  final TextStyle labelStyle;
  final TextScaler textScaler;
  final TextDirection textDirection;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) {
    for (final PlacedPing placed in board.placed) {
      _paintPing(canvas, size, placed);
    }
  }

  void _paintPing(Canvas canvas, Size size, PlacedPing placed) {
    final Ping ping = placed.ping;
    final Duration age = board.now - placed.placedAt;
    final double opacity = _opacityAt(age, placed);
    final Color color = ping.color ?? style.pingColor;
    final Offset center = _position(ping.lat, ping.lng);

    final (double, double)? from = ping.from;
    if (from != null) {
      _paintArc(canvas, _position(from.$1, from.$2), center, placed, opacity);
      final bool isTravelling = age < PingBoard.arcDuration;
      if (placed.isLive && isTravelling && !reduceMotion) return;
    }

    final frame = PingFrame(
      ping: ping,
      center: center,
      color: color,
      size: ping.size ?? style.pingSize,
      rippleSize: style.rippleSize,
      ripple: _rippleAt(age, placed),
      opacity: opacity,
    );
    final PingPainter? pingPainter = style.pingPainter;
    pingPainter == null
        ? frame.paintDefault(canvas)
        : pingPainter(canvas, frame);
    _paintLabel(canvas, size, placed, frame);
  }

  Offset _position(double lat, double lng) => MatrixUtils.transformPoint(
    transformation.value,
    projection.toOffset(lat, lng),
  );

  double _opacityAt(Duration age, PlacedPing placed) {
    if (!placed.isLive) return 1;
    final Duration left = PingBoard.lifetimeOf(placed.ping) - age;
    final double appearing = age.inMicroseconds / _fadeIn.inMicroseconds;
    final double fading = left.inMicroseconds / _fadeOut.inMicroseconds;
    return min(appearing, fading).clamp(0.0, 1.0);
  }

  double? _rippleAt(Duration age, PlacedPing placed) {
    final Ping ping = placed.ping;
    if (!ping.pulse) return null;
    if (reduceMotion) return 0.5;

    final int arc = ping.from == null
        ? 0
        : PingBoard.arcDuration.inMicroseconds;
    final int ripple = max(1, style.rippleDuration.inMicroseconds);
    if (!placed.isLive) {
      final int elapsed = age.inMicroseconds % (arc + ripple) - arc;
      return elapsed < 0 ? null : elapsed / ripple;
    }
    final int elapsed = age.inMicroseconds - arc;
    final bool isFirst = elapsed < ripple;
    final int rippleEnd = (elapsed ~/ ripple + 1) * ripple;
    final bool hasTime = rippleEnd <= ping.duration.inMicroseconds;
    return isFirst || hasTime ? elapsed % ripple / ripple : null;
  }

  void _paintArc(
    Canvas canvas,
    Offset start,
    Offset end,
    PlacedPing placed,
    double opacity,
  ) {
    final int age = (board.now - placed.placedAt).inMicroseconds;
    final int travel = PingBoard.arcDuration.inMicroseconds;
    final num cycle = travel + max(1, style.rippleDuration.inMicroseconds);
    final double head = (placed.isLive ? age : age % cycle) / travel;
    final arc = _Arc(start, end);
    final Color color = placed.ping.color ?? style.pingColor;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = style.arcWidth
      ..color = color.withValues(alpha: 0.35 * opacity);

    final double drawnEnd = placed.isLive && !reduceMotion ? min(1, head) : 1.0;
    canvas.drawPath(arc.between(0, drawnEnd), paint);
    if (reduceMotion || head - _cometLength >= 1) return;
    canvas.drawPath(
      arc.between(max(0, head - _cometLength), min(1, head)),
      paint..color = color.withValues(alpha: opacity),
    );
  }

  void _paintLabel(
    Canvas canvas,
    Size size,
    PlacedPing placed,
    PingFrame frame,
  ) {
    final String? label = placed.ping.label;
    if (label == null || frame.opacity == 0) return;
    final TextPainter painter = placed.labelPainter ??= TextPainter(
      text: TextSpan(text: label, style: labelStyle),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();

    final double gap = frame.size / 2 + _labelGap;
    final bool fitsRight = frame.center.dx + gap + painter.width <= size.width;
    final offset = Offset(
      fitsRight ? frame.center.dx + gap : frame.center.dx - gap - painter.width,
      frame.center.dy - painter.height / 2,
    );
    if (frame.opacity == 1) {
      painter.paint(canvas, offset);
      return;
    }
    canvas.saveLayer(
      offset & painter.size,
      Paint()..color = Color.fromRGBO(0, 0, 0, frame.opacity),
    );
    painter.paint(canvas, offset);
    canvas.restore();
  }

  /// The ping nearest to [position], or null when none is within reach.
  Ping? pingAt(Offset position) {
    const reach = 24.0;
    Ping? nearest;
    var nearestDistance = reach;
    for (final Ping ping in board.placed.map((placed) => placed.ping)) {
      final double distance =
          (_position(ping.lat, ping.lng) - position).distance;
      if (distance <= nearestDistance) {
        nearest = ping;
        nearestDistance = distance;
      }
    }
    return nearest;
  }

  @override
  bool shouldRepaint(PingsPainter oldDelegate) =>
      oldDelegate.projection != projection ||
      oldDelegate.style != style ||
      oldDelegate.labelStyle != labelStyle ||
      oldDelegate.reduceMotion != reduceMotion;
}

/// A quadratic curve that bends upwards between two points.
class _Arc {
  _Arc(this.start, this.end) : control = _controlFor(start, end);

  final Offset start;
  final Offset end;
  final Offset control;

  static Offset _controlFor(Offset start, Offset end) {
    final Offset delta = end - start;
    final normal = delta.dx >= 0
        ? Offset(delta.dy, -delta.dx)
        : Offset(-delta.dy, delta.dx);
    return (start + end) / 2 + normal * 0.3;
  }

  Path between(double from, double to) {
    final Offset first = _pointAt(from);
    final Offset last = _pointAt(to);
    final Offset bend = Offset.lerp(
      Offset.lerp(start, control, from),
      Offset.lerp(control, end, from),
      to,
    )!;
    return Path()
      ..moveTo(first.dx, first.dy)
      ..quadraticBezierTo(bend.dx, bend.dy, last.dx, last.dy);
  }

  Offset _pointAt(double t) => Offset.lerp(
    Offset.lerp(start, control, t),
    Offset.lerp(control, end, t),
    t,
  )!;
}
