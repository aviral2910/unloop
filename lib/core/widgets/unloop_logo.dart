import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class UnloopLogo extends HookWidget {
  final double size;
  final Color? primaryColor;
  final Color? secondaryColor;
  final bool reverseRotation;

  const UnloopLogo({
    super.key,
    this.size = 120.0,
    this.primaryColor,
    this.secondaryColor,
    this.reverseRotation = false,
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
                reverseRotation: reverseRotation,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FlipYGradientTransform extends GradientTransform {
  const _FlipYGradientTransform();
  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.identity()..scale(1.0, -1.0, 1.0);
  }
}

class _ModernUnloopPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color secondaryColor;
  final bool reverseRotation;

  _ModernUnloopPainter({
    required this.progress,
    required this.primaryColor,
    required this.secondaryColor,
    this.reverseRotation = false,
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
      final originalSpeed = ring['speed'] as double;
      final speed = reverseRotation ? -originalSpeed : originalSpeed;
      final offsetAngle = ring['offset'] as double;
      final strokeScale = ring['stroke'] as double;

      const tailColor = Color(0xFFC5832B);
      const middleColor = Color(0xFFFFD700);
      const headColor = Color(0xFFFFF8DC);

      final tailFadeColor = tailColor.withValues(alpha: 0.0);
      final colorsList = [tailFadeColor, tailColor, middleColor, headColor];
      final stopsList = const [0.0, 0.2, 0.6, 1.0];

      // Fading gradient (tail is always at 0, head is at sweep)
      final gradient = SweepGradient(
        startAngle: 0.0,
        endAngle: sweep,
        colors: colorsList,
        stops: stopsList,
        transform: speed < 0 ? const _FlipYGradientTransform() : null,
      );

      final maxW = maxRadius * strokeScale;

      // Build a perfect mathematically tapered path (comet shape)
      final path = Path();
      const steps = 60;

      // Outer edge
      for (int i = 0; i <= steps; i++) {
        final t = i / steps;
        final a = t * sweep;
        // Taper width from 0 (at tail) to maxW (at head)
        // We use a slight curve `pow(t, 0.8)` for a more elegant taper
        final w = maxW * pow(t, 0.8);
        final rOuter = r + w / 2;
        if (i == 0) {
          path.moveTo(rOuter * cos(a), rOuter * sin(a));
        } else {
          path.lineTo(rOuter * cos(a), rOuter * sin(a));
        }
      }
      // Inner edge
      for (int i = steps; i >= 0; i--) {
        final t = i / steps;
        final a = t * sweep;
        final w = maxW * pow(t, 0.8);
        final rInner = r - w / 2;
        path.lineTo(rInner * cos(a), rInner * sin(a));
      }
      path.close();

      final paint = Paint()
        ..style = PaintingStyle.fill
        ..shader = gradient.createShader(
          Rect.fromCircle(center: Offset.zero, radius: r),
        );

      final glowPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = middleColor.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16.0);

      canvas.save();
      canvas.translate(center.dx, center.dy);
      final actualOffset = speed < 0 ? -offsetAngle : offsetAngle;
      canvas.rotate((progress * 2 * pi * speed) + actualOffset);

      // Flip drawing direction so counter-clockwise rings fly head-first!
      if (speed < 0) {
        canvas.scale(1.0, -1.0);
      }

      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, paint);

      // Draw head cap to make the leading edge perfectly round
      final headPos = Offset(r * cos(sweep), r * sin(sweep));
      canvas.drawCircle(headPos, maxW / 2, Paint()..color = headColor);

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
