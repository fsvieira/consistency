import 'package:flutter/material.dart';
import 'package:consistency/models/board.dart';
import 'package:consistency/theme.dart';
import 'package:consistency/widgets/item_tile.dart';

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
  final bool tryMode;
  final Set<String> triedKeys; // "x:y:v" encoded marks

  BoardPainter({
    required this.board,
    this.selectedX,
    this.selectedY,
    this.selectedV,
    this.highlightedCellKeys = const {},
    this.pulseKeys = const {},
    this.pulse = 1,
    this.version = 0,
    this.tryMode = false,
    this.triedKeys = const {},
  });

  static const Color _selection = Color(0xFFFFA500);
  static const Color _tryRing = Color(0xFF2AA198);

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
          cellPaint.color = kBoardCellHint.withValues(alpha: 0.55);
        } else if (highlightedCellKeys.contains(key)) {
          cellPaint.color = kBoardCellHint.withValues(alpha: 0.7);
        } else {
          cellPaint.color = (x + y) % 2 == 0 ? kBoardCellA : kBoardCellB;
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
      ..strokeWidth = 1;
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

        if (visible.length == 1) {
          _drawItem(
            canvas,
            textPainter,
            visible.first,
            cx,
            cy,
            cellW * 0.52,
            cellH * 0.52,
            selected: _isSelected(x, y, visible.first.v),
            pop: pop,
            tried: tryMode && triedKeys.contains('$x:$y:${visible.first.v}'),
          );
        } else {
          final cols = visible.length <= 2 ? visible.length : 3;
          final rows = (visible.length / cols).ceil();
          final itemW = cellW * 0.3;
          final itemH = cellH * 0.3;
          for (var j = 0; j < visible.length; j++) {
            final col = j % cols;
            final row = j ~/ cols;
            final ox = (col - (cols - 1) / 2) * (itemW * 1.05);
            final oy = (row - (rows - 1) / 2) * (itemH * 1.05);
            _drawItem(
              canvas,
              textPainter,
              visible[j],
              cx + ox,
              cy + oy,
              itemW,
              itemH,
              selected: _isSelected(x, y, visible[j].v),
              small: true,
              pop: pop,
              tried: tryMode && triedKeys.contains('$x:$y:${visible[j].v}'),
            );
          }
        }
      }
    }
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
    bool tried = false,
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
          family.withValues(alpha: 0.35 * alpha),
          Colors.white.withValues(alpha: 0.15 * alpha),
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
      if (tryMode && !tried) {
        opacity.colorFilter = const ColorFilter.matrix(<double>[
          0.393, 0.769, 0.189, 0, 0,
          0.349, 0.686, 0.168, 0, 0,
          0.272, 0.534, 0.131, 0, 0,
          0, 0, 0, 1, 0,
        ]);
      }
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
    } else if (tryMode && tried) {
      final ring = Paint()
        ..color = _tryRing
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
      old.tryMode != tryMode ||
      old.triedKeys != triedKeys;
}

/// A responsive board widget built with LayoutBuilder + CustomPaint.
class BoardWidget extends StatefulWidget {
  final Board board;
  final int? selectedX;
  final int? selectedY;
  final String? selectedV;
  final Set<int> highlightedCellKeys;
  final void Function(int x, int y, String? v) onCellTap;
  final bool tryMode;
  final Set<String> triedKeys;

  const BoardWidget({
    super.key,
    required this.board,
    this.selectedX,
    this.selectedY,
    this.selectedV,
    this.highlightedCellKeys = const {},
    required this.onCellTap,
    this.tryMode = false,
    this.triedKeys = const {},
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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(
          constraints.maxWidth.clamp(200, 700),
          constraints.maxHeight.clamp(200, 700),
        );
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
            if (visible.isEmpty) {
              widget.onCellTap(x, y, null);
              return;
            }
            // Tap the item closest to the touch point within the cell,
            final cx = x * cellW + cellW / 2;
            final cy = y * cellH + cellH / 2;
            CellItem picked = visible.first;
            var bestDist = (dx - cx).abs() + (dy - cy).abs();
            for (var j = 0; j < visible.length; j++) {
              final cols = visible.length <= 2 ? visible.length : 3;
              final rows = (visible.length / cols).ceil();
              final itemW = cellW * 0.3;
              final itemH = cellH * 0.3;
              final col = j % cols;
              final row = j ~/ cols;
              final ox = (col - (cols - 1) / 2) * (itemW * 1.05);
              final oy = (row - (rows - 1) / 2) * (itemH * 1.05);
              final d = (dx - (cx + ox)).abs() + (dy - (cy + oy)).abs();
              if (d < bestDist) {
                bestDist = d;
                picked = visible[j];
              }
            }
            widget.onCellTap(x, y, picked.v);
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
                      tryMode: widget.tryMode,
                      triedKeys: widget.triedKeys,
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