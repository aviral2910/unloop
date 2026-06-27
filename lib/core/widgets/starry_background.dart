import 'dart:math';
import 'package:flutter/material.dart';

class SingularityLivingSpace extends StatefulWidget {
  final bool isObserver;
  final double velocity; // 0.0 to 1.0
  final int starCount; // <--- NEW CONTROL

  const SingularityLivingSpace({
    super.key,
    required this.isObserver,
    this.velocity = 0.0,
    this.starCount = 80, // Default set to 80 as requested
  });

  @override
  State<SingularityLivingSpace> createState() => _SingularityLivingSpaceState();
}

class _SingularityLivingSpaceState extends State<SingularityLivingSpace>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _flashController;
  late List<_CosmicElement> _elements;

  @override
  void initState() {
    super.initState();
    // 1. Initialize Animation Controllers
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // 2. Generate Initial Galaxy
    _generateGalaxy();
  }

  void _generateGalaxy() {
    _elements = List.generate(widget.starCount, (index) => _CosmicElement());
  }

  @override
  void didUpdateWidget(SingularityLivingSpace oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Regenerate if count changes
    if (widget.starCount != oldWidget.starCount) {
      setState(() {
        _generateGalaxy();
      });
    }

    // Trigger flash if we cross into Overdrive (0.8+)
    if (widget.velocity >= 0.8 && oldWidget.velocity < 0.8) {
      _flashController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _flashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isObserver) return const SizedBox.shrink();
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      // color: const Color(0xFF010103),
      child: AnimatedBuilder(
        animation: Listenable.merge([_mainController, _flashController]),
        builder: (context, child) {
          return CustomPaint(
            size: Size.infinite,
            painter: _WarpPainter(
              elements: _elements,
              progress: _mainController.value,
              flashProgress: _flashController.value,
              velocity: widget.velocity.clamp(0.0, 1.0),
              gold: colorScheme.primary,
            ),
          );
        },
      ),
    );
  }
}

class _WarpPainter extends CustomPainter {
  final List<_CosmicElement> elements;
  final double progress;
  final double flashProgress;
  final double velocity;
  final Color gold;

  _WarpPainter({
    required this.elements,
    required this.progress,
    required this.flashProgress,
    required this.velocity,
    required this.gold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final center = Offset(size.width / 2, size.height * 0.4);

    // 1. NEBULA & FLASH LAYER
    final double nebulaAlpha = (0.03 + (velocity * 0.15)).clamp(0.0, 0.25);
    final double flashAlpha = (sin(flashProgress * pi) * 0.4).clamp(0.0, 0.4);

    final nebulaPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Color.lerp(
            gold,
            Colors.white,
            flashProgress,
          )!.withOpacity((nebulaAlpha + flashAlpha).clamp(0.0, 0.6)),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 1.5));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), nebulaPaint);

    // 2. THE WARP FIELD
    for (var element in elements) {
      double currentSpeed = element.baseSpeed * (1.0 + (velocity * 12.0));
      double currentY =
          (element.y * size.height + (progress * currentSpeed * size.height)) %
          size.height;
      double currentX = element.x * size.width;

      final pos = Offset(currentX, currentY);
      double twinkle = (0.4 + 0.6 * sin(progress * 50 + (element.x * 100)))
          .clamp(0.0, 1.0);

      // STRETCH
      double stretch = (velocity * 100.0).clamp(0.0, 150.0);

      if (velocity > 0.1) {
        final streakPaint = Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = element.size * (1.0 + flashProgress);

        // Chromatic Aberration (Blue Shift)
        streakPaint.color = Colors.blue.withOpacity(
          (velocity * 0.15).clamp(0.0, 0.15),
        );
        canvas.drawLine(
          pos,
          Offset(currentX, currentY + stretch * 1.1),
          streakPaint,
        );

        // Gold Shift
        streakPaint.color = gold.withOpacity(
          (twinkle * 0.5 * velocity).clamp(0.0, 0.6),
        );
        canvas.drawLine(pos, Offset(currentX, currentY + stretch), streakPaint);
      }

      // STAR CORE
      canvas.drawCircle(
        pos,
        element.size,
        Paint()
          ..color = Colors.white.withOpacity((twinkle * 0.9).clamp(0.0, 1.0)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WarpPainter oldDelegate) => true;
}

class _CosmicElement {
  final double x = Random().nextDouble();
  final double y = Random().nextDouble();
  final double size = Random().nextDouble() * 1.5 + 0.3;
  final double baseSpeed = Random().nextDouble() * 0.01 + 0.005;
}
