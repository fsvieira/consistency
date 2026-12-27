import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Family palette shared by tiles and the board painter.
const List<Color> kItemFamilyColors = [
  Color(0xFFFF8A50), // orange
  Color(0xFF65C466), // green
  Color(0xFFF5A623), // amber
  Color(0xFFE97070), // red
  Color(0xFF9B7BD8), // purple
  Color(0xFF7ED321), // lime
  Color(0xFFE06090), // pink
  Color(0xFF4AA8E0), // cyan
];

/// Color of the item family (`var_N_M` -> family `N`).
Color itemFamilyColor(String v) {
  final parts = v.split('_');
  final family = parts.length >= 2 ? int.tryParse(parts[1]) ?? 0 : 0;
  return kItemFamilyColors[family % kItemFamilyColors.length];
}

/// Asset path of `var_N_M` inside set_0.
String itemAssetPath(String v) {
  final parts = v.split('_');
  if (parts.length < 3) return 'assets/res/sets/set_0/$v.png';
  return 'assets/res/sets/set_0/${parts[0]}_${parts[1]}/$v.png';
}

/// Short `NM` label used as fallback text on the tile.
String itemShortLabel(String v) {
  final parts = v.split('_');
  return parts.length >= 3 ? '${parts[1]}${parts[2]}' : v;
}

/// Decodes and caches item images as raw [ui.Image] for the board painter.
class ItemImageCache {
  ItemImageCache._();
  static final ItemImageCache instance = ItemImageCache._();

  final Map<String, ui.Image> _cache = <String, ui.Image>{};
  final Map<String, Future<ui.Image?>> _pending =
      <String, Future<ui.Image?>>{};

  bool has(String v) => _cache.containsKey(v);

  ui.Image? image(String v) => _cache[v];

  Future<ui.Image?> load(String v) {
    if (_cache.containsKey(v)) return Future.value(_cache[v]);
    final pending = _pending[v];
    if (pending != null) return pending;
    final future = _decode(v);
    _pending[v] = future;
    return future;
  }

  Future<ui.Image?> _decode(String v) async {
    try {
      final data = await rootBundle.load(itemAssetPath(v));
      final image = await decodeImageFromList(data.buffer.asUint8List());
      _cache[v] = image;
      return image;
    } catch (_) {
      return null;
    } finally {
      _pending.remove(v);
    }
  }

  void preload(String v) => load(v);
}

/// Renders one item: set_0 image over a pastel family tile, with a colored
/// label fallback when the image is missing, plus optional selection ring,
/// grayscale (hidden) and scale/opacity animation states.
class ItemTile extends StatelessWidget {
  final String v;
  final double size;
  final double scale;
  final bool selected;
  final bool grayscale;
  final double opacity;

  const ItemTile({
    super.key,
    required this.v,
    this.size = 48,
    this.scale = 1,
    this.selected = false,
    this.grayscale = false,
    this.opacity = 1,
  });

  @override
  Widget build(BuildContext context) {
    final family = itemFamilyColor(v);
    final back = family.withValues(alpha: 0.3);
    final r = size * 0.24;

    Widget child = ClipRRect(
      borderRadius: BorderRadius.circular(r),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(r),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [back, Colors.white.withValues(alpha: 0.4)],
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: EdgeInsets.all(size * 0.08),
                child: Image.asset(
                  itemAssetPath(v),
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stack) =>
                      _FallbackLabel(v: v, size: size, color: family),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (grayscale) {
      child = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0, 0, 0, 1, 0,
        ]),
        child: child,
      );
    }

    child = Opacity(opacity: opacity, child: child);

    final widget = AnimatedScale(
      scale: scale,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutBack,
      child: SizedBox(width: size, height: size, child: child),
    );

    if (selected) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r + 2),
          border: Border.all(color: const Color(0xFFFFA500), width: 2.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFA500).withValues(alpha: 0.45),
              blurRadius: 6,
              spreadRadius: 1,
            ),
          ],
        ),
        child: widget,
      );
    }
    return widget;
  }
}

class _FallbackLabel extends StatelessWidget {
  final String v;
  final double size;
  final Color color;

  const _FallbackLabel({required this.v, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        itemShortLabel(v),
        style: TextStyle(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}