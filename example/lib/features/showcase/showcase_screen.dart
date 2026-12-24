import "dart:math";

import 'package:material_ui/material_ui.dart';

import "widgets/credit_footer.dart";
import "widgets/feature_card.dart";
import "widgets/feature_cards.dart";
import "widgets/live_map.dart";

const _maxContentWidth = 1080.0;
const _minCardWidth = 320.0;
const _gap = 16.0;

class ShowcaseScreen extends StatelessWidget {
  const ShowcaseScreen({
    required this.isDark,
    required this.onThemeToggle,
    super.key,
  });

  final bool isDark;
  final VoidCallback onThemeToggle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("World Ping Map"),
        actions: [_buildThemeButton(), const SizedBox(width: 8)],
      ),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) =>
              _buildSections(context, constraints.maxWidth),
        ),
      ),
    );
  }

  Widget _buildThemeButton() {
    return IconButton(
      tooltip: isDark ? "Use light theme" : "Use dark theme",
      onPressed: onThemeToggle,
      icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
    );
  }

  /// Rows are built as they scroll into view, so hidden maps do not animate.
  Widget _buildSections(BuildContext context, double width) {
    final double contentWidth = min(width - _gap * 2, _maxContentWidth);
    final double sideInset = (width - contentWidth) / 2;
    final int columns = (contentWidth / _minCardWidth).floor().clamp(1, 3);
    final List<FeatureCard> cards = featureCards(context);
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        sideInset,
        0,
        sideInset,
        _gap + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: (cards.length / columns).ceil() + 2,
      separatorBuilder: (_, _) => const SizedBox(height: _gap),
      itemBuilder: (context, index) {
        if (index == 0) return const LiveMap();
        final int firstCard = (index - 1) * columns;
        if (firstCard >= cards.length) return const CreditFooter();
        return _buildCardRow(cards.skip(firstCard).take(columns));
      },
    );
  }

  Widget _buildCardRow(Iterable<FeatureCard> cards) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gap,
      children: [for (final card in cards) Expanded(child: card)],
    );
  }
}
