import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:unloop/features/journey/presentation/controllers/journey_controller.dart';
import 'package:unloop/features/journey/domain/journey_node.dart';

class SwipeDeckTemplate extends HookConsumerWidget {
  final JourneyNode node;

  const SwipeDeckTemplate({super.key, required this.node});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<String> cards = List<String>.from(node.payload['cards'] ?? []);
    final currentIndex = useState(0);

    void completeLesson() {
      ref.read(journeyControllerProvider.notifier).markNodeAsCompleted(node.id);
      Navigator.of(context).pop();
    }

    return Scaffold(
      backgroundColor: Colors.black, // Deep obsidian black base
      body: Stack(
        children: [
          // Subtle radial gradient background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.5,
                  colors: [
                    Color(0xFF1A1A24), // Subtle dark blue/purple tint
                    Colors.black,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Header with Progress Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white70),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                                begin: 0,
                                end: cards.isEmpty ? 0 : currentIndex.value / cards.length),
                            duration: const Duration(milliseconds: 300),
                            builder: (context, value, _) {
                              return LinearProgressIndicator(
                                value: value,
                                minHeight: 6,
                                backgroundColor: Colors.white12,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).colorScheme.primary,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // Balance for close button
                    ],
                  ),
                ),
                
                // Card Stack
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (currentIndex.value >= cards.length)
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle_outline, size: 64, color: Colors.greenAccent),
                                const SizedBox(height: 24),
                                const Text(
                                  'Concept Integrated',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ).animate().fadeIn().slideY(begin: 0.2),
                                const SizedBox(height: 32),
                                FilledButton(
                                  onPressed: completeLesson,
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                  ),
                                  child: const Text('Complete Lesson', style: TextStyle(fontSize: 16)),
                                ).animate().fadeIn(delay: 300.ms),
                              ],
                            ),
                          for (int i = cards.length - 1; i >= currentIndex.value; i--)
                            _SwipeCard(
                              text: cards[i],
                              isTop: i == currentIndex.value,
                              indexOffset: i - currentIndex.value,
                              onSwiped: () {
                                currentIndex.value++;
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                // Footer text
                if (currentIndex.value < cards.length)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: const Text(
                      'Swipe to continue',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 14,
                        letterSpacing: 1.5,
                      ),
                    ).animate(onPlay: (controller) => controller.repeat(reverse: true)).fade(begin: 0.3, end: 1.0),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SwipeCard extends HookWidget {
  final String text;
  final bool isTop;
  final int indexOffset;
  final VoidCallback onSwiped;

  const _SwipeCard({
    required this.text,
    required this.isTop,
    required this.indexOffset,
    required this.onSwiped,
  });

  @override
  Widget build(BuildContext context) {
    final offset = useState(Offset.zero);
    final isDragging = useState(false);

    // Dynamic opacity and scale based on depth
    final double depthScale = 1.0 - (indexOffset * 0.05).clamp(0.0, 1.0);
    final double depthOpacity = 1.0 - (indexOffset * 0.3).clamp(0.0, 1.0);

    return GestureDetector(
      onPanStart: isTop ? (details) => isDragging.value = true : null,
      onPanUpdate: isTop
          ? (details) {
              offset.value += details.delta;
            }
          : null,
      onPanEnd: isTop
          ? (details) {
              isDragging.value = false;
              if (offset.value.dx.abs() > 100) {
                // Swiped away - animate out completely before calling callback
                offset.value = Offset(offset.value.dx > 0 ? 500 : -500, offset.value.dy);
                Future.delayed(const Duration(milliseconds: 200), onSwiped);
              } else {
                // Spring back
                offset.value = Offset.zero;
              }
            }
          : null,
      child: AnimatedContainer(
        duration: isDragging.value ? Duration.zero : const Duration(milliseconds: 300),
        curve: isDragging.value ? Curves.linear : Curves.easeOutBack,
        transform: Matrix4.identity()
          ..translate(
            isTop ? offset.value.dx : 0.0,
            isTop ? offset.value.dy : indexOffset * -20.0,
          )
          ..rotateZ(isTop ? offset.value.dx / 1000 : 0.0)
          ..scale(depthScale),
        child: Opacity(
          opacity: isTop ? 1.0 : depthOpacity,
          child: Container(
            width: double.infinity,
            height: 460,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.15),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 30,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.1),
                        Colors.white.withValues(alpha: 0.02),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Large minimalist icon
                      Icon(
                        Icons.psychology, 
                        size: 80, 
                        color: Colors.white.withValues(alpha: 0.8),
                      ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.8, 0.8)),
                      const SizedBox(height: 48),
                      Text(
                        text,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
