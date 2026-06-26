import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import 'package:confetti/confetti.dart';
import 'dart:math';

import 'package:unloop/features/streak/presentation/controllers/streak_controller.dart';
import 'package:unloop/features/streak/presentation/widgets/timer_display.dart';
import 'package:unloop/features/streak/presentation/pages/badges_page.dart';
import 'package:unloop/features/streak/presentation/pages/stats_page.dart';
import 'package:unloop/features/streak/presentation/pages/history_page.dart';
import 'package:unloop/features/streak/domain/soul_badge.dart';
import 'package:unloop/features/streak/domain/break_instance.dart';
import 'package:unloop/features/streak/presentation/pages/break_loop_page.dart';
import 'package:unloop/features/streak/presentation/pages/onboarding_page.dart';
import 'package:unloop/features/streak/presentation/pages/uat_page.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:unloop/core/constants/app_constants.dart';
import 'package:unloop/core/widgets/unloop_logo.dart';
import 'package:unloop/core/widgets/unloop_logo_overlay.dart';
import 'package:unloop/core/widgets/unloop_app_title.dart';
import 'package:unloop/core/widgets/uat_button.dart';

class StreakPage extends HookConsumerWidget {
  const StreakPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakState = ref.watch(streakControllerProvider);
    if (streakState.history.isEmpty) {
      return const OnboardingPage();
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const UnloopAppTitle(
            size: 16,
            heroTag: 'unloop_logo_hero_streak',
          ),
          actions: const [UatButton()],
          bottom: TabBar(
            dividerColor: Colors.white.withOpacity(0.2),
            indicatorColor: Theme.of(context).colorScheme.primary,
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.5),
            tabs: const [
              Tab(text: 'JOURNEY'),
              Tab(text: 'SOULS'),
              Tab(text: 'INSIGHTS'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_JourneyTab(), BadgesPage(), StatsPage()],
        ),
      ),
    );
  }
}

class _JourneyTab extends HookConsumerWidget {
  const _JourneyTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakState = ref.watch(streakControllerProvider);
    final historyList = streakState.history;
    final startTime = historyList.isNotEmpty
        ? historyList.last.timestamp
        : null;
    final nextTarget = streakState.nextTargetBadge;

    final confettiController = useMemoized(
      () => ConfettiController(duration: const Duration(seconds: 3)),
    );

    useEffect(() {
      return () {
        try {
          confettiController.dispose();
        } catch (_) {}
      };
    }, const []);

    useEffect(() {
      if (startTime != null) {
        final currentStreakDays = DateTime.now().difference(startTime).inDays;
        // Check if we just unlocked a soul (for confetti purposes)
        // Since nextTarget automatically increments, we might need a more robust check
        // in a real app (like checking checkAndUnlockSouls output), but this works for demo.
        if (currentStreakDays > 0 &&
            currentStreakDays == nextTarget.requiredDays) {
          confettiController.play();
        }
      }
      return null;
    }, [startTime, nextTarget]);

    if (startTime == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32.0),
                child: Column(
                  children: [
                    TimerDisplay(startTime: startTime, nextTarget: nextTarget),
                    const SizedBox(height: 48),
                    _buildResetSection(context, ref),
                    const SizedBox(height: 48),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'TIMELINE',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const HistoryPage(),
                                ),
                              );
                            },
                            child: const Text(
                              'View All',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ].animate(interval: 100.ms).fadeIn(delay: 300.ms, duration: 600.ms, curve: Curves.easeOutCubic).slideY(delay: 300.ms, begin: 0.1, end: 0, curve: Curves.easeOutCubic),
                ),
              ),
            ),
            _buildHistoryList(context, historyList),
          ],
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: confettiController,
            blastDirection: pi / 2,
            maxBlastForce: 5,
            minBlastForce: 2,
            emissionFrequency: 0.05,
            numberOfParticles: 50,
            gravity: 0.1,
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.secondary,
              Theme.of(context).colorScheme.tertiary,
            ],
          ),
        ),
      ],
    );
  }
}

class _StreakPeriod {
  final DateTime start;
  final DateTime end;
  final List<String> reasons;
  final DateTime createdAt;

  _StreakPeriod({
    required this.start,
    required this.end,
    this.reasons = const [],
    required this.createdAt,
  });

  bool get canDelete =>
      DateTime.now().difference(createdAt).inDays <=
      AppConstants.maxDeletableDays;

  Duration get duration => end.difference(start);

  String get formattedDuration {
    if (duration.inDays > 0)
      return '${duration.inDays} ${duration.inDays == 1 ? 'day' : 'days'}';
    if (duration.inHours > 0)
      return '${duration.inHours} ${duration.inHours == 1 ? 'hr' : 'hrs'}';
    if (duration.inMinutes > 0)
      return '${duration.inMinutes} ${duration.inMinutes == 1 ? 'min' : 'mins'}';
    return '${duration.inSeconds} s';
  }
}

Widget _buildHistoryList(BuildContext context, List<BreakInstance> history) {
  if (history.length <= 1) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Text(
            'No history yet. Keep your streak alive!',
            style: TextStyle(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }

  final List<_StreakPeriod> periods = [];
  for (int i = 0; i < history.length - 1; i++) {
    periods.add(
      _StreakPeriod(
        start: history[i].timestamp,
        end: history[i + 1].timestamp,
        reasons: history[i + 1].reasons,
        createdAt: history[i + 1].createdAt,
      ),
    );
  }
  final reversedPeriods = periods.reversed.take(10).toList();

  return SliverMainAxisGroup(
    slivers: [
      SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 24.0),
            child: _AnimatedPeriodNode(
              period: reversedPeriods[index],
              index: index,
            ),
          );
        }, childCount: reversedPeriods.length),
      ),
      if (periods.length > 10)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 16.0, bottom: 48.0),
            child: Center(
              child: Text(
                'Showing latest 10 entries',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

Widget _buildResetSection(BuildContext context, WidgetRef ref) {
  return InkWell(
    onTap: () {
      Navigator.of(context).push(
        PageRouteBuilder(
          fullscreenDialog: true,
          pageBuilder: (context, animation, secondaryAnimation) =>
              const BreakLoopPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(0.0, 1.0);
            const end = Offset.zero;
            const curve = Curves.ease;
            final tween = Tween(
              begin: begin,
              end: end,
            ).chain(CurveTween(curve: curve));
            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        ),
      );
    },
    borderRadius: BorderRadius.circular(30),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Theme.of(context).colorScheme.error.withValues(alpha: 0.5),
        ),
        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.05),
      ),
      child: Text(
        'LOG BREAK',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    ),
  );
}

class _AnimatedPeriodNode extends HookConsumerWidget {
  final _StreakPeriod period;
  final int index;

  const _AnimatedPeriodNode({required this.period, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = useAnimationController(
      duration: const Duration(milliseconds: 500),
    );
    final animation = useAnimation(
      Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeOutCubic),
      ),
    );

    useEffect(() {
      Future.delayed(Duration(milliseconds: 50 * index), () {
        if (context.mounted) controller.forward();
      });
      return null;
    }, []);

    return Transform.translate(
      offset: Offset(0, 50 * (1 - animation)),
      child: Opacity(
        opacity: animation,
        child: Stack(
          children: [
            // Left timeline column components
            // 1. The continuous vertical line for this period
            Positioned(
              left: 24, // 50 / 2 - 1 (for 2px width)
              top: 36 + 7, // Down to End circle center
              bottom: 36 + 7, // Up from Start circle center
              child: Container(
                width: 2,
                color: Theme.of(
                  context,
                ).colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            // 2. The End circle (Top)
            Positioned(
              left: 25 - 7, // center minus half width
              top: 36,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.error,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.surface,
                    width: 3,
                  ),
                ),
              ),
            ),
            // 3. The Start circle (Bottom)
            Positioned(
              left: 25 - 7,
              bottom: 36,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.secondary,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.surface,
                    width: 3,
                  ),
                ),
              ),
            ),

            // Right content column
            Padding(
              padding: const EdgeInsets.only(left: 50.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. END CARD
                  _buildEndCard(context, ref),

                  // 2. DURATION BADGE
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 14,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            period.formattedDuration,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 3. START CARD
                  _buildStartCard(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartCard(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: 8, bottom: 8, right: 24),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'JOURNEY STARTED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat.yMMMd().format(period.start),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Text(
              DateFormat.jm().format(period.start),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEndCard(BuildContext context, WidgetRef ref) {
    final reasons = period.reasons;
    final earnedBadges = SoulBadge.all
        .where((b) => period.duration.inDays >= b.requiredDays)
        .toList();

    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8, right: 24),
      child: Material(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            childrenPadding: const EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: 16,
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOOP BROKEN',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat.yMMMd().format(period.end),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                Text(
                  DateFormat.jm().format(period.end),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
            children: [
              if (reasons.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'REASON',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (reasons.length == 1)
                        Text(
                          BreakReason.getTitleById(reasons.first),
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: reasons.map((r) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '• ',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      BreakReason.getTitleById(r),
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Theme.of(context).colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (earnedBadges.isNotEmpty) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'SOULS EARNED',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: earnedBadges.map((badge) {
                      final primaryColor = Theme.of(
                        context,
                      ).colorScheme.primary;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: primaryColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              badge.icon,
                              size: 14,
                              color: primaryColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              badge.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Logged at: ${DateFormat.yMMMd().add_jm().format(period.createdAt)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Divider(
                height: 1,
                color: Theme.of(
                  context,
                ).colorScheme.outline.withValues(alpha: 0.1),
              ),
              if (period.canDelete) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text(
                      'Delete Record',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.surface,
                          title: const Text('Delete Record?'),
                          content: const Text(
                            'Are you sure you want to remove this streak instance?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: TextButton.styleFrom(
                                foregroundColor: Theme.of(
                                  context,
                                ).colorScheme.error,
                              ),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        ref
                            .read(streakControllerProvider.notifier)
                            .removeHistoryItem(period.end);
                      }
                    },
                  ),
                ),
              ],
            ], // End of children array
          ), // End of ExpansionTile
        ), // End of Theme
      ), // End of Material
    ); // End of Padding
  }
}
