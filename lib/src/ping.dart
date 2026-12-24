import "dart:ui";

import "country_location.dart";

/// A point on the map.
class Ping {
  /// A ping at a latitude and longitude in degrees.
  const Ping(
    this.lat,
    this.lng, {
    this.color,
    this.size,
    this.label,
    this.from,
    this.pulse = true,
    this.duration = const Duration(milliseconds: 2600),
    this.data,
  }) : assert(lat >= -90 && lat <= 90, "lat must be from -90 to 90"),
       assert(lng >= -180 && lng <= 180, "lng must be from -180 to 180");

  /// A ping in the middle of a country, for when only the country is known.
  ///
  /// [code] is an ISO 3166-1 alpha-2 code such as `NP`. Throws an
  /// [ArgumentError] when it is unknown; check with [countryLocation] first,
  /// or send it with `PingController.pingCountry`, which skips unknown codes.
  factory Ping.country(
    String code, {
    Color? color,
    double? size,
    String? label,
    (double, double)? from,
    bool pulse = true,
    Duration duration = const Duration(milliseconds: 2600),
    Object? data,
  }) {
    final (double, double)? location = countryLocation(code);
    if (location == null) {
      throw ArgumentError.value(code, "code", "Unknown country code");
    }
    return Ping(
      location.$1,
      location.$2,
      color: color,
      size: size,
      label: label,
      from: from,
      pulse: pulse,
      duration: duration,
      data: data,
    );
  }

  /// Latitude in degrees.
  final double lat;

  /// Longitude in degrees.
  final double lng;

  /// Color of the dot, ripple and arc. Defaults to the style's ping color.
  final Color? color;

  /// Dot diameter in logical pixels. Defaults to the style's ping size.
  final double? size;

  /// Text shown next to the dot.
  final String? label;

  /// Origin as `(lat, lng)`. An arc travels from it before the ping lands.
  final (double, double)? from;

  /// Whether the dot sends out ripples.
  final bool pulse;

  /// How long a live ping stays. Not used for pings in `WorldPingMap.pings`,
  /// which stay until they are removed from the list.
  final Duration duration;

  /// Anything you want back in `WorldPingMap.onPingTap`.
  final Object? data;
}
