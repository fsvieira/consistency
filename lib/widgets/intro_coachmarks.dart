import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:consistency/l10n/app_localizations.dart';

/// A step of the contextual introduction: the zone it points at (one of the
/// two [GlobalKey]s supplied by the screen) and the copy to show.
class _IntroStep {
  final IconData icon;
  final String title;
  final String message;
  final GlobalKey targetKey;

  const _IntroStep({
    required this.icon,
    required this.title,
    required this.message,
    required this.targetKey,
  });
}

/// First-run coach marks shown over the real puzzle screen.
///
/// Covers the whole screen with a dim overlay, highlights the target zone of
/// the current step (board or clue bar, measured from [boardKey]/[clueBarKey])
/// with a light ring, and shows a material card with an arrow, step indicator
/// and an "OK" button. The last step's OK calls [onDone].
class IntroCoachMarks extends StatefulWidget {
  final GlobalKey boardKey;
  final GlobalKey clueBarKey;
  final VoidCallback onDone;

  const IntroCoachMarks({
    super.key,
    required this.boardKey,
    required this.clueBarKey,
    required this.onDone,
  });

  @override
  State<IntroCoachMarks> createState() => _IntroCoachMarksState();
}

class _IntroCoachMarksState extends State<IntroCoachMarks> {
  int _step = 0;
  Rect? _boardRect;
  Rect? _clueBarRect;
  int _measureTries = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) return;
    _measureTries++;
    final board = _rectOf(widget.boardKey);
    final clueBar = _rectOf(widget.clueBarKey);
    if ((board == null || clueBar == null) && _measureTries < 5) {
      // Targets not laid out yet; retry on the following frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
      return;
    }
    setState(() {
      _boardRect = board;
      _clueBarRect = clueBar;
    });
  }

  List<_IntroStep> _steps(AppLocalizations l10n) => [
    _IntroStep(
      icon: Icons.grid_view,
      title: l10n.introBoardTitle,
      message: l10n.introBoardMessage,
      targetKey: widget.boardKey,
    ),
    _IntroStep(
      icon: Icons.view_list,
      title: l10n.introListsTitle,
      message: l10n.introListsMessage,
      targetKey: widget.clueBarKey,
    ),
    _IntroStep(
      icon: Icons.help_outline,
      title: l10n.introHelpTitle,
      message: l10n.introHelpMessage,
      targetKey: widget.clueBarKey,
    ),
  ];

  void _next() {
    if (_step >= 2) {
      widget.onDone();
      return;
    }
    setState(() => _step++);
  }

  /// Measured rect of [key] in this overlay's local coordinates, or null when
  /// the target is not laid out yet.
  Rect? _rectOf(GlobalKey key) {
    final overlayRender = context.findRenderObject();
    if (overlayRender is! RenderBox || !overlayRender.hasSize) return null;
    final ctx = key.currentContext;
    if (ctx == null) return null;
    final box = ctx.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final topLeft = overlayRender.globalToLocal(box.localToGlobal(Offset.zero));
    final bottomRight = overlayRender.globalToLocal(
      box.localToGlobal(box.size.bottomRight(Offset.zero)),
    );
    return Rect.fromPoints(topLeft, bottomRight);
  }

  /// Highlight zone for the current step. The help step focuses on the lower
  /// part of the clue bar (the clue chips row) instead of the whole bar.
  Rect? _highlightFor(Rect? board, Rect? clueBar, int step) {
    if (step == 0) return board;
    if (clueBar == null) return null;
    if (step == 2) {
      return Rect.fromLTRB(
        clueBar.left,
        clueBar.top + clueBar.height * 0.42,
        clueBar.right,
        clueBar.bottom,
      );
    }
    return clueBar;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final steps = _steps(l10n);
    final step = steps[_step];
    final total = steps.length;
    final highlight = _highlightFor(_boardRect, _clueBarRect, _step);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;

        final cardWidth = math.min(320.0, size.width - 32);
        const estimatedCardHeight = 240.0;
        var cardTop = 8.0;
        var arrowUp = true;
        if (highlight != null) {
          if (highlight.bottom + 12 + estimatedCardHeight <= size.height) {
            cardTop = highlight.bottom + 8;
          } else {
            cardTop = math.max(8.0, highlight.top - estimatedCardHeight - 8);
            arrowUp = false;
          }
        } else {
          cardTop = (size.height - estimatedCardHeight) / 2;
        }
        final cardLeft = (size.width - cardWidth) / 2;

        return Stack(
          children: [
            Positioned.fill(child: Container(color: Colors.black54)),
            if (highlight != null)
              Positioned.fromRect(
                rect: highlight,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.95),
                        width: 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.55),
                          blurRadius: 18,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              left: cardLeft,
              top: cardTop,
              width: cardWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (highlight != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Icon(
                        arrowUp ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                        size: 36,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  Material(
                    color: Colors.white.withValues(alpha: 0.98),
                    borderRadius: BorderRadius.circular(20),
                    elevation: 10,
                    shadowColor: Colors.black.withValues(alpha: 0.4),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: scheme.primary.withValues(alpha: 0.14),
                            ),
                            child: Icon(
                              step.icon,
                              size: 28,
                              color: scheme.primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            step.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            step.message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.35,
                              color: scheme.onSurface.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Text(
                                '${_step + 1}/$total',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              FilledButton(
                                onPressed: _next,
                                child: Text(l10n.ok),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
