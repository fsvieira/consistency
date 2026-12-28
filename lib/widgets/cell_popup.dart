import 'package:flutter/material.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/models/board.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/widgets/clue_chip.dart';
import 'package:consistency/widgets/item_tile.dart';

/// Floating card with the candidates and actions of the tapped cell.
///
/// Replaces the old embedded `ActionBar`: candidates are tappable to
/// re-select, and Colocar / Eliminar / Repor are the only entry points that
/// mutate the board. The screen anchors it near the tapped cell and owns the
/// board mutation handlers.
class CellPopup extends StatelessWidget {
  final CellSelection selection;
  final List<CellItem> candidates; // visible + hidden items of the cell
  final List<Clue> clues;
  final bool canPlace;
  final bool canHide;
  final bool canRestore;
  final bool canHighlight;
  final bool highlighted;
  final VoidCallback onPlace;
  final VoidCallback onEliminate;
  final VoidCallback onRestore;
  final VoidCallback onHighlight;
  final ValueChanged<CellItem> onSelect;
  final double tileSize;

  const CellPopup({
    super.key,
    required this.selection,
    required this.candidates,
    this.clues = const [],
    required this.canPlace,
    required this.canHide,
    required this.canRestore,
    required this.canHighlight,
    required this.highlighted,
    required this.onPlace,
    required this.onEliminate,
    required this.onRestore,
    required this.onHighlight,
    required this.onSelect,
    this.tileSize = 44,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chosen = selection.item;
    final l10n = AppLocalizations.of(context);

    return Material(
      color: Colors.white.withValues(alpha: 0.97),
      borderRadius: BorderRadius.circular(16),
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final item in candidates)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: CandidateTile(
                        item: item,
                        size: tileSize,
                        selected: chosen != null && chosen.v == item.v,
                        onTap: () => onSelect(item),
                      ),
                    ),
                ],
              ),
            ),
            if (clues.isNotEmpty) ...[
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 64),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < clues.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ClueChip(
                            clue: clues[i],
                            index: i,
                            itemSize: tileSize * 0.6,
                            onTap: null,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            _actionButtons(l10n, scheme),
          ],
        ),
      ),
    );
  }

  Widget _actionButtons(AppLocalizations l10n, ColorScheme scheme) {
    final buttons = _buttons(l10n, scheme);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          buttons[i],
        ],
      ],
    );
  }

  List<Widget> _buttons(AppLocalizations l10n, ColorScheme scheme) => [
        _PopupButton(
          icon: Icons.check,
          tooltip: l10n.placeItem,
          color: const Color(0xFF43B581),
          onPressed: canPlace ? onPlace : null,
        ),
        if (canHide)
          _PopupButton(
            icon: Icons.remove,
            tooltip: l10n.eliminateItem,
            color: scheme.error,
            onPressed: onEliminate,
          ),
        if (canRestore)
          _PopupButton(
            icon: Icons.add,
            tooltip: l10n.restoreItem,
            color: const Color(0xFF4AA8E0),
            onPressed: onRestore,
          ),
        _PopupButton(
          icon: highlighted ? Icons.push_pin : Icons.push_pin_outlined,
          tooltip: l10n.highlightItem,
          color: const Color(0xFF2AA198),
          onPressed: canHighlight ? onHighlight : null,
        ),
      ];
}

/// Tappable candidate tile shown inside a [CellPopup].
class CandidateTile extends StatelessWidget {
  final CellItem item;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  const CandidateTile({
    super.key,
    required this.item,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: item.hidden ? l10n.hiddenItem : item.v,
      child: GestureDetector(
        onTap: onTap,
        child: ItemTile(
          v: item.v,
          size: size,
          selected: selected,
          grayscale: item.hidden,
        ),
      ),
    );
  }
}

class _PopupButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback? onPressed;

  const _PopupButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final active = onPressed != null;
    final btnColor = active ? color : Colors.grey.shade300;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: btnColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 20, color: active ? color : Colors.grey),
          ),
        ),
      ),
    );
  }
}