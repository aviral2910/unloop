import 'dart:async';
import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:unloop/features/journey/presentation/controllers/journey_controller.dart';
import 'package:unloop/features/journey/domain/journey_node.dart';

class SimulatorTemplate extends HookConsumerWidget {
  final JourneyNode node;

  const SimulatorTemplate({super.key, required this.node});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final payload = node.payload;
    final String action = payload['action'] ?? 'tap_rapidly';
    final double decayRate = payload['decay_rate'] as double? ?? 0.5; // defaults to 50% per second
    final String lessonText = payload['lesson_text'] ?? 'The system overloaded.';

    final dopamineLevel = useState(0.0);
    final isBurnout = useState(false);
    final tapCount = useState(0);

    // Continuous decay
    useEffect(() {
      if (isBurnout.value) return null;
      
      final timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
        if (dopamineLevel.value > 0) {
          // decayRate is per second. 50ms is 1/20th of a second.
          dopamineLevel.value = math.max(0.0, dopamineLevel.value - (decayRate / 20));
        }
      });
      return timer.cancel;
    }, [isBurnout.value, decayRate]);

    void handleTap() {
      if (isBurnout.value) return;

      dopamineLevel.value = math.min(1.0, dopamineLevel.value + 0.12);
      tapCount.value++;
      
      if (dopamineLevel.value >= 1.0 || tapCount.value > 40) {
        isBurnout.value = true;
        dopamineLevel.value = 0.0; // Instantly crash
      }
    }

    void completeLesson() {
      ref.read(journeyControllerProvider.notifier).markNodeAsCompleted(node.id);
      Navigator.of(context).pop();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(node.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white70),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Fuel Gauge
              AnimatedOpacity(
                opacity: isBurnout.value ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 500),
                child: Column(
                  children: [
                    const Text('DOPAMINE SPIKE', style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 2)),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        children: [
                          Container(
                            height: 8,
                            width: 200,
                            color: Colors.white12,
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 50),
                            height: 8,
                            width: 200 * dopamineLevel.value,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Colors.purpleAccent, Colors.cyanAccent],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // The Orb
                      if (!isBurnout.value)
                        GestureDetector(
                          onTap: handleTap,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 50),
                            width: 200 + (dopamineLevel.value * 100),
                            height: 200 + (dopamineLevel.value * 100),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  Colors.cyanAccent.withValues(alpha: 0.8 * dopamineLevel.value),
                                  Colors.purpleAccent.withValues(alpha: 0.5 * dopamineLevel.value),
                                  Colors.transparent,
                                ],
                                stops: const [0.2, 0.6, 1.0],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.cyanAccent.withValues(alpha: dopamineLevel.value * 0.5),
                                  blurRadius: 100 * dopamineLevel.value,
                                  spreadRadius: 20 * dopamineLevel.value,
                                )
                              ],
                            ),
                            child: ClipOval(
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.2 + (0.5 * dopamineLevel.value)),
                                      width: 2,
                                    ),
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.2),
                                        Colors.white.withValues(alpha: 0.05),
                                      ],
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'TAP',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white.withValues(alpha: 0.5 + (0.5 * dopamineLevel.value)),
                                        letterSpacing: 4,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      
                      // Burnout State
                      if (isBurnout.value)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.flash_off, size: 80, color: Colors.white24)
                              .animate()
                              .fadeIn()
                              .scale(begin: const Offset(0.5, 0.5)),
                            const SizedBox(height: 32),
                            Text(
                              'RECEPTOR BURNOUT',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.error,
                                letterSpacing: 2,
                              ),
                            ).animate().fadeIn(delay: 300.ms),
                            const SizedBox(height: 24),
                            Text(
                              lessonText,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.6,
                                color: Colors.white70,
                              ),
                            ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2),
                            const SizedBox(height: 48),
                            FilledButton(
                              onPressed: completeLesson,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text('Integrate Lesson', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ).animate().fadeIn(delay: 1000.ms),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              if (!isBurnout.value)
                const Text(
                  'Sustain the high by tapping rapidly.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 14,
                  ),
                ).animate(onPlay: (c) => c.repeat(reverse: true)).fade(begin: 0.5, end: 1.0),
            ],
          ),
        ),
      ),
    );
  }
}
