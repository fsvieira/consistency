import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/models/puzzle_data.dart';
import 'package:consistency/theme.dart';
import 'package:consistency/widgets/clue_chip.dart';

/// The visual progress ring and the help/legend buttons on top, and below a
/// single horizontally scrolling clue list. The tab-like control on top shows
/// the two lists with live counters: "To check" is always present, "Checked"
/// only appears once [cluesB] is non-empty.
///
/// When the currently visible list becomes empty the view auto-switches to the
/// other one and always starts at the beginning of the list. Chips are tappable
/// when [onClueTap] is provided (moving the clue to the other list); the moved
/// chip briefly glows when it ends up in view. In help mode ([helpMode]) a tap
/// on a chip calls [onClueExplain] instead, to show what the clue means.
class ClueBar extends StatefulWidget {
  final List<Clue> cluesA;
  final List<Clue> cluesB;
  final int progress;
  final void Function(Clue clue)? onClueTap;
  final void Function(Clue clue)? onClueExplain;
  final VoidCallback? onHelpToggle;
  final VoidCallback? onLegendTap;
  final bool helpMode;

  const ClueBar({
    super.key,
    required this.cluesA,
    required this.cluesB,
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

class _ClueBarState extends State<ClueBar>
    with SingleTickerProviderStateMixin {
  final ScrollController _controller = ScrollController();

  /// Whether the "Checked" list is shown instead of "To check".
  bool _showB = false;
  Clue? _lastMoved;
  bool _movedToB = false;
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _lastMoved = null);
        }
      });
  }

  @override
  void didUpdateWidget(ClueBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Auto-switch views whenever one list empties: an empty "Checked" hides
    // the segment again, an empty "To check" jumps to "Checked".
    var next = _showB;
    if (widget.cluesB.isEmpty) {
      next = false;
    } else if (widget.cluesA.isEmpty) {
      next = true;
    }
    if (next != _showB) {
      _showB = next;
      if (_controller.hasClients) _controller.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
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

  void _onChipTap(Clue clue) {
    if (widget.helpMode && widget.onClueExplain != null) {
      widget.onClueExplain!(clue);
      return;
    }
    if (widget.onClueTap == null) return;
    final fromA = widget.cluesA.contains(clue);
    widget.onClueTap!(clue);
    setState(() {
      _lastMoved = clue;
      _movedToB = !fromA;
    });
    _glowController
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final showB = _showB;
    final clues = showB ? widget.cluesB : widget.cluesA;
    final empty = clues.isEmpty;
    final explainable =
        widget.helpMode && widget.onClueExplain != null;
    final tappable = widget.onClueTap != null && !widget.helpMode;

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
                child: SegmentedButton<bool>(
                  segments: <ButtonSegment<bool>>[
                    ButtonSegment(
                      value: false,
                      label: Text(
                        '${l10n.clueListATitle} (${widget.cluesA.length})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (widget.cluesB.isNotEmpty)
                      ButtonSegment(
                        value: true,
                        label: Text(
                          '${l10n.clueListBTitle} (${widget.cluesB.length})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  selected: {showB},
                  onSelectionChanged: (values) {
                    final sel = values.first;
                    if (sel == showB) return;
                    setState(() => _showB = sel);
                    if (_controller.hasClients) _controller.jumpTo(0);
                  },
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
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
              ? _ListEmptyHint(
                  message: showB ? l10n.clueListBEmpty : l10n.clueListAEmpty,
                )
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
                        itemCount: clues.length,
                        itemBuilder: (context, i) {
                          final clue = clues[i];
                          final glowing = clue == _lastMoved &&
                              _movedToB == showB &&
                              _glowController.isAnimating;
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Center(
                              child: _buildChip(
                                clue: clue,
                                index: i,
                                tappable: tappable,
                                explainable: explainable,
                                glowing: glowing,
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

  Widget _buildChip({
    required Clue clue,
    required int index,
    required bool tappable,
    required bool explainable,
    required bool glowing,
  }) {
    final l10n = AppLocalizations.of(context);
    final tooltip = widget.helpMode
        ? (explainable ? l10n.clueMeaningHint : null)
        : (tappable
            ? (widget.cluesA.contains(clue)
                ? l10n.clueCheckMove
                : l10n.clueUncheckMove)
            : null);
    Widget chip = ClueChip(
      clue: clue,
      index: index,
      onTap: widget.helpMode
          ? (explainable ? () => _onChipTap(clue) : null)
          : (tappable ? () => _onChipTap(clue) : null),
      tooltip: tooltip,
      emphasized: widget.helpMode && explainable,
    );

    if (glowing) {
      chip = AnimatedBuilder(
        animation: _glowController,
        builder: (context, child) {
          final intensity = math.sin(math.pi * _glowController.value);
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: kHintAmber.withValues(alpha: 0.85 * intensity),
                  blurRadius: 10 + 6 * intensity,
                  spreadRadius: 1.5 * intensity,
                ),
              ],
            ),
            child: child,
          );
        },
        child: chip,
      );
    }
    return chip;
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

class _ListEmptyHint extends StatelessWidget {
  final String message;

  const _ListEmptyHint({required this.message});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.tips_and_updates_outlined,
                size: 28,
                color: scheme.primary.withValues(alpha: 0.7),
              ),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}