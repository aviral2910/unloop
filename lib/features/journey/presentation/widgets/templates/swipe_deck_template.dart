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
    final List<String> cards = List<String>.from(node.payload['cards']);
    final currentIndex = useState(0);

    void completeLesson() {
      ref.read(journeyControllerProvider.notifier).markNodeAsCompleted(node.id);
      Navigator.of(context).pop();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(node.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Render cards in reverse order so the current is on top
                      for (int i = cards.length - 1; i >= currentIndex.value; i--)
                        _SwipeCard(
                          text: cards[i],
                          isTop: i == currentIndex.value,
                          indexOffset: i - currentIndex.value,
                          onSwiped: () {
                            if (currentIndex.value < cards.length - 1) {
                              currentIndex.value++;
                            } else {
                              completeLesson();
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Swipe right or left to continue',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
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
                // Swiped away
                onSwiped();
              } else {
                // Spring back
                offset.value = Offset.zero;
              }
            }
          : null,
      child: AnimatedContainer(
        duration: isDragging.value ? Duration.zero : const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        transform: Matrix4.identity()
          ..translate(
            isTop ? offset.value.dx : 0.0,
            isTop ? offset.value.dy : indexOffset * -16.0,
          )
          ..rotateZ(isTop ? offset.value.dx / 1000 : 0.0)
          ..scale(1.0 - (indexOffset * 0.05)),
        child: Container(
          width: double.infinity,
          height: 400,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                height: 1.5,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
