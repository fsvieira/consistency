import 'package:flutter/material.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/theme.dart';
import 'package:consistency/widgets/item_tile.dart';

/// Console colors of the old clue gradient, mapped per clue index.
const List<Color> _ruleColors = [
  Color(0xFFFF8A50),
  Color(0xFF65C466),
  Color(0xFFF5A623),
  Color(0xFFE97070),
  Color(0xFF9B7BD8),
  Color(0xFF7ED321),
];

Color clueColor(int index) => _ruleColors[index % _ruleColors.length];

/// Reveals the rule glyphs for a given clue type, mirroring the old UI:
/// left-of = →, next-to = ↔, same-position = ⋮, middle = …item….
List<IconData> clueTypeIcons(String type) {
  if (type == 'next to') {
    return const [Icons.arrow_back, Icons.arrow_forward];
  }
  if (type == 'same position as') {
    return const [Icons.more_vert];
  }
  if (type == 'middle') {
    return const [Icons.more_horiz];
  }
  return const [Icons.arrow_forward];
}

/// A single clue rendered as `[item] [rule icon(s)] [item]` inside a pastel
/// gradient chip (reminiscent of the original web app's clue list).
class ClueChip extends StatelessWidget {
  final Clue clue;
  final int index;
  final double itemSize;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool emphasized;

  const ClueChip({
    super.key,
    required this.clue,
    required this.index,
    this.itemSize = 40,
    this.onTap,
    this.tooltip,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = clueColor(index);
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final isMiddle = clue.type == 'middle';
    final icons = clueTypeIcons(clue.type);

    Widget ruleIconsWidget() => _RuleIcons(
          icons: icons,
          iconSize: itemSize * 0.55,
          color: scheme.primary,
        );

    final children = <Widget>[];
    if (isMiddle) {
      children..add(ruleIconsWidget())..add(ItemTile(v: clue.a.v, size: itemSize));
      children.add(ruleIconsWidget());
    } else {
      children.add(ItemTile(v: clue.a.v, size: itemSize));
      children.add(ruleIconsWidget());
      if (clue.b != null) {
        children.add(ItemTile(v: clue.b!.v, size: itemSize));
      }
    }

    Widget chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            color.withValues(alpha: 0.5),
            color.withValues(alpha: 0.5),
            Colors.white,
          ],
          stops: const [0.0, 0.45, 0.55, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.18),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );

    // Help-mode affordance: an amber ring tells the player the chip can be
    // tapped to explain the rule instead of moving it between lists.
    if (emphasized) {
      chip = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kHintAmber, width: 2),
          boxShadow: [
            BoxShadow(
              color: kHintAmber.withValues(alpha: 0.55),
              blurRadius: 8,
            ),
          ],
        ),
        child: chip,
      );
    }

    if (onTap != null) {
      chip = Tooltip(
        message: tooltip ?? l10n.clueSelect,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(emphasized ? 18 : 16),
            ),
            child: chip,
          ),
        ),
      );
    }
    return chip;
  }
}

class _RuleIcons extends StatelessWidget {
  final List<IconData> icons;
  final double iconSize;
  final Color color;

  const _RuleIcons({
    required this.icons,
    required this.iconSize,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final icon in icons)
            Icon(icon, size: iconSize, color: color),
        ],
      ),
    );
  }
}