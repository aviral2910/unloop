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
    // 13-second cinematic sequence
    final sequenceController = useAnimationController(
      duration: const Duration(seconds: 13),
    );

    useEffect(() {
      sequenceController.forward().then((_) {
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      });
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
              animation: sequenceController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _OverlayUnloopPainter(
                    time: sequenceController.value * 13.0,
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
    return Matrix4.diagonal3Values(1.0, -1.0, 1.0);
  }
}

class _OverlayUnloopPainter extends CustomPainter {
  final double time;

  // ==========================================
  // TWEAKABLE CONSTANTS
  // ==========================================

  // The physical distance the laser travels when escaping.
  static const double escapeDistance = 1500.0;

  _OverlayUnloopPainter({required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width, size.height) / 2;

    const baseRotationDuration = 12.0;

    final rings = [
      {
        'radius': 0.35, // INNER
        'introStart': 0.0,
        'entryDuration':
            2.5, // <--- Tweak: Increase to make the laser enter slower
        'outroStart': 10.5,
        'escapeDuration': 1.9,
        'targetSweep': 1.85 * pi,
        'spinSpeed': 4.5, // <--- Tweak: Adjust INNER ring rotation speed here
        'stroke': 0.08,
      },
      {
        'radius': 0.60, // MIDDLE
        'introStart': 0.5,
        'entryDuration':
            3.0, // <--- Tweak: Increase to make the laser enter slower
        'outroStart': 10.0,
        'escapeDuration': 1.5,
        'targetSweep': 1.65 * pi,
        'spinSpeed': -4.0, // <--- Tweak: Adjust MIDDLE ring rotation speed here
        'stroke': 0.07,
      },
      {
        'radius': 0.85, // OUTER
        'introStart': 1.0,
        'entryDuration':
            3.5, // <--- Tweak: Increase to make the laser enter slower
        'outroStart': 9.5,
        'escapeDuration': 1.2,
        'targetSweep': 1.45 * pi,
        'spinSpeed': 5.0, // <--- Tweak: Adjust OUTER ring rotation speed here
        'stroke': 0.05,
      },
    ];

    double getProgress(double global, double start, double end) {
      return ((global - start) / (end - start)).clamp(0.0, 1.0);
    }

    double getRotTimeForRing(double t, double startSpinTime) {
      if (t <= startSpinTime)
        return 0.0; // Frozen while straight laser is entering

      double dt = t - startSpinTime;
      
      // Start immediately at 1.0x speed instead of 0.2x to remove the visual pause!
      if (dt < 4.0) {
        return 1.0 * dt + 0.625 * dt * dt;
      }
      // Max speed constant phase
      double dtAfter = dt - 4.0;
      return 14.0 + 6.0 * dtAfter;
    }

    for (final ring in rings) {
      final introStart = ring['introStart'] as double;
      final entryDuration = ring['entryDuration'] as double;
      final introEnd = introStart + entryDuration;

      final outroStart = ring['outroStart'] as double;
      final escapeDuration = ring['escapeDuration'] as double;
      final outroEnd = outroStart + escapeDuration;

      if (time < introStart) continue;

      // Using Curves.linear so the laser doesn't decelerate and "pause" at the end of its entry
      double introP = Curves.linear.transform(getProgress(time, introStart, introEnd));
      // Use easeOutCubic so the escape starts with HIGH velocity instead of ramping up slowly
      double outroP = Curves.easeOutCubic.transform(
        getProgress(time, outroStart, outroEnd),
      );

      final r = maxRadius * (ring['radius'] as double);
      final targetSweep = ring['targetSweep'] as double;
      final speed = ring['spinSpeed'] as double;
      final strokeScale = ring['stroke'] as double;

      // Dynamically calculate the starting offset angle so that no matter how you tweak the speeds,
      // the laser will ALWAYS escape perfectly straight upwards!
      final tRotAtEscape = getRotTimeForRing(outroStart, introEnd);
      final rotAdded = (tRotAtEscape / baseRotationDuration) * 2 * pi * speed;
      final offsetAngle = speed > 0
          ? (pi - targetSweep - rotAdded)
          : (rotAdded - targetSweep);

      const incomingLength = 1000.0;
      final arcLength = r * targetSweep;
      final totalLength = incomingLength + arcLength;

      final headDistance = introP * totalLength + outroP * escapeDistance;
      final trueTail = headDistance - arcLength;

      if (trueTail >= totalLength + escapeDistance) continue;

      final rect = Rect.fromCircle(center: Offset.zero, radius: r);

      const tailColor = Color(0xFFC5832B);
      const middleColor = Color(0xFFFFD700);
      const headColor = Color(0xFFFFF8DC);

      final maxW = maxRadius * strokeScale;

      final tailFadeColor = tailColor.withValues(alpha: 0.0);
      final colorsList = [tailFadeColor, tailColor, middleColor, headColor];
      final stopsList = const [0.0, 0.2, 0.6, 1.0];

      Offset getPositionForDistance(double d) {
        if (d <= incomingLength) {
          return Offset(r, d - incomingLength);
        }
        if (d <= totalLength) {
          double a = (d - incomingLength) / r;
          return Offset(r * cos(a), r * sin(a));
        }
        double outD = d - totalLength;
        double a = targetSweep;
        Offset P = Offset(r * cos(a), r * sin(a));
        Offset V = Offset(-sin(a), cos(a));
        return P + V * outD;
      }

      Offset getNormalForDistance(double d) {
        if (d <= incomingLength) {
          return const Offset(1.0, 0.0);
        }
        if (d <= totalLength) {
          double a = (d - incomingLength) / r;
          return Offset(cos(a), sin(a));
        }
        return Offset(cos(targetSweep), sin(targetSweep));
      }

      Path buildTaperedPolygon(double startD, double endD) {
        Path path = Path();
        if (endD <= startD) return path;

        int steps = max(2, ((endD - startD) / 5).ceil());

        for (int i = 0; i <= steps; i++) {
          double d = startD + (endD - startD) * (i / steps);
          double t = (d - trueTail) / arcLength;
          double w = maxW * pow(t.clamp(0.0, 1.0), 0.8);

          Offset p = getPositionForDistance(d);
          Offset n = getNormalForDistance(d);
          Offset outerPoint = p + n * (w / 2);

          if (i == 0)
            path.moveTo(outerPoint.dx, outerPoint.dy);
          else
            path.lineTo(outerPoint.dx, outerPoint.dy);
        }

        for (int i = steps; i >= 0; i--) {
          double d = startD + (endD - startD) * (i / steps);
          double t = (d - trueTail) / arcLength;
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

      final tRot = getRotTimeForRing(min(time, outroStart), introEnd);
      final actualOffset = speed < 0 ? -offsetAngle : offsetAngle;
      canvas.rotate(
        ((tRot / baseRotationDuration) * 2 * pi * speed) + actualOffset,
      );

      if (speed < 0) {
        canvas.scale(1.0, -1.0);
      }

      if (headDistance > trueTail) {
        final fullPoly = buildTaperedPolygon(trueTail, headDistance);
        final glowPaint = Paint()
          ..style = PaintingStyle.fill
          ..color = middleColor.withValues(alpha: 0.2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16.0);
        canvas.drawPath(fullPoly, glowPaint);
      }

      final inTail = min(incomingLength, trueTail);
      final inHead = min(incomingLength, headDistance);

      final arcTail = min(totalLength, max(incomingLength, trueTail));
      final arcHead = min(totalLength, max(incomingLength, headDistance));

      final outTail = min(
        totalLength + escapeDistance,
        max(totalLength, trueTail),
      );
      final outHead = min(
        totalLength + escapeDistance,
        max(totalLength, headDistance),
      );

      if (inHead > inTail) {
        final poly = buildTaperedPolygon(inTail, inHead);
        Offset getIncomingVirtualPos(double d) {
          return Offset(r, d - incomingLength);
        }

        final paint = Paint()
          ..style = PaintingStyle.fill
          ..shader = ui.Gradient.linear(
            getIncomingVirtualPos(trueTail),
            getIncomingVirtualPos(headDistance),
            colorsList,
            stopsList,
          );
        canvas.drawPath(poly, paint);
      }

      if (arcHead > arcTail) {
        final poly = buildTaperedPolygon(arcTail, arcHead);
        final arcStartAngle = (trueTail - incomingLength) / r;
        final arcEndAngle = (headDistance - incomingLength) / r;
        final paint = Paint()
          ..style = PaintingStyle.fill
          ..shader = SweepGradient(
            startAngle: arcStartAngle,
            endAngle: max(arcStartAngle + 0.001, arcEndAngle),
            colors: colorsList,
            stops: stopsList,
            transform: speed < 0 ? const _FlipYGradientTransform() : null,
          ).createShader(rect);
        canvas.drawPath(poly, paint);
      }

      if (outHead > outTail) {
        final poly = buildTaperedPolygon(outTail, outHead);
        Offset getOutgoingVirtualPos(double d) {
          double outD = d - totalLength;
          double a = targetSweep;
          Offset P = Offset(r * cos(a), r * sin(a));
          Offset V = Offset(-sin(a), cos(a));
          return P + V * outD;
        }

        final paint = Paint()
          ..style = PaintingStyle.fill
          ..shader = ui.Gradient.linear(
            getOutgoingVirtualPos(trueTail),
            getOutgoingVirtualPos(headDistance),
            colorsList,
            stopsList,
          );
        canvas.drawPath(poly, paint);
      }

      if (headDistance > trueTail) {
        final headPos = getPositionForDistance(headDistance);
        canvas.drawCircle(headPos, maxW / 2, Paint()..color = headColor);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _OverlayUnloopPainter oldDelegate) {
    return oldDelegate.time != time;
  }
}
