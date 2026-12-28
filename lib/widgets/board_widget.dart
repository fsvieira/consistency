import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:consistency/models/board.dart';
import 'package:consistency/theme.dart';
import 'package:consistency/widgets/item_tile.dart';

const double _kMaxBoardSide = 900;
const double _kCardFactor = 0.44; // side of compact cards = 0.44 * side
const double _kRowStep = 0.26; // horizontal spacing between row card centers
const double _kRowGap = 0.15; // vertical offset of each row from the cell center
const double _kRowTilt = 2.0; // degrees of the outer cards in rows of 3

/// Center offsets (relative to the cell center) of the cards drawn for a cell
/// with [count] visible items, for a cell whose square content region is [side]
/// wide. Drawing order is back-to-front (index 0 is the rearmost card): the top
/// row comes first, then the bottom row.
///
/// One card is drawn large and centered; 2-3 cards fan out below the center.
/// 4-6 cards are laid out in two compact rows (3 on top, the rest on the
/// bottom) so every visible item is shown without a badge. The painter and the
/// hit test share this function so taps always land on the drawn cards.
List<Offset> cardOffsets(int count, double side) {
  if (count <= 1) return const [Offset.zero];
  if (count <= 3) {
    final step = side * 0.15;
    final rise = side * 0.045;
    final half = (count - 1) / 2;
    return List.generate(count, (i) {
      final t = i - half;
      return Offset(t * step, t.abs() * rise);
    });
  }
  final top = (count + 1) ~/ 2;
  final bottom = count - top;
  return [
    for (var i = 0; i < top; i++)
      Offset((i - (top - 1) / 2) * (side * _kRowStep), -(side * _kRowGap)),
    for (var i = 0; i < bottom; i++)
      Offset((i - (bottom - 1) / 2) * (side * _kRowStep), (side * _kRowGap)),
  ];
}

/// Side of the square card region drawn for a cell with [count] visible items,
/// based on the cell's square content region [side].
double cardSide(int count, double side) {
  if (count <= 1) return side * 0.78;
  if (count <= 3) return side * 0.42;
  return side * _kCardFactor;
}

/// Row of the card at [index] for [count] visible items: 0 is the top (back)
/// row, 1 the bottom (front) row. Multi-row layouts only appear for counts
/// greater than 3; smaller counts are treated as a single row.
int cardRow(int index, int count) {
  if (count <= 3) return 0;
  final top = (count + 1) ~/ 2;
  return index < top ? 0 : 1;
}

/// Degrees of rotation of the card at [index] for [count] visible items.
double cardRotation(int index, int count) {
  if (count <= 1) return 0;
  if (count <= 3) {
    final half = (count - 1) / 2;
    return (index - half) * 4;
  }
  final top = (count + 1) ~/ 2;
  final start = index < top ? 0 : top;
  final rowCount = index < top ? top : count - top;
  if (rowCount != 3) return 0;
  final pos = index - start;
  if (pos == 0) return -_kRowTilt;
  if (pos == 2) return _kRowTilt;
  return 0;
}

/// Painter that draws the Consistency board: pastel grid cells, set_0 item
/// images (with colored fallback tiles) and an orange selection ring.
class BoardPainter extends CustomPainter {
  final Board board;
  final int? selectedX;
  final int? selectedY;
  final String? selectedV;
  final Set<int> highlightedCellKeys; // "y*w+x" encoded
  final Set<int> pulseKeys; // cells whose items animate on the last change
  final double pulse; // 0..1 animation value
  final int version;
  final Set<String> highlightKeys; // "x:y:v" encoded marks

  BoardPainter({
    required this.board,
    this.selectedX,
    this.selectedY,
    this.selectedV,
    this.highlightedCellKeys = const {},
    this.pulseKeys = const {},
    this.pulse = 1,
    this.version = 0,
    this.highlightKeys = const {},
  });

  static const Color _selection = kSelectionTeal;
  static const Color _highlightRing = Color(0xFFE09A2E);

  @override
  void paint(Canvas canvas, Size size) {
    final w = board.w.toDouble();
    final h = board.h.toDouble();
    final cellW = size.width / w;
    final cellH = size.height / h;

    int keyOf(int x, int y) => y * board.w + x;

    final cellPaint = Paint()..style = PaintingStyle.fill;
    for (var y = 0; y < board.h; y++) {
      for (var x = 0; x < board.w; x++) {
        final key = keyOf(x, y);
        if (selectedX == x && selectedY == y) {
          cellPaint.color = kSelectionTeal.withValues(alpha: 0.16);
        } else if (highlightedCellKeys.contains(key)) {
          cellPaint.color = kHintAmber.withValues(alpha: 0.55);
        } else {
          cellPaint.color = kBoardRowColors[y % kBoardRowColors.length];
        }
        canvas.drawRect(
          Rect.fromLTWH(x * cellW, y * cellH, cellW, cellH),
          cellPaint,
        );
      }
    }

    final linePaint = Paint()
      ..color = kBoardGridLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var x = 0; x <= w; x++) {
      canvas.drawLine(Offset(x * cellW, 0), Offset(x * cellW, size.height), linePaint);
    }
    for (var y = 0; y <= h; y++) {
      canvas.drawLine(Offset(0, y * cellH), Offset(size.width, y * cellH), linePaint);
    }

    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    for (var y = 0; y < board.h; y++) {
      for (var x = 0; x < board.w; x++) {
        final cell = board.cells[y][x];
        final visible = board.getVisible(cell);
        if (visible.isEmpty) continue;
        final cx = x * cellW + cellW / 2;
        final cy = y * cellH + cellH / 2;
        final pop = pulseKeys.contains(keyOf(x, y));
        final side = math.min(cellW, cellH);

        if (visible.length == 1) {
          _drawItem(
            canvas,
            textPainter,
            visible.first,
            cx,
            cy,
            side * 0.78,
            side * 0.78,
            selected: _isSelected(x, y, visible.first.v),
            pop: pop,
            highlighted: highlightKeys.contains('$x:$y:${visible.first.v}'),
          );
        } else {
          final cardSize = cardSide(visible.length, side);
          final offsets = cardOffsets(visible.length, side);
          // Draw rows back to front (top row, then bottom row) and the
          // highlighted card last so its ring stays in front of the fan.
          final drawOrder = <int>[
            for (var row = 0; row <= 1; row++)
              for (var j = 0; j < offsets.length; j++)
                if (!highlightKeys.contains('$x:$y:${visible[j].v}') &&
                    cardRow(j, visible.length) == row)
                  j,
            for (var row = 0; row <= 1; row++)
              for (var j = 0; j < offsets.length; j++)
                if (highlightKeys.contains('$x:$y:${visible[j].v}') &&
                    cardRow(j, visible.length) == row)
                  j,
          ];
          for (final j in drawOrder) {
            _drawItem(
              canvas,
              textPainter,
              visible[j],
              cx + offsets[j].dx,
              cy + offsets[j].dy,
              cardSize,
              cardSize,
              selected: _isSelected(x, y, visible[j].v),
              small: true,
              pop: pop,
              highlighted: highlightKeys.contains('$x:$y:${visible[j].v}'),
              rotation: cardRotation(j, visible.length),
            );
          }
          if (visible.length > 6) {
            _drawCountBadge(
              canvas,
              textPainter,
              Offset(cx + side * 0.30, cy + side * 0.30),
              visible.length,
              side,
            );
          }
        }
      }
    }
  }

  void _drawCountBadge(
    Canvas canvas,
    TextPainter textPainter,
    Offset center,
    int count,
    double cellSide,
  ) {
    const badgeColor = Color(0xFF9B8A7D);
    final radius = cellSide * 0.135;
    final fill = Paint()..color = badgeColor;
    canvas.drawCircle(center, radius, fill);
    final ring = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, ring);
    textPainter.text = TextSpan(
      text: '$count',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 11,
        fontWeight: FontWeight.w800,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, center.dy - textPainter.height / 2),
    );
    textPainter.text = const TextSpan();
  }

  bool _isSelected(int x, int y, String v) =>
      selectedX == x && selectedY == y && selectedV == v;

  void _drawItem(
    Canvas canvas,
    TextPainter textPainter,
    CellItem item,
    double cx,
    double cy,
    double sizeW,
    double sizeH, {
    required bool selected,
    bool small = false,
    bool pop = false,
    bool highlighted = false,
    double rotation = 0,
  }) {
    double scale = 1;
    double alpha = 1;
    if (pop) {
      final t = Curves.easeOutBack.transform(pulse.clamp(0.0, 1.0));
      scale = 0.55 + 0.45 * t;
      alpha = pulse.clamp(0.0, 1.0);
    }
    final w = sizeW * scale;
    final h = sizeH * scale;
    final rect = Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);

    final rotated = rotation != 0;
    if (rotated) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(rotation * math.pi / 180);
      canvas.translate(-cx, -cy);
    }

    final family = itemFamilyColor(item.v);
    final r = small ? w / 4 : w / 5;

    final fill = Paint()..style = PaintingStyle.fill;
    fill.color = Colors.white.withValues(alpha: 0.9 * alpha);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(r)),
      fill,
    );

    final grad = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          family.withValues(alpha: 0.5 * alpha),
          Colors.white.withValues(alpha: 0.2 * alpha),
        ],
      ).createShader(rect);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(r)), grad);

    final image = ItemImageCache.instance.image(item.v);
    if (image != null) {
      final inset = w * 0.1;
      canvas.save();
      canvas.clipRRect(
        RRect.fromRectAndRadius(rect.deflate(inset), Radius.circular(r - inset)),
      );
      final opacity = Paint()
        ..color = Colors.white.withValues(alpha: alpha)
        ..filterQuality = FilterQuality.medium;
      final dst = rect.deflate(inset);
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        dst,
        opacity,
      );
      canvas.restore();
    } else {
      final label = itemShortLabel(item.v);
      textPainter.text = TextSpan(
        text: label,
        style: TextStyle(
          color: family.withValues(alpha: 0.95 * alpha),
          fontSize: small ? w * 0.42 : w * 0.36,
          fontWeight: FontWeight.w800,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(cx - textPainter.width / 2, cy - textPainter.height / 2),
      );
    }

    if (selected) {
      final outer = Paint()
        ..color = _selection.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.inflate(2.5),
          Radius.circular(r + 3),
        ),
        outer,
      );
      final ring = Paint()
        ..color = _selection
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.inflate(2.5),
          Radius.circular(r + 3),
        ),
        ring,
      );
    } else if (highlighted) {
      final ring = Paint()
        ..color = _highlightRing
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.inflate(2.5),
          Radius.circular(r + 3),
        ),
        ring,
      );
    }

    if (rotated) canvas.restore();
  }

  @override
  bool shouldRepaint(BoardPainter old) =>
      old.board != board ||
      old.selectedX != selectedX ||
      old.selectedY != selectedY ||
      old.selectedV != selectedV ||
      old.highlightedCellKeys != highlightedCellKeys ||
      old.pulseKeys != pulseKeys ||
      old.pulse != pulse ||
      old.version != version ||
      old.highlightKeys != highlightKeys;
}

/// A responsive board widget built with LayoutBuilder + CustomPaint.
class BoardWidget extends StatefulWidget {
  final Board board;
  final int? selectedX;
  final int? selectedY;
  final String? selectedV;
  final Set<int> highlightedCellKeys;
  final void Function(int x, int y, String? v, Offset globalCenter) onCellTap;
  final Set<String> highlightKeys;

  const BoardWidget({
    super.key,
    required this.board,
    this.selectedX,
    this.selectedY,
    this.selectedV,
    this.highlightedCellKeys = const {},
    required this.onCellTap,
    this.highlightKeys = const {},
  });

  @override
  State<BoardWidget> createState() => _BoardWidgetState();
}

class _BoardWidgetState extends State<BoardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _version = 0;
  Set<int> _pulseKeys = const {};
  Map<int, List<String>> _snapshot = const {};

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _snapshot = _visibleSnapshot();
    _ensureImages();
  }

  @override
  void didUpdateWidget(BoardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _visibleSnapshot();
    if (_changedSince(_snapshot, next)) {
      _pulseKeys = _changedKeys(_snapshot, next);
      _version++;
      _controller.forward(from: 0);
    }
    _snapshot = next;
    _ensureImages();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Map<int, List<String>> _visibleSnapshot() {
    final map = <int, List<String>>{};
    for (var y = 0; y < widget.board.h; y++) {
      for (var x = 0; x < widget.board.w; x++) {
        final key = y * widget.board.w + x;
        map[key] = widget.board
            .getVisible(widget.board.cells[y][x])
            .map((item) => item.v)
            .toList()
          ..sort();
      }
    }
    return map;
  }

  bool _changedSince(Map<int, List<String>> a, Map<int, List<String>> b) {
    if (a.length != b.length) return true;
    for (final entry in b.entries) {
      final other = a[entry.key];
      if (other == null || !_sameList(other, entry.value)) return true;
    }
    return false;
  }

  bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Set<int> _changedKeys(
    Map<int, List<String>> a,
    Map<int, List<String>> b,
  ) {
    final keys = <int>{};
    for (final entry in b.entries) {
      final other = a[entry.key];
      if (other == null || !_sameList(other, entry.value)) {
        keys.add(entry.key);
      }
    }
    return keys;
  }

  void _ensureImages() {
    final seen = <String>{};
    for (var y = 0; y < widget.board.h; y++) {
      for (var x = 0; x < widget.board.w; x++) {
        for (final item in widget.board.getVisible(widget.board.cells[y][x])) {
          if (seen.add(item.v) && !ItemImageCache.instance.has(item.v)) {
            ItemImageCache.instance.load(item.v).then((_) {
              if (mounted) setState(() {});
            });
          }
        }
      }
    }
  }

  CellItem _fallbackCard(
    List<Offset> offsets,
    List<CellItem> visible,
    double dx,
    double dy,
    double cx,
    double cy,
  ) {
    var picked = visible.first;
    var bestDist = (dx - cx).abs() + (dy - cy).abs();
    for (var j = 0; j < offsets.length; j++) {
      final d = (dx - (cx + offsets[j].dx)).abs() +
          (dy - (cy + offsets[j].dy)).abs();
      if (d < bestDist) {
        bestDist = d;
        picked = visible[j];
      }
    }
    return picked;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boardW = widget.board.w.toDouble();
        final boardH = widget.board.h.toDouble();
        final side = math.min(
          math.min(
            constraints.maxWidth / boardW,
            constraints.maxHeight / boardH,
          ),
          _kMaxBoardSide / math.max(boardW, boardH),
        );
        final size = Size(boardW * side, boardH * side);
        return GestureDetector(
          onTapUp: (details) {
            final dx = details.localPosition.dx;
            final dy = details.localPosition.dy;
            final cellW = size.width / widget.board.w;
            final cellH = size.height / widget.board.h;
            final x = (dx / cellW).floor().clamp(0, widget.board.w - 1);
            final y = (dy / cellH).floor().clamp(0, widget.board.h - 1);
            final cell = widget.board.cells[y][x];
            final visible = widget.board.getVisible(cell);
            final cx = x * cellW + cellW / 2;
            final cy = y * cellH + cellH / 2;
            // Global position of this cell's center, for the anchored popup.
            final globalCenter =
                details.globalPosition - details.localPosition + Offset(cx, cy);
            if (visible.isEmpty) {
              widget.onCellTap(x, y, null, globalCenter);
              return;
            }
            // Pick the card containing the touch point, testing front cards
            // first (bottom row before top; within a row, rightmost first).
            // Offsets and card size mirror the card positions drawn by the
            // painter, so taps land on the visible front card.
            final side = math.min(cellW, cellH);
            final offsets = cardOffsets(visible.length, side);
            final cardSize = cardSide(visible.length, side);
            CellItem? picked;
            for (var row = 1; row >= 0 && picked == null; row--) {
              for (var j = offsets.length - 1; j >= 0; j--) {
                if (cardRow(j, visible.length) != row) continue;
                final rect = Rect.fromCenter(
                  center: Offset(cx + offsets[j].dx, cy + offsets[j].dy),
                  width: cardSize,
                  height: cardSize,
                );
                if (rect.contains(Offset(dx, dy))) {
                  picked = visible[j];
                  break;
                }
              }
            }
            picked ??= _fallbackCard(offsets, visible, dx, dy, cx, cy);
            widget.onCellTap(x, y, picked.v, globalCenter);
          },
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (context, t, child) {
              return Opacity(
                opacity: t,
                child: Transform.scale(
                  scale: 0.92 + 0.08 * t,
                  child: child,
                ),
              );
            },
            child: Container(
              width: size.width,
              height: size.height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: Colors.white.withValues(alpha: 0.55),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => CustomPaint(
                    size: size,
                    painter: BoardPainter(
                      board: widget.board,
                      selectedX: widget.selectedX,
                      selectedY: widget.selectedY,
                      selectedV: widget.selectedV,
                      highlightedCellKeys: widget.highlightedCellKeys,
                      pulseKeys: _pulseKeys,
                      pulse: _controller.value,
                      version: _version,
                      highlightKeys: widget.highlightKeys,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}