import 'package:flutter/material.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/widgets/clue_chip.dart';
import 'package:consistency/widgets/item_tile.dart';

/// Composes the plain-language explanation of a single [Clue]:
/// a large [ClueChip] on top and, below it, the rule spelled out with item
/// tiles and a translated segment (e.g. "X is immediately to the left of Y").
class ClueMeaningCard extends StatelessWidget {
  final Clue clue;
  final int colorIndex;
  final double itemSize;

  const ClueMeaningCard({
    super.key,
    required this.clue,
    this.colorIndex = 0,
    this.itemSize = 48,
  });

  /// The l10n segment describing [clue.type].
  static String? segmentFor(AppLocalizations l10n, Clue clue) {
    switch (clue.type) {
      case 'immediately to the left of':
        return l10n.clueLeftOf;
      case 'next to':
        return l10n.clueNextTo;
      case 'same position as':
        return l10n.clueSamePosition;
      case 'middle':
        return l10n.clueMiddle;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final segment = segmentFor(l10n, clue);
    final isMiddle = clue.type == 'middle';

    return Material(
      color: Colors.white.withValues(alpha: 0.97),
      borderRadius: BorderRadius.circular(20),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              l10n.clueMeaningTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
            ),
            const SizedBox(height: 14),
            ClueChip(
              clue: clue,
              index: colorIndex,
              itemSize: itemSize,
              onTap: null,
            ),
            const SizedBox(height: 14),
            if (segment != null)
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  ItemTile(v: clue.a.v, size: itemSize * 0.72),
                  Text(
                    segment,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                  if (!isMiddle && clue.b != null)
                    ItemTile(v: clue.b!.v, size: itemSize * 0.72),
                ],
              )
            else
              ItemTile(v: clue.a.v, size: itemSize * 0.72),
          ],
        ),
      ),
    );
  }
}