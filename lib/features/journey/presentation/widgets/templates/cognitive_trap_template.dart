import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:unloop/features/journey/presentation/controllers/journey_controller.dart';
import 'package:unloop/features/journey/domain/journey_node.dart';

class CognitiveTrapTemplate extends HookConsumerWidget {
  final JourneyNode node;

  const CognitiveTrapTemplate({super.key, required this.node});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payload = node.payload;
    final String question = payload['question'];
    final List<Map<String, dynamic>> options = List<Map<String, dynamic>>.from(payload['options']);
    final String explanation = payload['explanation'];

    final selectedIndex = useState<int?>(null);
    final showExplanation = useState(false);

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
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Text(
                question,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: 48),
              ...List.generate(options.length, (index) {
                final option = options[index];
                final isSelected = selectedIndex.value == index;
                final isCorrect = option['is_correct'] as bool;
                
                Color borderColor = Theme.of(context).colorScheme.outline.withValues(alpha: 0.2);
                Color bgColor = Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3);

                if (showExplanation.value) {
                  if (isCorrect) {
                    borderColor = Colors.green;
                    bgColor = Colors.green.withValues(alpha: 0.1);
                  } else if (isSelected && !isCorrect) {
                    borderColor = Colors.red;
                    bgColor = Colors.red.withValues(alpha: 0.1);
                  }
                } else if (isSelected) {
                  borderColor = Theme.of(context).colorScheme.primary;
                  bgColor = Theme.of(context).colorScheme.primary.withValues(alpha: 0.1);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: InkWell(
                    onTap: showExplanation.value
                        ? null
                        : () {
                            selectedIndex.value = index;
                            if (isCorrect) {
                              showExplanation.value = true;
                            } else {
                              // Shake effect or feedback could go here
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Not quite. Think about it again.')),
                              );
                            }
                          },
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor, width: 2),
                      ),
                      child: Text(
                        option['text'],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: (200 * index).ms).slideX(),
                );
              }),
              const Spacer(),
              if (showExplanation.value) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lightbulb, color: Theme.of(context).colorScheme.secondary),
                          const SizedBox(width: 8),
                          Text(
                            'The Truth',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        explanation,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: 0.2),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: completeLesson,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Integrate Lesson', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ).animate().fadeIn(delay: 500.ms),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
