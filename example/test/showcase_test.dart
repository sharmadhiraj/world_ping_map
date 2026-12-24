import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:world_ping_map/world_ping_map.dart';
import 'package:world_ping_map_example/main.dart';

void main() {
  for (final size in const [Size(320, 640), Size(1280, 800)]) {
    testWidgets("fits $size with large text", (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(const ExampleApp());
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(WorldPingMap), findsWidgets);

      await tester.tap(find.byType(FilterChip).first);
      await tester.tap(find.byTooltip("Use light theme"));
      await tester.pump(const Duration(seconds: 1));
      for (var i = 0; i < 12; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -400));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      }
      expect(find.text("Source on GitHub"), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
