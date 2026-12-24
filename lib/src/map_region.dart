/// The part of the world a map shows, as latitude and longitude limits.
class MapRegion {
  /// Shows the area between the given limits, in degrees.
  const MapRegion({
    required this.south,
    required this.west,
    required this.north,
    required this.east,
  }) : assert(south < north, "south must be below north"),
       assert(west < east, "west must be left of east");

  /// Every continent except Antarctica.
  static const world = MapRegion(south: -56, west: -180, north: 84, east: 180);

  /// Africa.
  static const africa = MapRegion(south: -36, west: -20, north: 38, east: 53);

  /// Asia.
  static const asia = MapRegion(south: -11, west: 25, north: 56, east: 150);

  /// Europe, up to the Urals.
  static const europe = MapRegion(south: 34, west: -25, north: 71, east: 45);

  /// North and Central America.
  static const northAmerica = MapRegion(
    south: 7,
    west: -168,
    north: 74,
    east: -52,
  );

  /// South America.
  static const southAmerica = MapRegion(
    south: -56,
    west: -82,
    north: 13,
    east: -34,
  );

  /// Australia, New Zealand and the western Pacific.
  static const oceania = MapRegion(south: -48, west: 110, north: 2, east: 180);

  /// Southern limit in degrees.
  final double south;

  /// Western limit in degrees.
  final double west;

  /// Northern limit in degrees.
  final double north;

  /// Eastern limit in degrees.
  final double east;

  @override
  bool operator ==(Object other) =>
      other is MapRegion &&
      other.south == south &&
      other.west == west &&
      other.north == north &&
      other.east == east;

  @override
  int get hashCode => Object.hash(south, west, north, east);
}
