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
  final VoidCallback onPlace;
  final VoidCallback onEliminate;
  final VoidCallback onRestore;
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
    required this.onPlace,
    required this.onEliminate,
    required this.onRestore,
    required this.onSelect,
    this.tileSize = 40,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _PopupButton(
                  icon: Icons.check,
                  label: l10n.placeItem,
                  color: const Color(0xFF43B581),
                  onPressed: canPlace ? onPlace : null,
                ),
                const SizedBox(width: 8),
                _PopupButton(
                  icon: Icons.remove_circle_outline,
                  label: l10n.eliminateItem,
                  color: scheme.error,
                  onPressed: canHide ? onEliminate : null,
                ),
                const SizedBox(width: 8),
                _PopupButton(
                  icon: Icons.add_circle_outline,
                  label: l10n.restoreItem,
                  color: const Color(0xFF4AA8E0),
                  onPressed: canRestore ? onRestore : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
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
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  const _PopupButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final active = onPressed != null;
    final btnColor = active ? color : Colors.grey.shade300;
    return Tooltip(
      message: label,
      child: Material(
        color: btnColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: active ? color : Colors.grey),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: active ? color : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}