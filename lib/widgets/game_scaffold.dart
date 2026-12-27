import 'package:flutter/material.dart';
import 'package:consistency/theme.dart';

/// Scaffold with the app's light gradient background and subtle top
/// decoration, used by every screen.
class GameScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final FloatingActionButton? floatingActionButton;

  const GameScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: kBackgroundGradient,
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
            top: -80,
            right: -60,
            child: _DecorativeBlob(color: Color(0x66FF9E5E), size: 220),
          ),
          const Positioned(
            top: 60,
            left: -70,
            child: _DecorativeBlob(color: Color(0x55FFC97A), size: 180),
          ),
          const Positioned(
            bottom: -90,
            left: 40,
            child: _DecorativeBlob(color: Color(0x44FF8F6B), size: 240),
          ),
          SafeArea(
            bottom: false,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: appBar,
              body: body,
              bottomNavigationBar: bottomNavigationBar,
              floatingActionButton: floatingActionButton,
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorativeBlob extends StatelessWidget {
  final Color color;
  final double size;

  const _DecorativeBlob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}