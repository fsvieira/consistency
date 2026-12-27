import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/widgets/clue_chip.dart';

/// A/B/F segmented control on top, the visual progress ring beside it, and
/// the horizontally scrolling clue chips below.
///
/// Chips are tappable when [onClueTap] is provided (A/B lists move a clue to
/// the other list; F list keeps the current filter behaviour).
class ClueBar extends StatefulWidget {
  final String show; // 'A' | 'B' | 'F'
  final ValueChanged<String> onShowChanged;
  final List<Clue> clues;
  final String? selectedV;
  final int progress;
  final void Function(Clue clue)? onClueTap;

  const ClueBar({
    super.key,
    required this.show,
    required this.onShowChanged,
    required this.clues,
    this.selectedV,
    required this.progress,
    this.onClueTap,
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
    final inFilterMode = widget.show == 'F' && widget.selectedV == null;
    final tappable =
        widget.onClueTap != null && (widget.show == 'A' || widget.show == 'B');
    final target = widget.show == 'A' ? 'B' : 'A';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'A', label: Text('A')),
                  ButtonSegment(value: 'B', label: Text('B')),
                  ButtonSegment(value: 'F', label: Text('F')),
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
              const Spacer(),
              _ProgressRing(progress: widget.progress),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: empty
              ? _EmptyHint(inFilterMode: inFilterMode)
              : Listener(
                  onPointerSignal: _onPointerSignal,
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
                              onTap: tappable
                                  ? () => widget.onClueTap!(clue)
                                  : null,
                              tooltip: tappable
                                  ? 'Mover para $target'
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
        ),
      ],
    );
  }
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
  final bool inFilterMode;

  const _EmptyHint({required this.inFilterMode});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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
              inFilterMode
                  ? 'Selecciona um item do tabuleiro'
                  : 'Sem pistas nesta lista',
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