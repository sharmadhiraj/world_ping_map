import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:world_ping_map/world_ping_map.dart";

const Size mapSize = Size(600, 300);

/// Counts the pings painted in the last frame through a custom painter.
class PaintLog {
  final List<PingFrame> frames = [];

  void record(Canvas canvas, PingFrame frame) => frames.add(frame);
}

Widget host(Widget map, {bool disableAnimations = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: disableAnimations),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox.fromSize(size: mapSize, child: map),
    ),
  ),
);

void main() {
  late PaintLog log;
  late PingController controller;

  setUp(() {
    log = PaintLog();
    controller = PingController(maxPings: 3);
  });

  PingMapStyle style() => PingMapStyle(pingPainter: log.record);

  int visiblePings() => log.frames.map((frame) => frame.ping).toSet().length;

  testWidgets("needs no app, theme or directionality above it", (tester) async {
    await tester.pumpWidget(
      Center(
        child: WorldPingMap(
          pings: const [Ping(27.7, 85.3, label: "Kathmandu", pulse: false)],
          markers: const [
            MapMarker(0, 0, child: SizedBox.square(dimension: 8)),
          ],
          controller: controller,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets("live ping appears, fades out and stops the ticker", (
    tester,
  ) async {
    await tester.pumpWidget(
      host(WorldPingMap(controller: controller, style: style())),
    );
    expect(tester.binding.hasScheduledFrame, isFalse);

    controller.ping(27.7, 85.3);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(visiblePings(), 1);
    expect(log.frames.last.opacity, 1);

    log.frames.clear();
    await tester.pumpAndSettle();
    log.frames.clear();
    await tester.pump(const Duration(seconds: 1));
    expect(log.frames, isEmpty);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets("pings sent before the map appears are shown", (tester) async {
    controller.pingCountry("NP");
    await tester.pumpWidget(
      host(WorldPingMap(controller: controller, style: style())),
    );
    expect(visiblePings(), 1);
    await tester.pumpAndSettle();
  });

  testWidgets("keeps at most maxPings, newest first to stay", (tester) async {
    await tester.pumpWidget(
      host(WorldPingMap(controller: controller, style: style())),
    );
    for (var i = 0; i < 5; i++) {
      controller.ping(0, i * 10, data: i);
    }
    log.frames.clear();
    await tester.pump();
    expect(log.frames.map((frame) => frame.ping.data).toSet(), {2, 3, 4});
    await tester.pumpAndSettle();
  });

  testWidgets("clear removes live pings and leaves fixed ones", (tester) async {
    await tester.pumpWidget(
      host(
        WorldPingMap(
          controller: controller,
          pings: const [Ping(0, 0, pulse: false)],
          style: style(),
        ),
      ),
    );
    controller
      ..ping(10, 10)
      ..clear();
    log.frames.clear();
    await tester.pump();
    expect(visiblePings(), 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets("fixed pings stay and ripple", (tester) async {
    await tester.pumpWidget(
      host(WorldPingMap(pings: const [Ping(0, 0)], style: style())),
    );
    await tester.pump(const Duration(seconds: 30));
    log.frames.clear();
    await tester.pump(const Duration(milliseconds: 100));
    expect(log.frames.single.opacity, 1);
    expect(log.frames.single.ripple, isNotNull);
  });

  testWidgets("ping with an origin lands after its arc", (tester) async {
    await tester.pumpWidget(
      host(WorldPingMap(controller: controller, style: style())),
    );
    controller.ping(27.7, 85.3, from: (40.7, -74));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(log.frames, isEmpty);
    await tester.pump(const Duration(milliseconds: 500));
    expect(visiblePings(), 1);
    await tester.pumpAndSettle();
  });

  testWidgets("reduced motion shows pings without animating", (tester) async {
    await tester.pumpWidget(
      host(
        WorldPingMap(
          controller: controller,
          pings: const [Ping(0, 0)],
          style: style(),
        ),
        disableAnimations: true,
      ),
    );
    expect(log.frames.last.ripple, 0.5);
    expect(tester.binding.hasScheduledFrame, isFalse);
    controller.ping(10, 10);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets("taps report the ping, or the place when none is hit", (
    tester,
  ) async {
    Ping? tappedPing;
    (double, double)? tappedPlace;
    await tester.pumpWidget(
      host(
        WorldPingMap(
          pings: const [Ping(0, 0, pulse: false, data: "center")],
          style: style(),
          onPingTap: (ping) => tappedPing = ping,
          onTap: (lat, lng) => tappedPlace = (lat, lng),
        ),
      ),
    );
    final Offset topLeft = tester.getTopLeft(find.byType(WorldPingMap));
    final Offset pingCenter = log.frames.last.center;

    await tester.tapAt(topLeft + pingCenter + const Offset(5, 5));
    expect(tappedPing?.data, "center");
    expect(tappedPlace, isNull);

    await tester.tapAt(topLeft + pingCenter + const Offset(100, 0));
    expect(tappedPlace!.$1, closeTo(0, 0.01));
    expect(tappedPlace!.$2, closeTo(60, 2));
  });

  testWidgets("zooming moves pings and markers but keeps their size", (
    tester,
  ) async {
    const markerKey = Key("marker");
    await tester.pumpWidget(
      host(
        WorldPingMap(
          interactive: true,
          pings: const [Ping(60, 100, pulse: false)],
          markers: const [
            MapMarker(
              60,
              100,
              child: SizedBox.square(key: markerKey, dimension: 20),
            ),
          ],
          style: style(),
        ),
      ),
    );
    final Offset topLeft = tester.getTopLeft(find.byType(WorldPingMap));
    final Offset before = log.frames.last.center;
    final Offset middle = tester.getCenter(find.byType(WorldPingMap));
    final TestGesture first = await tester.startGesture(
      middle - const Offset(20, 0),
    );
    final TestGesture second = await tester.startGesture(
      middle + const Offset(20, 0),
    );
    await first.moveBy(const Offset(-30, 0));
    await second.moveBy(const Offset(30, 0));
    await tester.pump();
    await first.up();
    await second.up();
    await tester.pumpAndSettle();

    final PingFrame after = log.frames.last;
    expect((after.center - before).distance, greaterThan(20));
    expect(after.size, const PingMapStyle().pingSize);
    expect(tester.getSize(find.byKey(markerKey)), const Size(20, 20));
    final Offset markerCenter = tester.getCenter(find.byKey(markerKey));
    expect((markerCenter - topLeft - after.center).distance, lessThan(0.01));
  });

  testWidgets("background fills the map behind the pings", (tester) async {
    const Key backgroundKey = Key("background");
    await tester.pumpWidget(
      host(
        WorldPingMap(
          background: const SizedBox(key: backgroundKey),
          pings: const [Ping(0, 0, pulse: false)],
          style: PingMapStyle(land: LandStyle.none, pingPainter: log.record),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(backgroundKey)), mapSize);
    expect(visiblePings(), 1);
  });

  testWidgets("takes its natural height where height is unlimited", (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(child: WorldPingMap()),
      ),
    );
    final Size size = tester.getSize(find.byType(WorldPingMap));
    expect(size.width / size.height, closeTo(2.03, 0.05));
  });

  testWidgets("swapping the controller stops the old one", (tester) async {
    await tester.pumpWidget(
      host(WorldPingMap(controller: controller, style: style())),
    );
    await tester.pumpWidget(
      host(WorldPingMap(controller: PingController(), style: style())),
    );
    controller.ping(0, 0);
    log.frames.clear();
    await tester.pump();
    expect(log.frames, isEmpty);
  });

  testWidgets("screen readers get the label", (tester) async {
    await tester.pumpWidget(
      host(const WorldPingMap(semanticLabel: "Visitors now")),
    );
    expect(find.bySemanticsLabel("Visitors now"), findsOneWidget);
  });
}
