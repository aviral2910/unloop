import 'dart:math';
import 'package:flutter/material.dart';

class WaveBackground extends StatefulWidget {
  const WaveBackground({super.key});

  @override
  State<WaveBackground> createState() => _WaveBackgroundState();
}

class _WaveBackgroundState extends State<WaveBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12), // Slow, calm wave motion
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _WavePainter(
            animationValue: _controller.value,
            colorScheme: Theme.of(context).colorScheme,
          ),
          child: Container(),
        );
      },
    );
  }
}

class _WavePainter extends CustomPainter {
  final double animationValue;
  final ColorScheme colorScheme;

  _WavePainter({
    required this.animationValue,
    required this.colorScheme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintBack = Paint()
      ..color = colorScheme.secondary.withValues(alpha: 0.10) // Reduced opacity
      ..style = PaintingStyle.fill;

    final paintFront = Paint()
      ..color = colorScheme.primary.withValues(alpha: 0.15) // Reduced opacity
      ..style = PaintingStyle.fill;

    // Draw the background wave
    _drawWave(canvas, size, paintBack, 0.65, 0.12, animationValue * 2 * pi, 1);
    
    // Draw the foreground wave moving in the opposite direction
    _drawWave(canvas, size, paintFront, 0.75, 0.08, (animationValue + 0.3) * 2 * pi, -1);
  }

  void _drawWave(
    Canvas canvas,
    Size size,
    Paint paint,
    double heightFactor,
    double amplitudeFactor,
    double phase,
    int direction,
  ) {
    final path = Path();
    final baseHeight = size.height * heightFactor;
    final amplitude = size.height * amplitudeFactor;

    path.moveTo(0, size.height);
    path.lineTo(0, baseHeight);

    for (double x = 0; x <= size.width; x++) {
      final normalizedX = x / size.width;
      // direction controls if wave moves left or right
      final y = baseHeight + sin(normalizedX * 2 * pi + phase * direction) * amplitude;
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
