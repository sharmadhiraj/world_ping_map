import "dart:convert";
import "dart:math";
import "dart:typed_data";
import "dart:ui";

import "data/land_data.dart";
import "map_projection.dart";

/// The coastlines, decoded once and kept in projected (plane) coordinates.
class Land {
  Land._(this._rings);

  static final Land instance = Land._(_decodeRings());

  /// One list per coastline, as x and y pairs.
  final List<Float32List> _rings;

  late final Path path = _buildPath();

  Path _buildPath() {
    final path = Path()..fillType = PathFillType.evenOdd;
    for (final Float32List ring in _rings) {
      path.addPolygon([
        for (var i = 0; i < ring.length; i += 2) Offset(ring[i], ring[i + 1]),
      ], true);
    }
    return path;
  }

  /// Centers of evenly spaced dots that fall on land, as x and y pairs.
  ///
  /// Walks each coast once to find where it crosses the dot rows, then fills
  /// between the crossings, so the cost does not grow with dots times points.
  Float32List dots(MapProjection projection, Size size, double spacing) {
    final double rowHeight = spacing * sqrt(3) / 2;
    final List<List<double>> crossings = _rowCrossings(
      projection,
      size,
      rowHeight,
    );
    final dots = <double>[];
    for (var row = 0; row < crossings.length; row++) {
      final List<double> edges = crossings[row]..sort();
      final shift = row.isEven ? 0.25 : 0.75;
      final double y = (row + 0.5) * rowHeight;
      for (var i = 0; i + 1 < edges.length; i += 2) {
        final int first = max(0, (edges[i] / spacing - shift).ceil());
        final double end = min(edges[i + 1], size.width);
        for (double x = (first + shift) * spacing; x < end; x += spacing) {
          dots
            ..add(x)
            ..add(y);
        }
      }
    }
    return Float32List.fromList(dots);
  }

  List<List<double>> _rowCrossings(
    MapProjection projection,
    Size size,
    double rowHeight,
  ) {
    final List<List<double>> rows = List.generate(
      (size.height / rowHeight).floor(),
      (_) => <double>[],
    );
    final double scale = projection.scale;
    final Offset origin = projection.origin;
    for (final Float32List ring in _rings) {
      double fromX = ring[ring.length - 2] * scale + origin.dx;
      double fromY = ring[ring.length - 1] * scale + origin.dy;
      for (var i = 0; i < ring.length; i += 2) {
        final double toX = ring[i] * scale + origin.dx;
        final double toY = ring[i + 1] * scale + origin.dy;
        final int first = max(0, (min(fromY, toY) / rowHeight - 0.5).ceil());
        final int end = min(
          rows.length,
          (max(fromY, toY) / rowHeight - 0.5).ceil(),
        );
        for (var row = first; row < end; row++) {
          final double y = (row + 0.5) * rowHeight;
          rows[row].add(fromX + (toX - fromX) * (y - fromY) / (toY - fromY));
        }
        fromX = toX;
        fromY = toY;
      }
    }
    return rows;
  }

  static List<Float32List> _decodeRings() {
    final Uint8List bytes = base64Decode(landData);
    var position = 0;

    int readVarint() {
      var value = 0;
      var shift = 0;
      while (true) {
        final int byte = bytes[position++];
        value |= (byte & 0x7f) << shift;
        if (byte < 0x80) return value;
        shift += 7;
      }
    }

    int readDelta() {
      final int value = readVarint();
      return value.isEven ? value ~/ 2 : -(value + 1) ~/ 2;
    }

    final rings = <Float32List>[];
    while (position < bytes.length) {
      final ring = Float32List(readVarint() * 2);
      var x = 0;
      var y = 0;
      for (var i = 0; i < ring.length; i += 2) {
        x += readDelta();
        y += readDelta();
        final Offset point = projectToPlane(
          y / landUnitsPerDegree,
          x / landUnitsPerDegree,
        );
        ring[i] = point.dx;
        ring[i + 1] = point.dy;
      }
      rings.add(ring);
    }
    return rings;
  }
}
