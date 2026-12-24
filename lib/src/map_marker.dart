import "package:flutter/widgets.dart";

/// Any widget placed on the map. It keeps its size when the map zooms.
class MapMarker {
  /// Places [child] at a latitude and longitude in degrees.
  const MapMarker(
    this.lat,
    this.lng, {
    required this.child,
    this.alignment = Alignment.center,
  });

  /// Latitude in degrees.
  final double lat;

  /// Longitude in degrees.
  final double lng;

  /// The widget to show.
  final Widget child;

  /// The part of [child] that sits on the point, such as
  /// [Alignment.bottomCenter] for a pin.
  final Alignment alignment;
}
