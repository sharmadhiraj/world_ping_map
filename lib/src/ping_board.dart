import "package:flutter/foundation.dart";
import "package:flutter/painting.dart";

import "ping.dart";

/// A ping on the map with the time it appeared.
class PlacedPing {
  PlacedPing(this.ping, {required this.placedAt, required this.isLive});

  final Ping ping;
  final Duration placedAt;
  final bool isLive;
  TextPainter? labelPainter;
}

/// The pings on the map and the clock that animates them.
class PingBoard extends ChangeNotifier {
  List<PlacedPing> _fixed = const [];
  final List<PlacedPing> _live = [];
  Duration now = Duration.zero;

  /// Time an arc takes to reach its ping.
  static const arcDuration = Duration(milliseconds: 900);

  /// Gap between fixed pings, so they do not all ripple together.
  static const _stagger = Duration(milliseconds: 370);

  Iterable<PlacedPing> get placed => _fixed.followedBy(_live);

  bool get hasLive => _live.isNotEmpty;

  bool get hasPulsing => _fixed.any((placed) => placed.ping.pulse);

  void setFixed(List<Ping> pings) {
    _clearLabels(_fixed);
    _fixed = [
      for (final (index, ping) in pings.indexed)
        PlacedPing(ping, placedAt: _stagger * -(index % 16), isLive: false),
    ];
    notifyListeners();
  }

  void addLive(Ping ping, {required int limit}) {
    _live.add(PlacedPing(ping, placedAt: now, isLive: true));
    if (_live.length > limit) _clearLabels([_live.removeAt(0)]);
    notifyListeners();
  }

  void clearLive() {
    _clearLabels(_live);
    _live.clear();
    notifyListeners();
  }

  void advanceTo(Duration time) {
    now = time;
    _live.removeWhere((placed) {
      final bool isOver = time - placed.placedAt >= lifetimeOf(placed.ping);
      if (isOver) placed.labelPainter?.dispose();
      return isOver;
    });
    notifyListeners();
  }

  static Duration lifetimeOf(Ping ping) =>
      ping.from == null ? ping.duration : ping.duration + arcDuration;

  void resetLabels() {
    _clearLabels(placed);
    notifyListeners();
  }

  void _clearLabels(Iterable<PlacedPing> pings) {
    for (final placed in pings) {
      placed.labelPainter?.dispose();
      placed.labelPainter = null;
    }
  }

  @override
  void dispose() {
    _clearLabels(placed);
    super.dispose();
  }
}
