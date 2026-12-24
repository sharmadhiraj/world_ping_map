import "dart:math";
import "dart:ui";

import "package:flutter/painting.dart" show BoxFit;

import "map_region.dart";

const _maxLatitude = 89.0;

/// Miller cylindrical projection, y pointing down, in radians.
Offset projectToPlane(double lat, double lng) {
  final double phi = lat.clamp(-_maxLatitude, _maxLatitude) * pi / 180;
  return Offset(lng * pi / 180, -1.25 * log(tan(pi / 4 + 0.4 * phi)));
}

/// Places a [MapRegion] inside a widget of a given size.
class MapProjection {
  const MapProjection._(this.scale, this.origin);

  factory MapProjection.fit(MapRegion region, Size size, BoxFit fit) {
    final Rect bounds = _planeBounds(region);
    final double widthScale = size.width / bounds.width;
    final double heightScale = size.height / bounds.height;
    final double scale = switch (fit) {
      BoxFit.cover => max(widthScale, heightScale),
      BoxFit.fitWidth => widthScale,
      BoxFit.fitHeight => heightScale,
      _ => min(widthScale, heightScale),
    };
    return MapProjection._(
      scale,
      size.center(Offset.zero) - bounds.center * scale,
    );
  }

  final double scale;
  final Offset origin;

  static Rect _planeBounds(MapRegion region) => Rect.fromPoints(
    projectToPlane(region.north, region.west),
    projectToPlane(region.south, region.east),
  );

  static double aspectRatioOf(MapRegion region) {
    final Rect bounds = _planeBounds(region);
    return bounds.width / bounds.height;
  }

  Offset toOffset(double lat, double lng) =>
      origin + projectToPlane(lat, lng) * scale;

  (double, double) toLatLng(Offset offset) {
    final Offset plane = (offset - origin) / scale;
    final double phi = 2.5 * (atan(exp(-0.8 * plane.dy)) - pi / 4);
    return (
      (phi * 180 / pi).clamp(-90.0, 90.0),
      (plane.dx * 180 / pi).clamp(-180.0, 180.0),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MapProjection && other.scale == scale && other.origin == origin;

  @override
  int get hashCode => Object.hash(scale, origin);
}
