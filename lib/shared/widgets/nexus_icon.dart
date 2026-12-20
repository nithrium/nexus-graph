import 'package:flutter/material.dart';
import '../../core/theme/nexus_theme.dart';

class NexusIcon extends StatelessWidget {
  final String assetPath;
  final double size;
  final Color glowColor;
  final double borderRadius;

  const NexusIcon({
    super.key,
    required this.assetPath,
    this.size = 40,
    this.glowColor = NexusColors.cyan,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: const Color(0xFF0B1120),
        border: Border.all(
          color: glowColor.withValues(alpha: 0.35),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.18),
            blurRadius: 14,
            spreadRadius: 0,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          color: NexusColors.cardElevated,
          alignment: Alignment.center,
          child: Container(
            width: size * 0.42,
            height: size * 0.42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [glowColor, NexusColors.violet],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
