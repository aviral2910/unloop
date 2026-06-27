import 'package:flutter/material.dart';

class SubtleGridBackground extends StatelessWidget {
  const SubtleGridBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GridPainter(
        colorScheme: Theme.of(context).colorScheme,
      ),
      child: Container(),
    );
  }
}

class _GridPainter extends CustomPainter {
  final ColorScheme colorScheme;

  _GridPainter({required this.colorScheme});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = colorScheme.onSurface.withValues(alpha: 0.05) // Extremely subtle dots
      ..style = PaintingStyle.fill;

    const double spacing = 32.0; // Wide spacing for a clean look
    const double radius = 1.5;

    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) {
    return false; // Static grid doesn't need repainting
  }
}
