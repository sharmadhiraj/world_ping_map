import "dart:ui";

import "country_location.dart";
import "ping.dart";

/// Sends live pings to every `WorldPingMap` that uses it.
///
/// Pings sent before the first map appears wait for it. There is nothing to
/// dispose.
class PingController {
  /// Creates a controller. When more than [maxPings] are on the map, the
  /// oldest ones go first.
  PingController({this.maxPings = 200})
    : assert(maxPings > 0, "maxPings must be positive");

  /// The most live pings shown at once.
  final int maxPings;

  final List<PingReceiver> _receivers = [];
  final List<Ping> _waiting = [];
  bool _hadReceiver = false;

  /// Shows a ping at a latitude and longitude, then fades it out.
  void ping(
    double lat,
    double lng, {
    Color? color,
    double? size,
    String? label,
    (double, double)? from,
    Duration duration = const Duration(milliseconds: 2600),
    Object? data,
  }) => add(
    Ping(
      lat,
      lng,
      color: color,
      size: size,
      label: label,
      from: from,
      duration: duration,
      data: data,
    ),
  );

  /// Shows a ping in a country. Returns false when [code] is unknown.
  bool pingCountry(
    String code, {
    Color? color,
    double? size,
    String? label,
    (double, double)? from,
    Duration duration = const Duration(milliseconds: 2600),
    Object? data,
  }) {
    if (countryLocation(code) == null) return false;
    add(
      Ping.country(
        code,
        color: color,
        size: size,
        label: label,
        from: from,
        duration: duration,
        data: data,
      ),
    );
    return true;
  }

  /// Shows [ping]. Fits a stream directly: `stream.listen(controller.add)`.
  void add(Ping ping) {
    if (_receivers.isEmpty) {
      if (_hadReceiver) return;
      _waiting.add(ping);
      if (_waiting.length > maxPings) _waiting.removeAt(0);
      return;
    }
    for (final PingReceiver receiver in _receivers) {
      receiver.receive(ping);
    }
  }

  /// Removes every live ping.
  void clear() {
    _waiting.clear();
    for (final PingReceiver receiver in _receivers) {
      receiver.clearLive();
    }
  }
}

/// A mounted map, as its controller sees it.
abstract interface class PingReceiver {
  void receive(Ping ping);

  void clearLive();
}

/// Connects maps to a controller without showing it in the public API.
extension PingControllerConnection on PingController {
  void connect(PingReceiver receiver) {
    _hadReceiver = true;
    _receivers.add(receiver);
    _waiting
      ..forEach(receiver.receive)
      ..clear();
  }

  void disconnect(PingReceiver receiver) => _receivers.remove(receiver);
}
