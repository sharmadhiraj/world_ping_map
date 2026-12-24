import 'package:material_ui/material_ui.dart';
import 'package:world_ping_map/world_ping_map.dart';

import "feature_card.dart";

const _amber = Color(0xFFF59E0B);

List<FeatureCard> featureCards(BuildContext context) => [
  FeatureCard(
    title: "Ping by country code",
    code:
        "WorldPingMap(pings: [\n  Ping.country(\"NP\", label: \"Nepal\"),\n])",
    map: WorldPingMap(
      pings: [
        Ping.country("NP", label: "Nepal"),
        Ping.country("BR", label: "Brazil"),
        Ping.country("CA", label: "Canada"),
      ],
    ),
  ),
  const FeatureCard(
    title: "Arcs between places",
    code: "Ping(35.7, 139.7,\n  from: (37.8, -122.4),\n)",
    map: WorldPingMap(
      pings: [
        Ping(35.7, 139.7, from: (52.5, 13.4), color: _amber),
        Ping(-33.9, 18.4, from: (52.5, 13.4), color: _amber),
        Ping(40.7, -74, from: (52.5, 13.4), color: _amber),
      ],
    ),
  ),
  const FeatureCard(
    title: "Any widget as a marker",
    code: "MapMarker(48.9, 2.4,\n  child: Icon(Icons.location_pin),\n)",
    map: WorldPingMap(
      region: MapRegion.europe,
      style: PingMapStyle(land: LandStyle.solid),
      markers: [
        MapMarker(
          48.9,
          2.4,
          alignment: Alignment.bottomCenter,
          child: Icon(Icons.location_pin, color: _amber, size: 32),
        ),
        MapMarker(
          41.9,
          12.5,
          alignment: Alignment.bottomCenter,
          child: Icon(Icons.location_pin, color: _amber, size: 32),
        ),
      ],
    ),
  ),
  const FeatureCard(
    title: "Any widget as the background",
    code: "WorldPingMap(\n  background: DecoratedBox(...),\n)",
    map: WorldPingMap(
      background: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3A8A), Color(0xFF7C3AED)],
          ),
        ),
      ),
      pings: [Ping(19.1, 72.9), Ping(-23.6, -46.6), Ping(6.5, 3.4)],
      style: PingMapStyle(
        landColor: Color(0x66FFFFFF),
        pingColor: Color(0xFFFDE047),
      ),
    ),
  ),
  const FeatureCard(
    title: "Draw pings your way",
    code: "PingMapStyle(\n  pingPainter: (canvas, frame) {...},\n)",
    map: WorldPingMap(
      pings: [Ping(34, -118.2), Ping(-6.2, 106.8), Ping(59.3, 18.1)],
      style: PingMapStyle(
        land: LandStyle.solid,
        pingColor: Color(0xFFF43F5E),
        pingPainter: _paintDiamond,
      ),
    ),
  ),
  const FeatureCard(
    title: "Fill the space",
    code: "WorldPingMap(\n  fit: BoxFit.cover,\n)",
    map: WorldPingMap(
      fit: BoxFit.cover,
      region: MapRegion.asia,
      pings: [Ping(27.7, 85.3), Ping(35.7, 139.7), Ping(1.4, 103.8)],
      style: PingMapStyle(dotSpacing: 9, dotSize: 6),
    ),
  ),
];

void _paintDiamond(Canvas canvas, PingFrame frame) {
  final double ripple = frame.ripple ?? 0;
  canvas
    ..save()
    ..translate(frame.center.dx, frame.center.dy)
    ..rotate(0.785 + ripple * 1.571)
    ..drawRect(
      Rect.fromCircle(center: Offset.zero, radius: 4 + 14 * ripple),
      Paint()
        ..color = frame.color.withValues(alpha: 1 - ripple)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    )
    ..drawRect(
      Rect.fromCircle(center: Offset.zero, radius: 4),
      Paint()..color = frame.color,
    )
    ..restore();
}
