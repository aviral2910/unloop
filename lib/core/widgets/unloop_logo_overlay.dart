import 'dart:async';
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
    transitionDuration: const Duration(milliseconds: 1500),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return ShatterTransition(animation: animation, child: child);
    },
  );
}

class UnloopLogoOverlay extends HookWidget {
  const UnloopLogoOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    // The last ring (Inner) finishes escaping at exactly 12.4 seconds.
    // Setting this to 12600ms (12.6s) means the crack animation fully forms.
    final sequenceController = useAnimationController(
      duration: const Duration(milliseconds: 12600),
    );

    final inactivityTimer = useRef<Timer?>(null);

    void triggerShatter() {
      inactivityTimer.value?.cancel();
      if (context.mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    }

    useEffect(() {
      sequenceController.forward();

      void listener(AnimationStatus status) {
        if (status == AnimationStatus.completed) {
          // Start 8-second inactivity timer once cracks are fully formed
          inactivityTimer.value = Timer(const Duration(seconds: 8), () {
            triggerShatter();
          });
        }
      }

      sequenceController.addStatusListener(listener);

      return () {
        sequenceController.removeStatusListener(listener);
        inactivityTimer.value?.cancel();
      };
    }, const []);

    return Material(
      color: const Color(0xFF1A1A1A), // Matches background precisely
      child: GestureDetector(
        onTap: triggerShatter,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: sequenceController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _CrackPainter(
                      time: sequenceController.value * 12.6,
                    ),
                  );
                },
              ),
            ),
            Center(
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
                          time: sequenceController.value * 12.6,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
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
      double introP = Curves.linear.transform(
        getProgress(time, introStart, introEnd),
      );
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

// ==========================================
// SHATTER TRANSITION EFFECT
// ==========================================

class Shard {
  final Path path;
  final Offset center;
  final Offset velocity;
  final double angularVelocity;

  Shard({
    required this.path,
    required this.center,
    required this.velocity,
    required this.angularVelocity,
  });
}

class ShatterTransition extends StatefulWidget {
  final Animation<double> animation;
  final Widget child;

  const ShatterTransition({
    super.key,
    required this.animation,
    required this.child,
  });

  @override
  State<ShatterTransition> createState() => _ShatterTransitionState();
}

List<Shard>? _cachedShards;
Size? _cachedSize;

List<Shard> generateSharedShards(Size size) {
  if (_cachedShards != null && _cachedSize == size) {
    return _cachedShards!;
  }

  final random = Random(
    42,
  ); // deterministic seed so it looks identical every time
  final List<Shard> shards = [];

  final center = Offset(size.width / 2, size.height / 2);
  // Ensure radius covers the corners of the screen
  final maxRadius =
      sqrt(size.width * size.width + size.height * size.height) / 2 + 100;

  final int numSlices = 16; // pizza slices
  final int numRings = 6; // concentric shatter rings

  List<List<Offset>> vertices = List.generate(numRings + 1, (r) {
    if (r == 0) {
      return List.generate(
        numSlices,
        (_) =>
            center +
            Offset(
              (random.nextDouble() - 0.5) * 20,
              (random.nextDouble() - 0.5) * 20,
            ),
      );
    }
    double radius = (r / numRings) * maxRadius;
    return List.generate(numSlices, (s) {
      double angle = (s / numSlices) * 2 * pi;
      angle += (random.nextDouble() - 0.5) * (pi / numSlices);
      double rDist = radius + (random.nextDouble() - 0.5) * (radius * 0.4);
      return center + Offset(cos(angle), sin(angle)) * rDist;
    });
  });

  for (int r = 0; r < numRings; r++) {
    for (int s = 0; s < numSlices; s++) {
      int nextS = (s + 1) % numSlices;

      Offset p1 = vertices[r][s];
      Offset p2 = vertices[r][nextS];
      Offset p3 = vertices[r + 1][nextS];
      Offset p4 = vertices[r + 1][s];

      // Triangle 1
      Path path1 = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p3.dx, p3.dy)
        ..close();
      Offset c1 = Offset(
        (p1.dx + p2.dx + p3.dx) / 3,
        (p1.dy + p2.dy + p3.dy) / 3,
      );
      Offset v1 = c1 - center;
      double dist1 = v1.distance;
      v1 = dist1 > 0
          ? (v1 / dist1) * (300 + random.nextDouble() * 800)
          : Offset.zero;

      shards.add(
        Shard(
          path: path1,
          center: c1,
          velocity: v1,
          angularVelocity: (random.nextDouble() - 0.5) * 6 * pi,
        ),
      );

      // Triangle 2
      Path path2 = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p3.dx, p3.dy)
        ..lineTo(p4.dx, p4.dy)
        ..close();
      Offset c2 = Offset(
        (p1.dx + p3.dx + p4.dx) / 3,
        (p1.dy + p3.dy + p4.dy) / 3,
      );
      Offset v2 = c2 - center;
      double dist2 = v2.distance;
      v2 = dist2 > 0
          ? (v2 / dist2) * (300 + random.nextDouble() * 800)
          : Offset.zero;

      shards.add(
        Shard(
          path: path2,
          center: c2,
          velocity: v2,
          angularVelocity: (random.nextDouble() - 0.5) * 6 * pi,
        ),
      );
    }
  }

  _cachedSize = size;
  _cachedShards = shards;
  return shards;
}

class _ShatterTransitionState extends State<ShatterTransition> {
  List<Shard>? _shards;
  Size? _size;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.animation,
      builder: (context, child) {
        if (widget.animation.status == AnimationStatus.forward ||
            widget.animation.status == AnimationStatus.completed) {
          // Push transition: fast fade in (complete by 40% of the 1500ms duration = 600ms)
          final pushOpacity = (widget.animation.value / 0.4).clamp(0.0, 1.0);
          return Opacity(opacity: pushOpacity, child: widget.child);
        }

        // Pop transition: Shatter effect!
        final progress = 1.0 - widget.animation.value;
        if (progress == 0.0) return widget.child;

        return LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            if (_shards == null || _size != size) {
              _size = size;
              _shards = generateSharedShards(size);
            }
            return CustomPaint(
              size: size,
              painter: _ShatterPainter(shards: _shards!, progress: progress),
            );
          },
        );
      },
      child: widget.child,
    );
  }
}

class _ShatterPainter extends CustomPainter {
  final List<Shard> shards;
  final double progress;

  _ShatterPainter({required this.shards, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.fill;

    // Fade out the gold edge highlights as they fall
    final edgeOpacity = (1.0 - progress).clamp(0.0, 1.0) * 0.8;
    final strokePaint = Paint()
      ..color = const Color(0xFFC5832B).withValues(alpha: edgeOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    double time = progress * 1.5;

    for (final shard in shards) {
      canvas.save();
      // Apply outward velocity + gravity (falling down)
      Offset currentCenter =
          shard.center + shard.velocity * time + Offset(0, 2000 * time * time);

      canvas.translate(currentCenter.dx, currentCenter.dy);
      canvas.rotate(shard.angularVelocity * time);

      // Optional: shrink shards slightly as they fall to simulate depth
      double scale = (1.0 - progress * 0.3).clamp(0.0, 1.0);
      canvas.scale(scale);

      canvas.translate(-shard.center.dx, -shard.center.dy);

      canvas.drawPath(shard.path, fillPaint);

      // Only draw the golden glass edges once it starts shattering
      if (progress > 0.01) {
        canvas.drawPath(shard.path, strokePaint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ShatterPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ==========================================
// BACKGROUND CRACK PAINTER
// ==========================================
class _CrackPainter extends CustomPainter {
  final double time;

  _CrackPainter({required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    final shards = generateSharedShards(size);
    final center = Offset(size.width / 2, size.height / 2);

    // Start cracks earlier and make them grow slower (over 1.5s instead of 0.5s)
    // Event 1: starts at 8.0s
    double i1 = (time - 8.0).clamp(0.0, 1.5) / 1.5;
    // Event 2: starts at 9.0s
    double i2 = (time - 9.0).clamp(0.0, 1.5) / 1.5;
    // Event 3: starts at 10.0s
    double i3 = (time - 10.0).clamp(0.0, 1.5) / 1.5;

    if (i1 == 0.0) return;

    // First cracks start white, then slowly turn gold when Event 2 happens
    final color1 = Color.lerp(
      const ui.Color.fromARGB(106, 124, 123, 123),
      const ui.Color.fromARGB(77, 51, 33, 11),
      i2,
    )!;
    final color2 = const ui.Color.fromARGB(84, 73, 48, 14);
    final color3 = const Color(0xFFC5832B).withValues(alpha: 1);

    final maxDist = size.height / 1.5;

    for (int i = 0; i < shards.length; i++) {
      final shard = shards[i];

      // Determine which slice this shard belongs to.
      // numSlices = 16, so there are 32 triangles per ring.
      int sliceIndex = (i % 32) ~/ 2;

      // Pseudo-random but well-distributed assignment of slices to 3 events
      // 0 = Event 1 (4 slices), 1 = Event 2 (4 slices), 2 = Event 3 (8 slices)
      final sliceGroups = const [
        0,
        2,
        1,
        2,
        0,
        2,
        1,
        2,
        1,
        0,
        2,
        2,
        0,
        2,
        1,
        2,
      ];
      int group = sliceGroups[sliceIndex % 16];

      double shardIntensity = 0.0;
      Color shardColor = color1;

      if (group == 0) {
        shardIntensity = i1;
        shardColor = color1;
      } else if (group == 1) {
        shardIntensity = i2;
        shardColor = color2;
      } else {
        shardIntensity = i3;
        shardColor = color3;
      }

      if (shardIntensity > 0.0) {
        double distFromCenter = (shard.center - center).distance;
        double normalizedDist = distFromCenter / maxDist;

        if (shardIntensity > normalizedDist) {
          // Opacity fades out towards the leading tip of the crack
          double localOpacity =
              ((shardIntensity - normalizedDist) * 2.0).clamp(0.0, 1.0) * 0.8;

          final p = Paint()
            ..color = shardColor.withValues(alpha: localOpacity)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5;

          canvas.drawPath(shard.path, p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CrackPainter oldDelegate) =>
      oldDelegate.time != time;
}
