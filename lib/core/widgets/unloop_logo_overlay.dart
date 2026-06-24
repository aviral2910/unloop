import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

void showUnloopLogoOverlay(BuildContext context) {
  showGeneralDialog(
    context: context,
    pageBuilder: (context, animation, secondaryAnimation) {
      return const UnloopLogoOverlay();
    },
    barrierDismissible: true,
    barrierLabel: 'Unloop Logo Overlay',
    barrierColor: Colors.black87,
    transitionDuration: const Duration(milliseconds: 600),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      );
    },
  );
}

class UnloopLogoOverlay extends HookWidget {
  const UnloopLogoOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    // Continuous rotation
    final rotationController = useAnimationController(
      duration: const Duration(seconds: 24),
    );
    
    // Intro sequence: drawing the rings one by one
    final introController = useAnimationController(
      duration: const Duration(milliseconds: 4500), // 4.5s total intro
    );

    useEffect(() {
      rotationController.repeat();
      introController.forward();
      return null;
    }, []);

    final themePrimary = Theme.of(context).colorScheme.primary;
    final themeSecondary = Theme.of(context).colorScheme.secondary;

    return GestureDetector(
      onTap: () => Navigator.of(context).pop(), // Tap anywhere to dismiss
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Hero(
            tag: 'unloop_logo_hero',
            child: SizedBox(
              width: 320,
              height: 320,
              child: AnimatedBuilder(
                animation: Listenable.merge([rotationController, introController]),
                builder: (context, child) {
                  return CustomPaint(
                    painter: _OverlayUnloopPainter(
                      progress: rotationController.value,
                      introProgress: introController.value,
                      primaryColor: themePrimary,
                      secondaryColor: themeSecondary,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OverlayUnloopPainter extends CustomPainter {
  final double progress;
  final double introProgress;
  final Color primaryColor;
  final Color secondaryColor;

  _OverlayUnloopPainter({
    required this.progress,
    required this.introProgress,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    final rings = [
      {
        'radius': 0.85,
        'speed': 1.0,
        'targetSweep': 1.85 * pi,
        'offset': 0.0,
        'stroke': 0.12,
        'introStart': 0.66,
        'introEnd': 1.0,
      },
      {
        'radius': 0.60,
        'speed': -2.0,
        'targetSweep': 1.65 * pi,
        'offset': pi / 2,
        'stroke': 0.10,
        'introStart': 0.33,
        'introEnd': 0.66,
      },
      {
        'radius': 0.35,
        'speed': 3.0,
        'targetSweep': 1.45 * pi,
        'offset': pi,
        'stroke': 0.08,
        'introStart': 0.0,
        'introEnd': 0.33,
      },
    ];

    for (final ring in rings) {
      final introStart = ring['introStart'] as double;
      final introEnd = ring['introEnd'] as double;
      
      // Calculate how far along this ring's intro animation is
      double ringIntro = (introProgress - introStart) / (introEnd - introStart);
      ringIntro = ringIntro.clamp(0.0, 1.0);
      ringIntro = Curves.easeInOutCubic.transform(ringIntro);

      if (ringIntro <= 0.0) continue; // Don't draw if not started

      final r = maxRadius * (ring['radius'] as double);
      final targetSweep = ring['targetSweep'] as double;
      final currentSweep = targetSweep * ringIntro; // Animated sweep
      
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

      // Map gradient exactly to currentSweep
      final gradient = SweepGradient(
        startAngle: 0.0,
        endAngle: max(0.01, currentSweep),
        colors: [startColor, middleColor, endColor],
        stops: const [0.0, 0.6, 1.0],
      );

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = maxRadius * strokeScale
        ..strokeCap = StrokeCap.butt // Use butt to prevent SweepGradient cap bleeding
        ..shader = gradient.createShader(rect);

      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = maxRadius * strokeScale
        ..strokeCap = StrokeCap.round // Glow is solid, so round cap is fine
        ..color = middleColor.withValues(alpha: 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0);

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate((progress * 2 * pi * speed) + offsetAngle);

      canvas.drawArc(rect, 0, currentSweep, false, glowPaint);
      canvas.drawArc(rect, 0, currentSweep, false, paint);

      // Manually draw the circular caps to guarantee they have the exact correct color
      final startOffset = Offset(r * cos(0.0), r * sin(0.0));
      final endOffset = Offset(r * cos(currentSweep), r * sin(currentSweep));
      
      final capRadius = (maxRadius * strokeScale) / 2;
      canvas.drawCircle(startOffset, capRadius, Paint()..color = startColor);
      canvas.drawCircle(endOffset, capRadius, Paint()..color = endColor);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _OverlayUnloopPainter oldDelegate) {
    return oldDelegate.progress != progress ||
           oldDelegate.introProgress != introProgress ||
           oldDelegate.primaryColor != primaryColor ||
           oldDelegate.secondaryColor != secondaryColor;
  }
}
