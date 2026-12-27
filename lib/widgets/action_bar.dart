import 'package:flutter/material.dart';
import 'package:consistency/models/board.dart';
import 'package:consistency/widgets/item_tile.dart';

/// Buttons + candidate tiles of the selected cell.
///
/// Mirrors the old `www-dev` action strip: candidates are tappable to
/// re-select, and the Colocar / Eliminar / Repor buttons are the only entry
/// points that mutate the board.
class ActionBar extends StatelessWidget {
  final CellSelection selection;
  final List<CellItem> candidates; // visible + hidden items of the cell
  final bool canPlace;
  final bool canHide;
  final bool canRestore;
  final VoidCallback onPlace;
  final VoidCallback onEliminate;
  final VoidCallback onRestore;
  final ValueChanged<CellItem> onSelect;
  final VoidCallback onClear;
  final double tileSize;

  const ActionBar({
    super.key,
    required this.selection,
    required this.candidates,
    required this.canPlace,
    required this.canHide,
    required this.canRestore,
    required this.onPlace,
    required this.onEliminate,
    required this.onRestore,
    required this.onSelect,
    required this.onClear,
    this.tileSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final chosen = selection.item;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.primary.withValues(alpha: 0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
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
                    child: _CandidateTile(
                      item: item,
                      size: tileSize,
                      selected: chosen != null && chosen.v == item.v,
                      onTap: () => onSelect(item),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ActionButton(
                icon: Icons.check,
                label: 'Colocar',
                color: const Color(0xFF43B581),
                onPressed: canPlace ? onPlace : null,
              ),
              const SizedBox(width: 8),
              _ActionButton(
                icon: Icons.remove_circle_outline,
                label: 'Eliminar',
                color: scheme.error,
                onPressed: canHide ? onEliminate : null,
              ),
              const SizedBox(width: 8),
              _ActionButton(
                icon: Icons.add_circle_outline,
                label: 'Repor',
                color: const Color(0xFF4AA8E0),
                onPressed: canRestore ? onRestore : null,
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Limpar selecção',
                color: scheme.onSurfaceVariant,
                onPressed: onClear,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CandidateTile extends StatelessWidget {
  final CellItem item;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  const _CandidateTile({
    required this.item,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: item.hidden ? 'Item oculto' : item.v,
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

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  const _ActionButton({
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