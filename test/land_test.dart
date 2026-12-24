import "dart:typed_data";
import "dart:ui";

import "package:flutter/painting.dart" show BoxFit;
import "package:flutter_test/flutter_test.dart";
import "package:world_ping_map/src/land.dart";
import "package:world_ping_map/src/map_projection.dart";
import "package:world_ping_map/world_ping_map.dart";

const Size mapSize = Size(800, 394);

void main() {
  final MapProjection world = MapProjection.fit(
    MapRegion.world,
    mapSize,
    BoxFit.contain,
  );

  bool isLand(double lat, double lng) =>
      Land.instance.path.contains(projectToPlane(lat, lng));

  test("land covers continents and leaves seas and lakes out", () {
    expect(isLand(27.7, 85.3), isTrue, reason: "Kathmandu");
    expect(isLand(39.7, -105), isTrue, reason: "Denver");
    expect(isLand(-25, 134), isTrue, reason: "Australia");
    expect(isLand(0, -30), isFalse, reason: "Atlantic");
    expect(isLand(42, 51), isFalse, reason: "Caspian Sea");
  });

  test("dots match the land shape and stay inside the map", () {
    final Float32List dots = Land.instance.dots(world, mapSize, 6);
    var onLand = 0;
    for (var i = 0; i < dots.length; i += 2) {
      expect(dots[i], inInclusiveRange(0, mapSize.width));
      expect(dots[i + 1], inInclusiveRange(0, mapSize.height));
      final Offset plane =
          (Offset(dots[i], dots[i + 1]) - world.origin) / world.scale;
      if (Land.instance.path.contains(plane)) onLand++;
    }
    expect(dots.length ~/ 2, greaterThan(2000));
    expect(onLand / (dots.length ~/ 2), greaterThan(0.99));
  });

  test("dots stay the same distance apart at every map size", () {
    int dotsAt(double width) {
      final size = Size(width, width / 2);
      final MapProjection projection = MapProjection.fit(
        MapRegion.world,
        size,
        BoxFit.contain,
      );
      return Land.instance.dots(projection, size, 6).length;
    }

    expect(dotsAt(1600) / dotsAt(800), closeTo(4, 0.3));
  });

  test("projection round trips", () {
    final (double lat, double lng) = world.toLatLng(world.toOffset(27.7, 85.3));
    expect(lat, closeTo(27.7, 0.001));
    expect(lng, closeTo(85.3, 0.001));
  });

  test("cover fills the widget and contain fits inside it", () {
    const square = Size(300, 300);
    double widthWith(BoxFit fit) {
      final MapProjection projection = MapProjection.fit(
        MapRegion.world,
        square,
        fit,
      );
      return projection.toOffset(0, 180).dx - projection.toOffset(0, -180).dx;
    }

    expect(widthWith(BoxFit.contain), closeTo(300, 0.01));
    expect(widthWith(BoxFit.cover), greaterThan(600));
  });

  test("dot layout is fast enough to run on every resize", () {
    Land.instance.dots(world, mapSize, 6);
    final Stopwatch stopwatch = Stopwatch()..start();
    for (var i = 0; i < 20; i++) {
      Land.instance.dots(world, mapSize, 6);
    }
    expect(stopwatch.elapsedMilliseconds / 20, lessThan(16));
  });
}
