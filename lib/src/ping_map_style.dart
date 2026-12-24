import "package:flutter/widgets.dart";

import "ping_frame.dart";

/// How land is drawn.
enum LandStyle {
  /// Evenly spaced dots.
  dots,

  /// Filled shapes.
  solid,

  /// Nothing, for a map of your own in `WorldPingMap.background`.
  none,
}

/// Colors and sizes of a map. Every value has a default.
class PingMapStyle {
  /// Creates a style.
  const PingMapStyle({
    this.land = LandStyle.dots,
    this.landColor,
    this.backgroundColor,
    this.dotSpacing = 4,
    this.dotSize = 2.4,
    this.coastColor,
    this.coastWidth = 0.6,
    this.pingColor = const Color(0xFF10B981),
    this.pingSize = 6,
    this.rippleSize = 44,
    this.rippleDuration = const Duration(seconds: 2),
    this.arcWidth = 1.5,
    this.labelStyle,
    this.pingPainter,
  }) : assert(dotSpacing > 0, "dotSpacing must be positive");

  /// How land is drawn.
  final LandStyle land;

  /// Land color. Defaults to a faint tint of the surrounding icon color, so it
  /// follows light and dark themes.
  final Color? landColor;

  /// Color behind the land. Defaults to none.
  final Color? backgroundColor;

  /// Distance between dots in logical pixels, the same at every map size.
  final double dotSpacing;

  /// Dot diameter in logical pixels.
  final double dotSize;

  /// Coastline color for [LandStyle.solid]. Defaults to no coastline.
  final Color? coastColor;

  /// Coastline width in logical pixels.
  final double coastWidth;

  /// Color of pings that do not set their own.
  final Color pingColor;

  /// Dot diameter of pings that do not set their own size.
  final double pingSize;

  /// Diameter a ripple grows to.
  final double rippleSize;

  /// Time one ripple takes.
  final Duration rippleDuration;

  /// Width of the line drawn for pings with an origin.
  final double arcWidth;

  /// Text style of ping labels, merged over the default.
  final TextStyle? labelStyle;

  /// Draws pings in place of the default dot and ripple.
  final PingPainter? pingPainter;

  @override
  bool operator ==(Object other) =>
      other is PingMapStyle &&
      other.land == land &&
      other.landColor == landColor &&
      other.backgroundColor == backgroundColor &&
      other.dotSpacing == dotSpacing &&
      other.dotSize == dotSize &&
      other.coastColor == coastColor &&
      other.coastWidth == coastWidth &&
      other.pingColor == pingColor &&
      other.pingSize == pingSize &&
      other.rippleSize == rippleSize &&
      other.rippleDuration == rippleDuration &&
      other.arcWidth == arcWidth &&
      other.labelStyle == labelStyle &&
      other.pingPainter == pingPainter;

  @override
  int get hashCode => Object.hash(
    land,
    landColor,
    backgroundColor,
    dotSpacing,
    dotSize,
    coastColor,
    coastWidth,
    pingColor,
    pingSize,
    rippleSize,
    rippleDuration,
    arcWidth,
    labelStyle,
    pingPainter,
  );
}
