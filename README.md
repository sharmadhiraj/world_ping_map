# world_ping_map

[![pub package](https://img.shields.io/pub/v/world_ping_map.svg)](https://pub.dev/packages/world_ping_map)
[![CI](https://github.com/sharmadhiraj/world_ping_map/actions/workflows/ci.yml/badge.svg)](https://github.com/sharmadhiraj/world_ping_map/actions/workflows/ci.yml)

A light world map widget for Flutter with live animated pings. Works offline, with no API key and no dependencies.

![Live pings and arcs on a dotted world map](https://raw.githubusercontent.com/sharmadhiraj/world_ping_map/main/screenshots/demo.gif)

**[Live demo](https://sharmadhiraj.github.io/world_ping_map/)** · **[pub.dev](https://pub.dev/packages/world_ping_map)**

Use it to show live users, orders, server status, or where anything is happening.

## Install

```
flutter pub add world_ping_map
```

## Use

```dart
final controller = PingController();

WorldPingMap(controller: controller);

controller.ping(27.7, 85.3); // latitude, longitude
```

The ping ripples and fades out. For pings that stay, pass a list:

```dart
WorldPingMap(pings: [Ping(27.7, 85.3), Ping.country("BR", label: "Brazil")]);
```

## Recipes

**Only know the country?** Use its two-letter code. Unknown codes are skipped.

```dart
controller.pingCountry("NP");
```

**Connect a stream**

```dart
orders.map((order) => Ping(order.lat, order.lng)).listen(controller.add);
```

**Draw an arc from one place to another**

```dart
controller.ping(27.7, 85.3, from: (51.5, -0.1));
```

**React to taps**

```dart
WorldPingMap(
  pings: [Ping(27.7, 85.3, data: order)],
  onPingTap: (ping) => openOrder(ping.data),
  onTap: (lat, lng) => print("$lat, $lng"),
);
```

**Place any widget**

```dart
WorldPingMap(
  markers: [
    MapMarker(48.9, 2.4, alignment: Alignment.bottomCenter, child: Icon(Icons.location_pin)),
  ],
);
```

**Zoom, drag, or show one region**

```dart
WorldPingMap(interactive: true, region: MapRegion.europe);
```

**Change the background.** Any widget works, and it zooms with the map.

```dart
WorldPingMap(background: Image.asset("assets/space.jpg", fit: BoxFit.cover));
```

## Customize

`WorldPingMap`

| Parameter | Default | What it does |
|---|---|---|
| `controller` | none | Sends live pings |
| `pings` | none | Pings that stay |
| `markers` | none | Widgets placed on the map |
| `background` | none | Widget behind the land |
| `style` | see below | Colors and sizes |
| `region` | `MapRegion.world` | A continent, or your own limits |
| `fit` | `BoxFit.contain` | `BoxFit.cover` fills the space and may crop |
| `interactive`, `maxZoom` | `false`, `8` | Drag and zoom |
| `onPingTap`, `onTap` | none | Tap callbacks |
| `semanticLabel` | `World map` | Text for screen readers |

`PingMapStyle`

| Parameter | Default | What it does |
|---|---|---|
| `land` | `LandStyle.dots` | Or `solid`, or `none` for your own map image |
| `landColor`, `backgroundColor` | from the theme, none | Map colors |
| `dotSpacing`, `dotSize` | `4`, `2.4` | Dots, in logical pixels at every map size |
| `coastColor`, `coastWidth` | none, `0.6` | Coastline for solid land |
| `pingColor`, `pingSize` | green, `6` | Pings that do not set their own |
| `rippleSize`, `rippleDuration` | `44`, 2 seconds | Ripple |
| `arcWidth`, `labelStyle` | `1.5`, from the theme | Arcs and labels |
| `pingPainter` | none | Draw pings yourself |

Each `Ping` can also set its own `color`, `size`, `label`, `duration` and `pulse`.

## Good to know

- **Light:** about 30 KB of map data. The land is drawn once, only pings repaint, and an idle map draws nothing.
- **Bursts are safe:** at most 200 live pings show at once. Change it with `PingController(maxPings: ...)`.
- **Accessible:** ripples and arcs stay still when the device asks for reduced motion.
- **Your own map image** lines up with pings when it uses the Miller projection, cropped to the region.
- **Not included:** streets, map tiles, country borders and Antarctica. For streets use
  [flutter_map](https://pub.dev/packages/flutter_map).

Runs on Android, iOS, web, macOS, Windows and Linux. The [example](example) app covers Android, iOS and web.

Map data from [Natural Earth](https://www.naturalearthdata.com), public domain.

## License

[MIT](LICENSE)

---

Built by [Dhiraj Sharma](https://sharmadhiraj.com/), a mobile developer now exploring AI. Let's connect on
[LinkedIn](https://www.linkedin.com/in/dhiraj-sharma-84b7ba138/).
