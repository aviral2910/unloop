import 'package:flutter/material.dart';
import 'package:unloop/core/widgets/unloop_logo.dart';
import 'package:unloop/core/widgets/unloop_logo_overlay.dart';

class UnloopAppTitle extends StatelessWidget {
  final double size;
  final String heroTag;

  const UnloopAppTitle({
    super.key,
    required this.size,
    this.heroTag = 'unloop_logo_hero',
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showUnloopLogoOverlay(context),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'UNL',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
              fontSize: size,
            ),
          ),
          Hero(
            tag: heroTag,
            child: UnloopLogo(size: size),
          ),
          const SizedBox(width: 2),
          RotatedBox(
            quarterTurns: 2,
            child: UnloopLogo(size: size, reverseRotation: true),
          ),
          Text(
            'P',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
              fontSize: size,
            ),
          ),
        ],
      ),
    );
  }
}
