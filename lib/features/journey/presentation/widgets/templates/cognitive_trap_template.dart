import 'dart:math' as math;
import 'dart:ui';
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
    final String question = payload['question'] ?? 'Identify the trap.';
    final List<Map<String, dynamic>> options = List<Map<String, dynamic>>.from(
      payload['options'] ?? [],
    );
    final String explanation =
        payload['explanation'] ?? 'This is how your brain tricked you.';

    final selectedIndex = useState<int?>(null);
    final showExplanation = useState(false);
    final isTimerExpired = useState(false);

    // 5-second draining timer
    final timerController = useAnimationController(
      duration: const Duration(seconds: 5),
    );

    useEffect(() {
      timerController.forward();
      timerController.addStatusListener((status) {
        if (status == AnimationStatus.completed && !showExplanation.value) {
          isTimerExpired.value = true;
          showExplanation.value = true; // Auto-fail
        }
      });
      return null;
    }, []);

    void completeLesson() {
      ref.read(journeyControllerProvider.notifier).markNodeAsCompleted(node.id);
      Navigator.of(context).pop();
    }

    void handleSelection(int index) {
      if (showExplanation.value) return;

      timerController.stop();
      selectedIndex.value = index;

      final isCorrect = options[index]['is_correct'] as bool;
      if (isCorrect) {
        showExplanation.value = true;
      } else {
        showExplanation.value = true;
      }
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background pulses red as time runs out
          AnimatedBuilder(
            animation: timerController,
            builder: (context, child) {
              final progress = timerController.value;
              return Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.5,
                      colors: [
                        showExplanation.value
                            ? (isTimerExpired.value ||
                                      (selectedIndex.value != null &&
                                          !options[selectedIndex
                                              .value!]['is_correct'])
                                  ? Colors.red.shade900.withValues(alpha: 0.3)
                                  : Colors.green.shade900.withValues(
                                      alpha: 0.3,
                                    ))
                            : Color.lerp(
                                Colors.black,
                                Colors.red.shade900.withValues(alpha: 0.6),
                                math.pow(progress, 3).toDouble(),
                              )!,
                        Colors.black,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header & Timer
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 16.0,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white70),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: AnimatedBuilder(
                          animation: timerController,
                          builder: (context, child) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: 1.0 - timerController.value,
                                minHeight: 8,
                                backgroundColor: Colors.white12,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  showExplanation.value
                                      ? Colors.white24
                                      : Color.lerp(
                                          Colors.greenAccent,
                                          Colors.redAccent,
                                          timerController.value,
                                        )!,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 48), // Balance for close button
                    ],
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Question Text
                        Text(
                          question,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            height: 1.3,
                            color: Colors.white,
                            letterSpacing: 1.0,
                          ),
                        ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),

                        const SizedBox(height: 64),

                        // Options
                        ...List.generate(options.length, (index) {
                          final option = options[index];
                          final isSelected = selectedIndex.value == index;
                          final isCorrect = option['is_correct'] as bool;

                          Color borderColor = Colors.white24;
                          Color bgColor = Colors.white.withValues(alpha: 0.05);
                          Color textColor = Colors.white;

                          if (showExplanation.value) {
                            if (isCorrect) {
                              borderColor = Colors.greenAccent;
                              bgColor = Colors.greenAccent.withValues(
                                alpha: 0.1,
                              );
                              textColor = Colors.greenAccent;
                            } else if (isSelected && !isCorrect) {
                              borderColor = Colors.redAccent;
                              bgColor = Colors.redAccent.withValues(alpha: 0.1);
                              textColor = Colors.redAccent;
                            } else {
                              borderColor = Colors.transparent;
                              textColor = Colors.white38;
                            }
                          } else {
                            borderColor = Colors.white.withValues(alpha: 0.2);
                            bgColor = Colors.white.withValues(alpha: 0.1);
                          }

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child:
                                GestureDetector(
                                      onTap: () => handleSelection(index),
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),
                                        padding: const EdgeInsets.all(24),
                                        decoration: BoxDecoration(
                                          color: bgColor,
                                          borderRadius: BorderRadius.circular(
                                            24,
                                          ),
                                          border: Border.all(
                                            color: borderColor,
                                            width: 2,
                                          ),
                                          boxShadow:
                                              showExplanation.value && isCorrect
                                              ? [
                                                  BoxShadow(
                                                    color: Colors.greenAccent
                                                        .withValues(alpha: 0.2),
                                                    blurRadius: 20,
                                                  ),
                                                ]
                                              : null,
                                        ),
                                        child: Text(
                                          option['text'],
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: textColor,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                      ),
                                    )
                                    .animate()
                                    .fadeIn(delay: (200 * index).ms)
                                    .slideX(begin: 0.1),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                // Explanation Slide-up Panel
                if (showExplanation.value)
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                      border: Border(
                        top: BorderSide(
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isTimerExpired.value ||
                                      (selectedIndex.value != null &&
                                          !options[selectedIndex
                                              .value!]['is_correct'])
                                  ? Icons.warning_amber_rounded
                                  : Icons.check_circle_outline,
                              color:
                                  isTimerExpired.value ||
                                      (selectedIndex.value != null &&
                                          !options[selectedIndex
                                              .value!]['is_correct'])
                                  ? Colors.redAccent
                                  : Colors.greenAccent,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              isTimerExpired.value
                                  ? 'TOO SLOW'
                                  : (selectedIndex.value != null &&
                                            options[selectedIndex
                                                .value!]['is_correct']
                                        ? 'CORRECT'
                                        : 'TRAPPED'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2.0,
                                color:
                                    isTimerExpired.value ||
                                        (selectedIndex.value != null &&
                                            !options[selectedIndex
                                                .value!]['is_correct'])
                                    ? Colors.redAccent
                                    : Colors.greenAccent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          explanation,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.6,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: completeLesson,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Integrate Lesson',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ).animate().slideY(
                    begin: 1.0,
                    duration: 400.ms,
                    curve: Curves.easeOutBack,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
