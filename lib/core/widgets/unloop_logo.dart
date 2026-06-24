import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class UnloopLogo extends HookWidget {
  final double size;
  final Color? primaryColor;
  final Color? secondaryColor;

  const UnloopLogo({
    super.key,
    this.size = 120.0,
    this.primaryColor,
    this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Slow, continuous rotation for the unlooping effect (24s is calmer)
    final rotationController = useAnimationController(
      duration: const Duration(seconds: 24),
    );

    // 2. Calming 'breathing' scale effect (4-second inhale/exhale)
    final breathController = useAnimationController(
      duration: const Duration(seconds: 4),
    );

    useEffect(() {
      rotationController.repeat();
      breathController.repeat(reverse: true);
      return null;
    }, []);

    // Use the decided theme colors if none are provided
    final themePrimary =
        primaryColor ?? Theme.of(context).colorScheme.primary; // Gold
    final themeSecondary =
        secondaryColor ?? Theme.of(context).colorScheme.secondary; // Titanium

    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: Listenable.merge([rotationController, breathController]),
        builder: (context, child) {
          // Smooth easing for the breathing scale (between 95% and 100% size)
          final scale =
              0.95 +
              (0.05 * Curves.easeInOutSine.transform(breathController.value));

          return Transform.scale(
            scale: scale,
            child: CustomPaint(
              painter: _ModernUnloopPainter(
                progress: rotationController.value,
                primaryColor: themePrimary,
                secondaryColor: themeSecondary,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ModernUnloopPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color secondaryColor;

  _ModernUnloopPainter({
    required this.progress,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // Modernized Rings: Reduced to 3.
    // Meticulously sized so gaps occasionally align to create an "unlooped" exit.
    final rings = [
      {
        'radius': 0.85,
        'speed': 1.0,
        'sweep': 1.85 * pi,
        'offset': 0.0,
        'stroke': 0.12,
      },
      {
        'radius': 0.60,
        'speed': -2.0, // Integer speed for perfect seamless looping
        'sweep': 1.65 * pi,
        'offset': pi / 2,
        'stroke': 0.10,
      },
      {
        'radius': 0.35,
        'speed': 3.0, // Integer speed for perfect seamless looping
        'sweep': 1.45 * pi,
        'offset': pi,
        'stroke': 0.08,
      },
    ];

    for (final ring in rings) {
      final r = maxRadius * (ring['radius'] as double);
      final sweep = ring['sweep'] as double;
      final speed = ring['speed'] as double;
      final offsetAngle = ring['offset'] as double;
      final strokeScale = ring['stroke'] as double;

      final rect = Rect.fromCircle(center: Offset.zero, radius: r);

      const tailColor = Color(0xFFC5832B);
      const middleColor = Color(0xFFFFD700);
      const headColor = Color(0xFFFFF8DC);

      final isClockwise = speed > 0;
      final startColor = isClockwise ? tailColor : headColor;
      final endColor = isClockwise ? headColor : tailColor;

      final gradient = SweepGradient(
        startAngle: 0.0,
        endAngle: sweep,
        colors: [startColor, middleColor, endColor],
        stops: const [0.0, 0.6, 1.0],
      );

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = maxRadius * strokeScale
        ..strokeCap = StrokeCap
            .butt // Use butt to prevent SweepGradient cap bleeding
        ..shader = gradient.createShader(rect);

      // Soft ambient glow using the middle gold color
      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = maxRadius * strokeScale
        ..strokeCap = StrokeCap.round
        ..color = middleColor.withValues(alpha: 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0);

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate((progress * 2 * pi * speed) + offsetAngle);

      canvas.drawArc(rect, 0, sweep, false, glowPaint);
      canvas.drawArc(rect, 0, sweep, false, paint);

      // Manually draw the circular caps to guarantee they have the exact correct color
      final startOffset = Offset(r * cos(0.0), r * sin(0.0));
      final endOffset = Offset(r * cos(sweep), r * sin(sweep));

      final capRadius = (maxRadius * strokeScale) / 2;
      canvas.drawCircle(startOffset, capRadius, Paint()..color = startColor);
      canvas.drawCircle(endOffset, capRadius, Paint()..color = endColor);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ModernUnloopPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}
