import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:unloop/features/journey/presentation/controllers/journey_controller.dart';
import 'package:unloop/features/journey/domain/journey_node.dart';
import 'dart:math' as math;

class SimulatorTemplate extends HookConsumerWidget {
  final JourneyNode node;

  const SimulatorTemplate({super.key, required this.node});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payload = node.payload;
    final String action = payload['action'];
    final double decayRate = payload['decay_rate'] as double;
    final String lessonText = payload['lesson_text'];

    // 1.0 is full color/dopamine, 0.0 is completely desensitized
    final sensitivity = useState(1.0);
    final isDepleted = useState(false);

    void completeLesson() {
      ref.read(journeyControllerProvider.notifier).markNodeAsCompleted(node.id);
      Navigator.of(context).pop();
    }

    void handleTap() {
      if (isDepleted.value) return;

      sensitivity.value = math.max(0.0, sensitivity.value - (1.0 - decayRate));
      
      if (sensitivity.value <= 0.05) {
        sensitivity.value = 0.0;
        isDepleted.value = true;
      }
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
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.lerp(
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                        Theme.of(context).colorScheme.primary,
                        sensitivity.value,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: sensitivity.value * 0.5),
                          blurRadius: 50 * sensitivity.value,
                          spreadRadius: 10 * sensitivity.value,
                        )
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: handleTap,
                        customBorder: const CircleBorder(),
                        child: Center(
                          child: Text(
                            isDepleted.value ? 'Empty' : 'Tap',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color.lerp(
                                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                                Theme.of(context).colorScheme.onPrimary,
                                sensitivity.value,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ).animate(target: isDepleted.value ? 1 : 0).shimmer(duration: 500.ms),
                ),
              ),
              const SizedBox(height: 32),
              if (!isDepleted.value) ...[
                Text(
                  'Keep tapping rapidly to simulate instant gratification.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    fontSize: 14,
                  ),
                ),
              ] else ...[
                Text(
                  lessonText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ).animate().fadeIn().slideY(begin: 0.2),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: completeLesson,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('I Understand', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ).animate().fadeIn(delay: 500.ms),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
