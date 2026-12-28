import 'package:flutter/material.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/widgets/clue_chip.dart';

/// The "cheat sheet" of the clue rules: for each of the four clue types it
/// shows the rule glyph(s) next to the translated meaning. Purely
/// informational, no interaction.
class ClueLegend extends StatelessWidget {
  const ClueLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final entries = [
      (
        clueTypeIcons('immediately to the left of'),
        l10n.clueLeftOf,
      ),
      (
        clueTypeIcons('next to'),
        l10n.clueNextTo,
      ),
      (
        clueTypeIcons('same position as'),
        l10n.clueSamePosition,
      ),
      (
        clueTypeIcons('middle'),
        l10n.clueMiddle,
      ),
    ];

    return Material(
      color: Colors.white.withValues(alpha: 0.97),
      borderRadius: BorderRadius.circular(20),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.clueLegendTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) const SizedBox(height: 14),
              Row(
                children: [
                  SizedBox(
                    width: 84,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final icon in entries[i].$1)
                          Icon(icon, size: 26, color: scheme.primary),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entries[i].$2,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}