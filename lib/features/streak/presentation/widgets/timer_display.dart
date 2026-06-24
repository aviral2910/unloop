import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:unloop/features/streak/domain/soul_badge.dart';
import 'package:unloop/features/streak/presentation/widgets/streak_painter.dart';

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
      child: SizedBox(
        width: 260,
        height: 260,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: targetProgress),
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeOutCubic,
          builder: (context, progressValue, child) {
            return CustomPaint(
              painter: StreakPainter(
                progress: progressValue,
                primaryColor: Theme.of(context).colorScheme.primary,
                trackColor: Theme.of(context).colorScheme.onSurface,
              ),
              child: child,
            );
          },
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'UNTIL ${nextTarget.name.toUpperCase()}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: Text(
                    mainValue,
                    key: ValueKey<String>(mainValue),
                    style: TextStyle(
                      fontSize: displayDays > 0 ? 72 : 48,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 1.5,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: Text(
                    subValue,
                    key: ValueKey<String>(subValue),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
