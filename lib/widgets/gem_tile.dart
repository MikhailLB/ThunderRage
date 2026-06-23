import 'package:flutter/material.dart';

import '../models/gem.dart';

/// A single rendered gem. Plays a pop/shrink animation when [gem.clearing] is
/// set, and highlights itself when selected by the player.
class GemTile extends StatelessWidget {
  const GemTile({
    super.key,
    required this.gem,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final Gem gem;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final clearing = gem.clearing;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: clearing ? 0.0 : (selected ? 1.08 : 1.0),
        duration: Duration(milliseconds: clearing ? 200 : 140),
        curve: clearing ? Curves.easeIn : Curves.easeOut,
        child: AnimatedOpacity(
          opacity: clearing ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Padding(
            padding: EdgeInsets.all(size * 0.06),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.22),
                gradient: RadialGradient(
                  colors: [
                    gem.type.glow.withValues(alpha: selected ? 0.55 : 0.28),
                    Colors.transparent,
                  ],
                  radius: 0.85,
                ),
                border: selected
                    ? Border.all(color: Colors.white, width: 2)
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: gem.type.glow.withValues(alpha: selected ? 0.8 : 0.4),
                    blurRadius: selected ? 16 : 8,
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(size * 0.04),
                child: Image.asset(
                  gem.type.asset,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
