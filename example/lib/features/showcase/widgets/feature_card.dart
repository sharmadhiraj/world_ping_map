import 'package:material_ui/material_ui.dart';

/// A small map with its name and the code that makes it.
class FeatureCard extends StatelessWidget {
  const FeatureCard({
    required this.title,
    required this.code,
    required this.map,
    super.key,
  });

  final String title;
  final String code;
  final Widget map;

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(aspectRatio: 1.8, child: map),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                _buildCode(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCode(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Text(
        code,
        style: TextStyle(
          fontFamily: "monospace",
          fontSize: 12,
          height: 1.5,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
