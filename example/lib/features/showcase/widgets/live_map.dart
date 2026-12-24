import "dart:async";

import 'package:material_ui/material_ui.dart';
import 'package:world_ping_map/world_ping_map.dart';

import "../../../data/live_orders.dart";

const _regions = <String, MapRegion>{
  "World": MapRegion.world,
  "Africa": MapRegion.africa,
  "Asia": MapRegion.asia,
  "Europe": MapRegion.europe,
  "North America": MapRegion.northAmerica,
  "South America": MapRegion.southAmerica,
  "Oceania": MapRegion.oceania,
};

/// Orders arriving live, with controls for the main map options.
class LiveMap extends StatefulWidget {
  const LiveMap({super.key});

  @override
  State<LiveMap> createState() => _LiveMapState();
}

class _LiveMapState extends State<LiveMap> with AutomaticKeepAliveClientMixin {
  final PingController _controller = PingController();
  late final StreamSubscription<City> _orders;
  LandStyle _land = LandStyle.dots;
  String _region = "World";
  bool _showsArcs = true;
  bool _showsLabels = false;
  bool _isInteractive = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _orders = liveOrders().listen(_showOrder);
  }

  @override
  void dispose() {
    _orders.cancel();
    super.dispose();
  }

  void _showOrder(City city) {
    _controller.ping(
      city.lat,
      city.lng,
      from: _showsArcs ? store : null,
      label: _showsLabels ? city.name : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildMap(context),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                const Text("Pings arrive live. Tap the map to send your own."),
                _buildOptions(),
                _buildRegions(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap(BuildContext context) {
    return AspectRatio(
      aspectRatio: 2,
      child: WorldPingMap(
        controller: _controller,
        region: _regions[_region]!,
        interactive: _isInteractive,
        semanticLabel: "Live orders on a world map",
        style: PingMapStyle(
          land: _land,
          pingColor: Theme.of(context).colorScheme.primary,
        ),
        onTap: (lat, lng) =>
            _controller.ping(lat, lng, color: const Color(0xFFF59E0B)),
      ),
    );
  }

  Widget _buildOptions() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildToggle(
          "Dots",
          isOn: _land == LandStyle.dots,
          onChanged: (isOn) => _land = isOn ? LandStyle.dots : LandStyle.solid,
        ),
        _buildToggle(
          "Arcs",
          isOn: _showsArcs,
          onChanged: (isOn) => _showsArcs = isOn,
        ),
        _buildToggle(
          "Labels",
          isOn: _showsLabels,
          onChanged: (isOn) => _showsLabels = isOn,
        ),
        _buildToggle(
          "Zoom and drag",
          isOn: _isInteractive,
          onChanged: (isOn) => _isInteractive = isOn,
        ),
      ],
    );
  }

  Widget _buildToggle(
    String label, {
    required bool isOn,
    required ValueChanged<bool> onChanged,
  }) {
    return FilterChip(
      label: Text(label),
      selected: isOn,
      onSelected: (isOn) => setState(() => onChanged(isOn)),
    );
  }

  Widget _buildRegions() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final region in _regions.keys)
          ChoiceChip(
            label: Text(region),
            selected: region == _region,
            onSelected: (_) => setState(() => _region = region),
          ),
      ],
    );
  }
}
