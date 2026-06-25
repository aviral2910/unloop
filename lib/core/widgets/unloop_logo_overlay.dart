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
        'introEnd': 1.5,
        'outroStart': 10.5,
        'outroEnd': 11.3,
        'targetSweep': 1.85 * pi,
        'speed': 3.0,
        'offset': 0.3021 * pi,
        'stroke': 0.08,
      },
      {
        'radius': 0.60, // MIDDLE
        'introStart': 0.5,
        'introEnd': 2.0,
        'outroStart': 10.0,
        'outroEnd': 10.8,
        'targetSweep': 1.65 * pi,
        'speed': -2.0,
        'offset': 0.4181 * pi,
        'stroke': 0.07,
      },
      {
        'radius': 0.85, // OUTER
        'introStart': 1.0,
        'introEnd': 2.5,
        'outroStart': 9.5,
        'outroEnd': 10.3,
        'targetSweep': 1.45 * pi,
        'speed': 1.0,
        'offset': 1.9341 * pi,
        'stroke': 0.05,
      },
    ];

    double getProgress(double global, double start, double end) {
      return ((global - start) / (end - start)).clamp(0.0, 1.0);
    }

    double getRotTimeForRing(double t, double startSpinTime) {
      if (t <= startSpinTime) return 0.0; // Frozen while straight laser is entering
      
      double dt = t - startSpinTime;
      // Acceleration phase (over 7 seconds)
      // Initial slow speed (0.2x) ramps up to high speed (6.0x)
      if (dt < 7.0) {
        return 0.2 * dt + 0.4142 * dt * dt;
      }
      // Max speed constant phase
      double dtAfter = dt - 7.0;
      return 21.6958 + 6.0 * dtAfter;
    }

    for (final ring in rings) {
      final introStart = ring['introStart'] as double;
      final introEnd = ring['introEnd'] as double;
      final outroStart = ring['outroStart'] as double;
      final outroEnd = ring['outroEnd'] as double;

      if (time < introStart) continue;

      double introP = Curves.easeOutCubic.transform(getProgress(time, introStart, introEnd));
      double outroP = Curves.easeInCubic.transform(getProgress(time, outroStart, outroEnd));

      final r = maxRadius * (ring['radius'] as double);
      final targetSweep = ring['targetSweep'] as double;
      final speed = ring['speed'] as double;
      final offsetAngle = ring['offset'] as double;
      final strokeScale = ring['stroke'] as double;

      const incomingLength = 1000.0; 
      const outgoingLength = 1500.0; 
      final arcLength = r * targetSweep;
      final totalLength = incomingLength + arcLength;
      
      final headDistance = introP * totalLength + outroP * outgoingLength;
      final trueTail = headDistance - arcLength; 

      if (trueTail >= totalLength + outgoingLength) continue;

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

          if (i == 0) path.moveTo(outerPoint.dx, outerPoint.dy);
          else path.lineTo(outerPoint.dx, outerPoint.dy);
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
      canvas.rotate(((tRot / baseRotationDuration) * 2 * pi * speed) + actualOffset);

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

      final outTail = min(totalLength + outgoingLength, max(totalLength, trueTail));
      final outHead = min(totalLength + outgoingLength, max(totalLength, headDistance));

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
