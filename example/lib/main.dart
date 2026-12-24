import 'package:material_ui/material_ui.dart';

import "features/showcase/showcase_screen.dart";

void main() => runApp(const ExampleApp());

const _seedColor = Color(0xFF10B981);

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  bool _isDark = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "World Ping Map",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: _isDark ? Brightness.dark : Brightness.light,
        ),
      ),
      home: ShowcaseScreen(
        isDark: _isDark,
        onThemeToggle: () => setState(() => _isDark = !_isDark),
      ),
    );
  }
}
