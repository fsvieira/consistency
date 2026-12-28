import 'dart:math';

import 'package:flutter/material.dart';
import 'package:consistency/l10n/app_localizations.dart';
import 'package:consistency/widgets/clue_chip.dart' show clueColor;

/// Custom confetti rain (no external packages) layered above the victory card.
class ConfettiOverlay extends StatefulWidget {
  final String title;
  final String message;
  final VoidCallback onDone;

  const ConfettiOverlay({
    super.key,
    required this.title,
    required this.message,
    required this.onDone,
  });

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this)
      ..duration = const Duration(milliseconds: 2600)
      ..forward();
    final rnd = Random(7);
    _pieces = List.generate(
      70,
      (i) => _ConfettiPiece(
        x: rnd.nextDouble(),
        delay: rnd.nextDouble() * 0.7,
        size: 6 + rnd.nextDouble() * 9,
        speed: 0.55 + rnd.nextDouble() * 0.9,
        color: clueColor(i),
        sway: 18 + rnd.nextDouble() * 34,
        phase: rnd.nextDouble() * 2 * pi,
        rot: rnd.nextDouble() * 2 * pi,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black38,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _ConfettiPainter(
                t: _controller.value,
                pieces: _pieces,
              ),
            ),
          ),
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final s = Curves.easeOutBack
                    .transform((_controller.value * 2.2).clamp(0.0, 1.0));
                return Transform.scale(
                  scale: 0.8 + 0.2 * s,
                  child: Opacity(
                    opacity: (_controller.value * 3).clamp(0.0, 1.0),
                    child: child,
                  ),
                );
              },
              child: _VictoryCard(
                title: widget.title,
                message: widget.message,
                onDone: widget.onDone,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VictoryCard extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onDone;

  const _VictoryCard({
    required this.title,
    required this.message,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 36),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 12, 28, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.celebration, size: 56, color: scheme.primary),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onDone,
              icon: const Icon(Icons.arrow_forward),
              label: Text(
                l10n.continue_,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfettiPiece {
  final double x;
  final double delay;
  final double size;
  final double speed;
  final Color color;
  final double sway;
  final double phase;
  final double rot;

  const _ConfettiPiece({
    required this.x,
    required this.delay,
    required this.size,
    required this.speed,
    required this.color,
    required this.sway,
    required this.phase,
    required this.rot,
  });
}

class _ConfettiPainter extends CustomPainter {
  final double t;
  final List<_ConfettiPiece> pieces;

  _ConfettiPainter({required this.t, required this.pieces});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in pieces) {
      final local = ((t - p.delay) * p.speed).clamp(0.0, 1.2);
      if (local <= 0 || local >= 1.0) continue;
      final y = local * (size.height + 24) - 12;
      final x = p.x * size.width + sin(p.phase + t * 5.5 + p.x * 12) * p.sway;
      final rect = Rect.fromCenter(
        center: Offset(x, y),
        width: p.size,
        height: p.size * 0.6,
      );
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rot + local * 6);
      paint.color = p.color;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.translate(-x, -y),
          Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => oldDelegate.t != t;
}