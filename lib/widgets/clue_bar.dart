import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/widgets/clue_chip.dart';

/// A/B segmented control on top, the visual progress ring beside it, and
/// the horizontally scrolling clue chips below.
///
/// Chips are tappable when [onClueTap] is provided (A/B lists move a clue to
/// the other list). In help mode ([helpMode]) a tap on a chip calls
/// [onClueExplain] instead, to show what the clue means.
class ClueBar extends StatefulWidget {
  final String show; // 'A' | 'B'
  final ValueChanged<String> onShowChanged;
  final List<Clue> clues;
  final int progress;
  final void Function(Clue clue)? onClueTap;
  final void Function(Clue clue)? onClueExplain;
  final VoidCallback? onHelpToggle;
  final VoidCallback? onLegendTap;
  final bool helpMode;

  const ClueBar({
    super.key,
    required this.show,
    required this.onShowChanged,
    required this.clues,
    required this.progress,
    this.onClueTap,
    this.onClueExplain,
    this.onHelpToggle,
    this.onLegendTap,
    this.helpMode = false,
  });

  @override
  State<ClueBar> createState() => _ClueBarState();
}

class _ClueBarState extends State<ClueBar> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    if (!_controller.hasClients) return;
    final delta = event.scrollDelta.dy;
    if (delta == 0) return;
    final target = (_controller.offset + delta)
        .clamp(0.0, _controller.position.maxScrollExtent);
    _controller.jumpTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final empty = widget.clues.isEmpty;
    final scheme = Theme.of(context).colorScheme;
    final tappable =
        widget.onClueTap != null && (widget.show == 'A' || widget.show == 'B');
    final explainable = widget.onClueExplain != null &&
        (widget.show == 'A' || widget.show == 'B');
    final target = widget.show == 'A' ? 'B' : 'A';
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              IconButton(
                onPressed: widget.onHelpToggle,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  widget.helpMode ? Icons.help : Icons.help_outline,
                  color: widget.helpMode ? scheme.primary : null,
                ),
                tooltip: l10n.helpModeTitle,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'A', label: Text('A')),
                    ButtonSegment(value: 'B', label: Text('B')),
                  ],
                  selected: {widget.show},
                  onSelectionChanged: (values) =>
                      widget.onShowChanged(values.first),
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: widget.onLegendTap,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.menu_book_outlined),
                tooltip: l10n.clueLegendTitle,
              ),
              const SizedBox(width: 4),
              _ProgressRing(progress: widget.progress),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: empty
              ? const _EmptyHint()
              : Listener(
                  onPointerSignal: _onPointerSignal,
                  child: ScrollConfiguration(
                    behavior: const _MouseDragScrollBehavior(),
                    child: Scrollbar(
                      controller: _controller,
                      thumbVisibility: true,
                      scrollbarOrientation: ScrollbarOrientation.bottom,
                      child: ListView.builder(
                        controller: _controller,
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        itemCount: widget.clues.length,
                        itemBuilder: (context, i) {
                          final clue = widget.clues[i];
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Center(
                              child: ClueChip(
                                clue: clue,
                                index: i,
                                onTap: widget.helpMode
                                    ? (explainable
                                        ? () => widget.onClueExplain!(clue)
                                        : null)
                                    : (tappable
                                        ? () => widget.onClueTap!(clue)
                                        : null),
                                tooltip: widget.helpMode
                                    ? (explainable
                                        ? l10n.clueMeaningHint
                                        : null)
                                    : (tappable
                                        ? l10n.clueMoveTo(target)
                                        : null),
                                emphasized: widget.helpMode && explainable,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Lets the horizontal clue list be dragged with the mouse, not only via the
/// scrollbar or the mouse wheel (the legacy web UI allowed drag-scrolling).
class _MouseDragScrollBehavior extends MaterialScrollBehavior {
  const _MouseDragScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

class _ProgressRing extends StatelessWidget {
  final int progress;

  const _ProgressRing({required this.progress});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final value = (progress / 100).clamp(0.0, 1.0);
    final done = progress >= 100;
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 46,
          height: 46,
          child: CircularProgressIndicator(
            value: value,
            strokeWidth: 4,
            strokeCap: StrokeCap.round,
            backgroundColor: scheme.surfaceContainerHighest,
            color: done ? const Color(0xFF43B581) : scheme.primary,
          ),
        ),
        Text(
          '$progress%',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.tips_and_updates_outlined,
              size: 34,
              color: scheme.primary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.clueNoCluesHere,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}