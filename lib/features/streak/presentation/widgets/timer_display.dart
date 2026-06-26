import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:unloop/features/streak/domain/soul_badge.dart';
import 'package:unloop/features/streak/presentation/widgets/streak_painter.dart';
import 'package:flutter_animate/flutter_animate.dart';

class TimerDisplay extends HookWidget {
  final DateTime startTime;
  final SoulBadge nextTarget;

  const TimerDisplay({
    super.key,
    required this.startTime,
    required this.nextTarget,
  });

  @override
  Widget build(BuildContext context) {
    final now = useState(DateTime.now());

    final rotationController = useAnimationController(
      duration: const Duration(seconds: 24),
    );
    final breathController = useAnimationController(
      duration: const Duration(seconds: 19), // 4 + 7 + 8 = 19s total
    );

    final breathScaleAnimation = useMemoized(
      () => TweenSequence<double>([
        // Inhale: 4 seconds
        TweenSequenceItem(
          tween: Tween<double>(
            begin: 0.95,
            end: 1.00,
          ).chain(CurveTween(curve: Curves.easeInOutSine)),
          weight: 4,
        ),
        // Hold: 7 seconds
        TweenSequenceItem(tween: ConstantTween<double>(1.00), weight: 7),
        // Exhale: 8 seconds
        TweenSequenceItem(
          tween: Tween<double>(
            begin: 1.00,
            end: 0.95,
          ).chain(CurveTween(curve: Curves.easeInOutSine)),
          weight: 8,
        ),
      ]).animate(breathController),
      [breathController],
    );

    useEffect(() {
      rotationController.repeat();
      breathController.repeat(); // TweenSequence naturally loops back to 0.95
      return null;
    }, []);

    // Timer update
    useEffect(() {
      final timer = Timer.periodic(const Duration(seconds: 1), (_) {
        now.value = DateTime.now();
      });
      return timer.cancel;
    }, [startTime, nextTarget]);

    final targetTime = startTime.add(Duration(days: nextTarget.requiredDays));
    final remaining = targetTime.difference(now.value);

    final totalDuration = Duration(days: nextTarget.requiredDays);
    final elapsed = now.value.difference(startTime);
    double targetProgress = elapsed.inSeconds / totalDuration.inSeconds;
    targetProgress = targetProgress.clamp(0.0, 1.0);

    bool isReached = remaining.isNegative;

    final displayDays = isReached ? 0 : remaining.inDays;
    final displayHours = isReached ? 0 : remaining.inHours % 24;
    final displayMinutes = isReached ? 0 : remaining.inMinutes % 60;
    final displaySeconds = isReached ? 0 : remaining.inSeconds % 60;

    final String mainValue = displayDays > 0
        ? '$displayDays'
        : '${displayHours.toString().padLeft(2, '0')}:${displayMinutes.toString().padLeft(2, '0')}';

    final String subValue = displayDays > 0
        ? 'DAYS'
        : '${displaySeconds.toString().padLeft(2, '0')} SEC';

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 260,
            height: 260,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: targetProgress),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOutCubic,
              builder: (context, progressValue, child) {
                return AnimatedBuilder(
                  animation: Listenable.merge([
                    rotationController,
                    breathController,
                  ]),
                  builder: (context, _) {
                    return Transform.scale(
                      scale: breathScaleAnimation.value,
                      child: CustomPaint(
                        painter: StreakPainter(
                          progress: progressValue,
                          rotationProgress: rotationController.value,
                          breathProgress: breathController.value,
                          primaryColor: Theme.of(context).colorScheme.primary,
                          secondaryColor: Theme.of(
                            context,
                          ).colorScheme.secondary,
                        ),
                        child: child,
                      ),
                    );
                  },
                );
              },
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                      child: Text(
                        mainValue,
                        key: ValueKey<String>(mainValue),
                        style: TextStyle(
                          fontSize: displayDays > 0 ? 84 : 56,
                          fontWeight: FontWeight.w200,
                          letterSpacing: 1.5,
                          height: 1.1, // Removes large built-in font padding
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2), // Tight gap
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                      child: Text(
                        subValue,
                        key: ValueKey<String>(subValue),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 4.0,
                          height: 1.0, // Removes large built-in font padding
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8), // Small gap before context
                    RichText(
                      text: TextSpan(
                        text: 'UNTIL ',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                          height: 1.0,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        children: [
                          TextSpan(
                            text: nextTarget.name.toUpperCase(),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          AnimatedBuilder(
            animation: breathController,
            builder: (context, _) {
              String breathPhase = '';
              if (breathController.value < 4 / 19) {
                breathPhase = 'Breathe in...';
              } else if (breathController.value < 11 / 19) {
                breathPhase = 'Hold...';
              } else {
                breathPhase = 'Breathe out...';
              }
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 800),
                child: Text(
                  breathPhase,
                  key: ValueKey(breathPhase),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.6),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ).animate().scale(delay: 300.ms, duration: 800.ms, curve: Curves.easeOutBack, begin: const Offset(0.8, 0.8)).fadeIn(delay: 300.ms, duration: 800.ms);
  }
}
