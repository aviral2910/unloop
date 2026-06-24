import 'dart:ui' as ui;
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
    // Animation controller for continuous rotation
    final rotationController = useAnimationController(
      duration: const Duration(seconds: 24), // Slow majestic rotation
    );

    // Intro sequence: drawing the rings one by one
    final introController = useAnimationController(
      duration: const Duration(
        milliseconds: 8000,
      ), // 8.0s total intro for a majestic feel
    );

    useEffect(() {
      rotationController.repeat();
      introController.forward();
      return null;
    }, const []);

    return Material(
      color: const Color(0xFF1A1A1A), // Matches background precisely
      child: Center(
        child: Hero(
          tag: 'unloop_logo',
          child: SizedBox(
            width: 320,
            height: 320,
            child: AnimatedBuilder(
              animation: Listenable.merge([
                rotationController,
                introController,
              ]),
              builder: (context, child) {
                return CustomPaint(
                  painter: _OverlayUnloopPainter(
                    progress: rotationController.value,
                    introProgress: introController.value,
                  ),
                );
              },
            ),
          ),
        ),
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

class _OverlayUnloopPainter extends CustomPainter {
  final double progress;
  final double introProgress;

  _OverlayUnloopPainter({required this.progress, required this.introProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width, size.height) / 2;

    // Ordered from innermost to outermost so outer lines draw over inner lines
    final rings = [
      {
        'radius': 0.35, // INNER
        'introStart': 0.0,
        'introEnd': 0.33,
        'targetSweep': 1.85 * pi,
        'speed': 3.0,
        'offset': 0.0,
        'stroke': 0.08,
      },
      {
        'radius': 0.60, // MIDDLE
        'introStart': 0.33,
        'introEnd': 0.66,
        'targetSweep': 1.75 * pi,
        'speed': -2.0,
        'offset': pi / 2,
        'stroke': 0.06,
      },
      {
        'radius': 0.85, // OUTER
        'introStart': 0.66,
        'introEnd': 1.0,
        'targetSweep': 1.65 * pi,
        'speed': 1.0,
        'offset': pi,
        'stroke': 0.05,
      },
    ];

    for (final ring in rings) {
      final introStart = ring['introStart'] as double;
      final introEnd = ring['introEnd'] as double;

      double ringIntro = (introProgress - introStart) / (introEnd - introStart);
      ringIntro = ringIntro.clamp(0.0, 1.0);
      ringIntro = Curves.easeInOutCubic.transform(ringIntro);

      if (ringIntro <= 0.0) continue; // Don't draw if not started

      final r = maxRadius * (ring['radius'] as double);
      final targetSweep = ring['targetSweep'] as double;
      final speed = ring['speed'] as double;
      final offsetAngle = ring['offset'] as double;
      final strokeScale = ring['stroke'] as double;

      final rect = Rect.fromCircle(center: Offset.zero, radius: r);

      const tailColor = Color(0xFFC5832B);
      const middleColor = Color(0xFFFFD700);
      const headColor = Color(0xFFFFF8DC);

      // Map gradient exactly to currentSweep
      final maxW = maxRadius * strokeScale;
      final tailFadeColor = tailColor.withValues(alpha: 0.0);

      final gradient = SweepGradient(
        startAngle: 0.0,
        endAngle: targetSweep,
        colors: [tailFadeColor, tailColor, middleColor, headColor],
        stops: const [0.0, 0.2, 0.6, 1.0],
        transform: speed < 0 ? const _FlipYGradientTransform() : null,
      );

      Color getGradientColorAtT(double t) {
        t = t.clamp(0.0, 1.0);
        if (t <= 0.2) return Color.lerp(tailFadeColor, tailColor, t / 0.2)!;
        if (t <= 0.6)
          return Color.lerp(tailColor, middleColor, (t - 0.2) / 0.4)!;
        return Color.lerp(middleColor, headColor, (t - 0.6) / 0.4)!;
      }

      // Path math for laser approaching and forming ring tangentially
      const incomingLength = 400.0;
      const cometLength = 300.0;
      final arcLength = r * targetSweep;
      final totalLength = incomingLength + arcLength;

      final headDistance = ringIntro * totalLength;
      final tailDistance = min(
        incomingLength,
        max(0.0, headDistance - cometLength),
      );

      Offset getPositionForDistance(double d) {
        if (d <= incomingLength) return Offset(r, -incomingLength + d);
        double a = (d - incomingLength) / r;
        return Offset(r * cos(a), r * sin(a));
      }

      Offset getNormalForDistance(double d) {
        if (d <= incomingLength) return const Offset(1.0, 0.0);
        double a = (d - incomingLength) / r;
        return Offset(cos(a), sin(a));
      }

      Path buildTaperedPolygon(double startD, double endD) {
        Path path = Path();
        if (endD <= startD) return path;

        int steps = max(2, ((endD - startD) / 5).ceil());

        // Outer edge
        for (int i = 0; i <= steps; i++) {
          double d = startD + (endD - startD) * (i / steps);
          double t = (d - tailDistance) / max(0.1, headDistance - tailDistance);
          double w = maxW * pow(t.clamp(0.0, 1.0), 0.8);

          Offset p = getPositionForDistance(d);
          Offset n = getNormalForDistance(d);
          Offset outerPoint = p + n * (w / 2);

          if (i == 0)
            path.moveTo(outerPoint.dx, outerPoint.dy);
          else
            path.lineTo(outerPoint.dx, outerPoint.dy);
        }

        // Inner edge
        for (int i = steps; i >= 0; i--) {
          double d = startD + (endD - startD) * (i / steps);
          double t = (d - tailDistance) / max(0.1, headDistance - tailDistance);
          double w = maxW * pow(t.clamp(0.0, 1.0), 0.8);

          Offset p = getPositionForDistance(d);
          Offset n = getNormalForDistance(d);
          Offset innerPoint = p - n * (w / 2);

          path.lineTo(innerPoint.dx, innerPoint.dy);
        }

        path.close();
        return path;
      }

      canvas.save();
      canvas.translate(center.dx, center.dy);
      final actualOffset = speed < 0 ? -offsetAngle : offsetAngle;
      canvas.rotate((progress * 2 * pi * speed) + actualOffset);

      // Flip drawing direction if the ring spins counter-clockwise
      if (speed < 0) {
        canvas.scale(1.0, -1.0);
      }

      // Draw continuous glow
      final fullPoly = buildTaperedPolygon(tailDistance, headDistance);
      final glowPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = middleColor.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16.0);
      canvas.drawPath(fullPoly, glowPaint);

      // Split rendering for solid colors
      final straightTail = min(incomingLength, tailDistance);
      final straightHead = min(incomingLength, headDistance);
      final arcTail = max(0.0, tailDistance - incomingLength);
      final arcHead = max(0.0, headDistance - incomingLength);

      // Straight part (LinearGradient)
      if (straightHead > straightTail) {
        final straightPoly = buildTaperedPolygon(straightTail, straightHead);
        double tStart =
            (straightTail - tailDistance) /
            max(0.1, headDistance - tailDistance);
        double tEnd =
            (straightHead - tailDistance) /
            max(0.1, headDistance - tailDistance);

        final paint = Paint()
          ..style = PaintingStyle.fill
          ..shader = ui.Gradient.linear(
            Offset(r, -incomingLength + straightTail),
            Offset(r, -incomingLength + straightHead),
            [getGradientColorAtT(tStart), getGradientColorAtT(tEnd)],
          );
        canvas.drawPath(straightPoly, paint);
      }

      // Arc part (SweepGradient)
      if (arcHead > arcTail) {
        final arcPoly = buildTaperedPolygon(
          arcTail + incomingLength,
          arcHead + incomingLength,
        );
        final paint = Paint()
          ..style = PaintingStyle.fill
          ..shader = gradient.createShader(rect);
        canvas.drawPath(arcPoly, paint);
      }

      // Draw head cap circle
      final headPos = getPositionForDistance(headDistance);
      canvas.drawCircle(headPos, maxW / 2, Paint()..color = headColor);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _OverlayUnloopPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.introProgress != introProgress;
  }
}
