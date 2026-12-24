import "package:flutter/scheduler.dart";
import "package:flutter/widgets.dart";

import "land_painter.dart";
import "map_marker.dart";
import "map_projection.dart";
import "map_region.dart";
import "ping.dart";
import "ping_board.dart";
import "ping_controller.dart";
import "ping_map_style.dart";
import "pings_painter.dart";

const _fallbackWidth = 320.0;
const _defaultForeground = Color(0xFF64748B);

/// A light, offline world map that shows pings.
///
/// Put pings that stay in [pings], and send live ones through [controller]:
///
/// ```dart
/// final controller = PingController();
///
/// WorldPingMap(controller: controller);
///
/// controller.ping(27.7, 85.3);
/// ```
///
/// The map fills the space it is given. Where the height is unlimited, such as
/// in a list, it takes the natural height for its width.
class WorldPingMap extends StatefulWidget {
  /// Creates a map.
  const WorldPingMap({
    super.key,
    this.controller,
    this.pings = const [],
    this.markers = const [],
    this.background,
    this.style = const PingMapStyle(),
    this.region = MapRegion.world,
    this.fit = BoxFit.contain,
    this.interactive = false,
    this.maxZoom = 8,
    this.onPingTap,
    this.onTap,
    this.semanticLabel = "World map",
  }) : assert(maxZoom >= 1, "maxZoom must be at least 1");

  /// Sends live pings that ripple and fade out.
  final PingController? controller;

  /// Pings that stay on the map.
  final List<Ping> pings;

  /// Widgets placed on the map, above the pings.
  final List<MapMarker> markers;

  /// Any widget behind the land, such as a gradient, an image or a grid.
  ///
  /// It fills the map and zooms with it. For a plain color use
  /// [PingMapStyle.backgroundColor].
  final Widget? background;

  /// Colors and sizes.
  final PingMapStyle style;

  /// The part of the world to show.
  final MapRegion region;

  /// How [region] fits the widget: [BoxFit.contain] shows all of it,
  /// [BoxFit.cover] fills the widget and may crop it.
  final BoxFit fit;

  /// Whether the map can be dragged and zoomed.
  final bool interactive;

  /// The closest zoom when [interactive] is true.
  final double maxZoom;

  /// Called with the ping nearest to a tap.
  final ValueChanged<Ping>? onPingTap;

  /// Called with the latitude and longitude of a tap that hits no ping.
  final void Function(double lat, double lng)? onTap;

  /// What screen readers say for the map.
  final String semanticLabel;

  @override
  State<WorldPingMap> createState() => _WorldPingMapState();
}

class _WorldPingMapState extends State<WorldPingMap>
    with SingleTickerProviderStateMixin
    implements PingReceiver {
  final PingBoard _board = PingBoard();
  final TransformationController _transformation = TransformationController();
  late final Ticker _ticker = createTicker(_onTick);
  Duration _tickerStartedAt = Duration.zero;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _board.setFixed(widget.pings);
    widget.controller?.connect(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _board.resetLabels();
    _updateTicker();
  }

  @override
  void didUpdateWidget(WorldPingMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.disconnect(this);
      widget.controller?.connect(this);
    }
    if (oldWidget.pings != widget.pings) _board.setFixed(widget.pings);
    if (oldWidget.style.labelStyle != widget.style.labelStyle) {
      _board.resetLabels();
    }
    if (oldWidget.region != widget.region || !widget.interactive) {
      _transformation.value = Matrix4.identity();
    }
    _updateTicker();
  }

  @override
  void dispose() {
    widget.controller?.disconnect(this);
    _ticker.dispose();
    _transformation.dispose();
    _board.dispose();
    super.dispose();
  }

  @override
  void receive(Ping ping) {
    _board.addLive(ping, limit: widget.controller!.maxPings);
    _updateTicker();
  }

  @override
  void clearLive() {
    _board.clearLive();
    _updateTicker();
  }

  void _onTick(Duration elapsed) {
    _board.advanceTo(_tickerStartedAt + elapsed);
    _updateTicker();
  }

  /// Runs the ticker only while something moves, so an idle map costs nothing.
  void _updateTicker() {
    final bool isMoving =
        _board.hasLive || (_board.hasPulsing && !_reduceMotion);
    if (isMoving == _ticker.isActive) return;
    if (isMoving) {
      _tickerStartedAt = _board.now;
      _ticker.start();
    } else {
      _ticker.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final Size size = _sizeFor(constraints);
          return SizedBox.fromSize(
            size: size,
            child: size.isEmpty ? null : _buildMap(context, size),
          );
        },
      ),
    );
  }

  Size _sizeFor(BoxConstraints constraints) {
    final double aspectRatio = MapProjection.aspectRatioOf(widget.region);
    if (constraints.hasBoundedWidth && constraints.hasBoundedHeight) {
      return constraints.biggest;
    }
    if (constraints.hasBoundedHeight) {
      final double height = constraints.maxHeight;
      return constraints.constrain(Size(height * aspectRatio, height));
    }
    final double width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : _fallbackWidth;
    return constraints.constrain(Size(width, width / aspectRatio));
  }

  Widget _buildMap(BuildContext context, Size size) {
    final projection = MapProjection.fit(widget.region, size, widget.fit);
    final Color foreground = IconTheme.of(context).color ?? _defaultForeground;
    final PingsPainter pingsPainter = _createPingsPainter(
      context,
      projection,
      foreground,
    );
    return _buildTapArea(
      projection: projection,
      pingsPainter: pingsPainter,
      child: ClipRect(
        child: Stack(
          alignment: Alignment.topLeft,
          children: [
            _buildBase(projection, size, foreground),
            IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(size: size, painter: pingsPainter),
              ),
            ),
            for (final marker in widget.markers)
              _buildMarker(marker, projection),
          ],
        ),
      ),
    );
  }

  PingsPainter _createPingsPainter(
    BuildContext context,
    MapProjection projection,
    Color foreground,
  ) => PingsPainter(
    board: _board,
    projection: projection,
    transformation: _transformation,
    style: widget.style,
    labelStyle: TextStyle(
      color: foreground,
      fontSize: 12,
      fontWeight: FontWeight.w500,
    ).merge(widget.style.labelStyle),
    textScaler: MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
    textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
    reduceMotion: _reduceMotion,
  );

  Widget _buildTapArea({
    required MapProjection projection,
    required PingsPainter pingsPainter,
    required Widget child,
  }) {
    if (widget.onPingTap == null && widget.onTap == null) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapUp: (details) {
        final Offset position = details.localPosition;
        final Ping? ping = widget.onPingTap == null
            ? null
            : pingsPainter.pingAt(position);
        if (ping != null) {
          widget.onPingTap!(ping);
          return;
        }
        final (double lat, double lng) = projection.toLatLng(
          _transformation.toScene(position),
        );
        widget.onTap?.call(lat, lng);
      },
      child: child,
    );
  }

  Widget _buildBase(MapProjection projection, Size size, Color foreground) {
    final Widget land = _buildLand(projection, size, foreground);
    final Widget? background = widget.background;
    final Widget layers = background == null
        ? land
        : Stack(
            alignment: Alignment.topLeft,
            children: [
              Positioned.fill(child: background),
              land,
            ],
          );
    return SizedBox.fromSize(
      size: size,
      child: ColoredBox(
        color: widget.style.backgroundColor ?? const Color(0x00000000),
        child: widget.interactive
            ? InteractiveViewer(
                transformationController: _transformation,
                minScale: 1,
                maxScale: widget.maxZoom,
                child: layers,
              )
            : layers,
      ),
    );
  }

  Widget _buildLand(MapProjection projection, Size size, Color foreground) {
    return RepaintBoundary(
      child: CustomPaint(
        size: size,
        isComplex: true,
        painter: LandPainter(
          projection: projection,
          style: widget.style,
          color: widget.style.landColor ?? foreground.withValues(alpha: 0.2),
        ),
      ),
    );
  }

  Widget _buildMarker(MapMarker marker, MapProjection projection) {
    return ValueListenableBuilder<Matrix4>(
      valueListenable: _transformation,
      child: FractionalTranslation(
        translation: Offset(
          -(marker.alignment.x + 1) / 2,
          -(marker.alignment.y + 1) / 2,
        ),
        child: marker.child,
      ),
      builder: (context, matrix, child) {
        final Offset position = MatrixUtils.transformPoint(
          matrix,
          projection.toOffset(marker.lat, marker.lng),
        );
        return Positioned(left: position.dx, top: position.dy, child: child!);
      },
    );
  }
}
