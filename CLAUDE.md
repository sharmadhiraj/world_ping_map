# world_ping_map

Flutter package: a light offline world map widget with live pings. Live demo: https://sharmadhiraj.github.io/world_ping_map/

## Commands

- `flutter analyze --fatal-infos`, `flutter test`, `cd example && flutter test`
- `dart run tool/generate_data.dart` regenerates `lib/src/data/` from Natural Earth
- Pushing to `main` deploys `example/` to GitHub Pages

## Layout

- `world_ping_map.dart` (widget, ticker, gestures), `ping_board.dart` (pings and clock), `pings_painter.dart` (pings, arcs, labels), `land.dart` and `land_painter.dart` (map), `map_projection.dart` (Miller)
- `example/`: showcase app for Android, iOS and web

## Rules

- Scope is pings on a world map. No tiles, country selection or heat maps.
- The package imports only `package:flutter/widgets.dart` and below, never Material: default colors come from `IconTheme`, so any app theme works.
- No dependencies. Land and pings stay in separate repaint boundaries, and the ticker runs only while something moves.
- The example imports `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
- Public API changes update `README.md`, `llms.txt` (then `cp llms.txt example/web/llms.txt`) and `CHANGELOG.md`.
