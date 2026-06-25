import 'dart:math';
import 'package:flutter/material.dart';

class StreakPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final double rotationProgress; // 0.0 to 1.0
  final double breathProgress; // 0.0 to 1.0
  final Color primaryColor; // Gold
  final Color secondaryColor; // Titanium

  StreakPainter({
    required this.progress,
    required this.rotationProgress,
    required this.breathProgress,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width / 2, size.height / 2);

    // 1. Decorative, slow spinning outer rings
    _drawOrbitalRings(canvas, center, maxRadius);

    // 2. Main Progress Comet
    _drawProgressComet(canvas, center, maxRadius);
  }

  void _drawOrbitalRings(Canvas canvas, Offset center, double maxRadius) {
    Color ringColor;
    Color glowColor;

    final double tInhale = 4 / 19;
    final double tHold = 11 / 19;

    final Color titaniumRing = secondaryColor.withValues(alpha: 0.1);
    final Color titaniumGlow = secondaryColor.withValues(alpha: 0.15);

    final Color goldRing = primaryColor.withValues(alpha: 0.15);
    final Color goldGlow = primaryColor.withValues(alpha: 0.3);

    final Color whiteGoldRing = const Color(0xFFFFF8DC).withValues(alpha: 0.25);
    final Color whiteGoldGlow = const Color(0xFFFFF8DC).withValues(alpha: 0.4);

    final double transitionDuration = 0.6 / 19.0; // 600ms out of 19s

    if (breathProgress <= tInhale) {
      if (breathProgress < transitionDuration) {
        final double t = breathProgress / transitionDuration;
        ringColor = Color.lerp(titaniumRing, goldRing, t)!;
        glowColor = Color.lerp(titaniumGlow, goldGlow, t)!;
      } else {
        ringColor = goldRing;
        glowColor = goldGlow;
      }
    } else if (breathProgress <= tHold) {
      final progressInPhase = breathProgress - tInhale;
      if (progressInPhase < transitionDuration) {
        final double t = progressInPhase / transitionDuration;
        ringColor = Color.lerp(goldRing, whiteGoldRing, t)!;
        glowColor = Color.lerp(goldGlow, whiteGoldGlow, t)!;
      } else {
        ringColor = whiteGoldRing;
        glowColor = whiteGoldGlow;
      }
    } else {
      final progressInPhase = breathProgress - tHold;
      if (progressInPhase < transitionDuration) {
        final double t = progressInPhase / transitionDuration;
        ringColor = Color.lerp(whiteGoldRing, titaniumRing, t)!;
        glowColor = Color.lerp(whiteGoldGlow, titaniumGlow, t)!;
      } else {
        ringColor = titaniumRing;
        glowColor = titaniumGlow;
      }
    }

    final rings = [
      {
        'radius': 0.98,
        'speed': -1.0,
        'sweep': 1.6 * pi,
        'offset': 0.0,
        'stroke': 0.009,
      },
      {
        'radius': 0.92,
        'speed': 2.0,
        'sweep': 1.8 * pi,
        'offset': pi,
        'stroke': 0.015,
      },
    ];

    for (final ring in rings) {
      final r = maxRadius * (ring['radius'] as double);
      final sweep = ring['sweep'] as double;
      final speed = ring['speed'] as double;
      final offsetAngle = ring['offset'] as double;
      final strokeScale = ring['stroke'] as double;

      double spinDelta = (rotationProgress * 2 * pi) * speed;
      double currentAngle = offsetAngle + spinDelta;

      final glowPaint = Paint()
        ..color = glowColor
        ..style = PaintingStyle.stroke
        ..strokeWidth =
            maxRadius *
            strokeScale *
            2.5 // Elegant width
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          10.0,
        ); // Subtle blur

      final paint = Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = maxRadius * strokeScale
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        currentAngle,
        sweep,
        false,
        glowPaint,
      );

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        currentAngle,
        sweep,
        false,
        paint,
      );
    }
  }

  void _drawProgressComet(Canvas canvas, Offset center, double maxRadius) {
    final r = maxRadius * 0.76; // Brought inward to create a gap
    final sweep = 2 * pi * progress;

    if (sweep <= 0.0) return;

    final tailColor = primaryColor.withValues(alpha: 0.0);
    final middleColor = primaryColor;
    final headColor = const Color(0xFFFFF8DC); // Brilliant white-gold for head

    final colorsList = [tailColor, middleColor, headColor];
    final stopsList = const [0.0, 0.7, 1.0];

    final gradient = SweepGradient(
      startAngle: 0.0,
      endAngle: sweep,
      colors: colorsList,
      stops: stopsList,
    );

    final maxW = 12.0; // Max thickness of the comet head

    final path = Path();
    const steps = 60;

    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final a = t * sweep;
      final w = maxW * pow(t, 0.8);
      final rOuter = r + w / 2;
      if (i == 0) {
        path.moveTo(rOuter * cos(a), rOuter * sin(a));
      } else {
        path.lineTo(rOuter * cos(a), rOuter * sin(a));
      }
    }

    // Add a perfectly circular cap at the wide end (the head)
    final headInnerRadius = r - maxW / 2;
    path.arcToPoint(
      Offset(headInnerRadius * cos(sweep), headInnerRadius * sin(sweep)),
      radius: Radius.circular(maxW / 2),
      clockwise: true,
    );

    for (int i = steps - 1; i >= 0; i--) {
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
      ..color = primaryColor.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16.0);

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // We want the progress bar to start from the top (-pi/2)
    canvas.rotate(-pi / 2);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant StreakPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.rotationProgress != rotationProgress ||
        oldDelegate.breathProgress != breathProgress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}
