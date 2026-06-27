import 'dart:math';
import 'package:flutter/material.dart';

class EnergyAuraBackground extends StatefulWidget {
  const EnergyAuraBackground({super.key});

  @override
  State<EnergyAuraBackground> createState() => _EnergyAuraBackgroundState();
}

class _EnergyAuraBackgroundState extends State<EnergyAuraBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25), // Very slow, soothing movement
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
          painter: _AuraPainter(
            animationValue: _controller.value,
            colorScheme: Theme.of(context).colorScheme,
          ),
          child: Container(),
        );
      },
    );
  }
}

class _AuraPainter extends CustomPainter {
  final double animationValue;
  final ColorScheme colorScheme;

  _AuraPainter({
    required this.animationValue,
    required this.colorScheme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 3 soft orbs moving in smooth Lissajous curves to create an animated mesh gradient
    final paint1 = Paint()
      ..color = colorScheme.primary.withValues(alpha: 0.15) // Light tinted colors
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 120);

    final paint2 = Paint()
      ..color = colorScheme.secondary.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 150);

    final paint3 = Paint()
      ..color = colorScheme.primaryContainer.withValues(alpha: 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 140);

    // Orb 1 (moves mostly circularly)
    final x1 = size.width * (0.5 + 0.3 * sin(2 * pi * animationValue));
    final y1 = size.height * (0.5 + 0.3 * cos(2 * pi * animationValue * 1.5));
    canvas.drawCircle(Offset(x1, y1), size.width * 0.6, paint1);

    // Orb 2 (moves in an ellipse)
    final x2 = size.width * (0.5 + 0.4 * cos(2 * pi * animationValue * 1.2));
    final y2 = size.height * (0.5 + 0.2 * sin(2 * pi * animationValue * 0.8));
    canvas.drawCircle(Offset(x2, y2), size.width * 0.55, paint2);

    // Orb 3 (fills the gaps smoothly)
    final x3 = size.width * (0.5 + 0.2 * sin(2 * pi * animationValue * 0.7));
    final y3 = size.height * (0.5 + 0.4 * cos(2 * pi * animationValue));
    canvas.drawCircle(Offset(x3, y3), size.width * 0.7, paint3);
  }

  @override
  bool shouldRepaint(covariant _AuraPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
