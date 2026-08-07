import 'package:flutter/material.dart';

import '../theme/katkat_colors.dart';

/// Mirrors `.page` (`ui.css`): padded, width-capped, centered content area for a whole screen.
class KatKatPage extends StatelessWidget {
  final Widget child;

  const KatKatPage({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Padding(padding: const EdgeInsets.all(20), child: child),
        ),
      ),
    );
  }
}

/// Mirrors `.page-header`: a title on the left, actions on the right, wrapping on narrow widths.
class KatKatPageHeader extends StatelessWidget {
  final String title;
  final List<Widget> actions;

  const KatKatPageHeader({super.key, required this.title, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Text(title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: context.colors.textHeading)),
          if (actions.isNotEmpty) Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );
  }
}

/// Mirrors `.stack`: a vertical flex with a consistent gap.
class KatKatStack extends StatelessWidget {
  final List<Widget> children;
  final double gap;

  const KatKatStack({super.key, required this.children, this.gap = 12});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          children[i],
        ],
      ],
    );
  }
}

/// Mirrors `.row`: a wrapping horizontal flex with a consistent gap.
class KatKatRow extends StatelessWidget {
  final List<Widget> children;
  final double gap;
  final CrossAxisAlignment crossAxisAlignment;

  const KatKatRow({super.key, required this.children, this.gap = 8, this.crossAxisAlignment = CrossAxisAlignment.center});

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: gap, runSpacing: gap, crossAxisAlignment: WrapCrossAlignment.center, children: children);
  }
}
