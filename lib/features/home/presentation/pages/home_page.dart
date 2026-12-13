import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:unloop/core/widgets/wave_background.dart';
import 'package:unloop/features/streak/presentation/controllers/streak_controller.dart';
import 'package:unloop/core/widgets/unloop_logo.dart';
import 'package:unloop/core/widgets/unloop_logo_overlay.dart';
import 'package:unloop/core/widgets/unloop_app_title.dart';
import 'package:unloop/core/widgets/uat_button.dart';
import 'package:unloop/features/streak/presentation/pages/streak_page.dart';
import 'package:unloop/features/streak/presentation/pages/uat_page.dart';
import 'package:unloop/features/journey/presentation/pages/soul_journey_path_page.dart';
import 'package:unloop/features/journey/presentation/controllers/journey_controller.dart';
import 'package:unloop/features/journey/presentation/pages/journey_onboarding_page.dart';
import 'package:unloop/features/streak/presentation/pages/onboarding_page.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class HomePage extends HookConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Stack(
        children: [
          // const Positioned.fill(
          //   child: WaveBackground(),
          // ),
          CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                pinned: true,
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: Colors.transparent,
                flexibleSpace: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(color: Colors.transparent),
                  ),
                ),
                actions: const [
                  Padding(
                    padding: EdgeInsets.only(right: 12.0),
                    child: UatButton(),
                  ),
                ],
                title: const UnloopAppTitle(size: 20),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _GreetingWidget(),
                      const SizedBox(height: 32),
                      const _SoulJourneyHookCard(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: _UnloopCarousel(),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 120),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GreetingWidget extends StatelessWidget {
  const _GreetingWidget();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'OVERVIEW',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colorScheme.primary,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Dopamine Dashboard',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
            letterSpacing: -1.5,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _RetentionUnloopCard extends HookConsumerWidget {
  const _RetentionUnloopCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streakState = ref.watch(streakControllerProvider);
    final historyList = streakState.history;
    final hasHistory = historyList.isNotEmpty;

    int currentDays = 0;
    if (hasHistory) {
      final startTime = historyList.last.timestamp;
      currentDays = DateTime.now().difference(startTime).inDays;
    }

    return InkWell(
      onTap: () {
        if (!hasHistory) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  const OnboardingPage(nextScreen: StreakPage()),
            ),
          );
        } else {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => const StreakPage()));
        }
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.energy_savings_leaf,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  'Retention Unloop',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!hasHistory) ...[
              Text(
                'Preserve your vital energy. Track your days of true self-mastery and let your mind\'s reward system naturally heal.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 24),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (hasHistory) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CURRENT STREAK',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$currentDays DAYS',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                ] else ...[
                  Text(
                    'Begin your journey today',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SoulJourneyHookCard extends HookConsumerWidget {
  const _SoulJourneyHookCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final journeyState = ref.watch(journeyControllerProvider);
    final isFtux = journeyState.startDate == null;
    final pendingNode = journeyState.getNextPendingNode();

    // Setup pulse animation for FTUX
    final animationController = useAnimationController(
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    final pulseAnimation = Tween<double>(begin: 0.1, end: 0.8).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );

    String statusText;
    bool isActionable;
    Color dotColor;

    if (isFtux) {
      statusText =
          'Welcome to your Neural Rewire. Tap to unlock Day 1 and discover the exact science of how your brain tricks you.';
      isActionable = true;
      dotColor = Theme.of(context).colorScheme.primary;
    } else if (pendingNode != null) {
      statusText =
          'Day ${pendingNode.day} Unlocked: ${pendingNode.title}. Tap to rewire.';
      isActionable = true;
      dotColor = Theme.of(context).colorScheme.secondary;
    } else {
      statusText =
          'Lesson Complete. Your next neural pathway unlocks tomorrow.';
      isActionable = false;
      dotColor = Theme.of(context).colorScheme.primary;
    }

    return AnimatedBuilder(
      animation: pulseAnimation,
      builder: (context, child) {
        return InkWell(
          onTap: () {
            if (isFtux) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const JourneyOnboardingPage(),
                ),
              );
            } else {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const SoulJourneyPathPage(),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isFtux
                    ? Theme.of(context).colorScheme.primary.withValues(
                        alpha: pulseAnimation.value,
                      )
                    : Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.1),
                width: isFtux ? 2.0 : 1.0,
              ),
              boxShadow: isFtux
                  ? [
                      BoxShadow(
                        color: Theme.of(context).colorScheme.primary.withValues(
                          alpha: pulseAnimation.value * 0.2,
                        ),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ]
                  : [],
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.psychology,
                      color: isFtux
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.secondary,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Neural Rewire',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Harness neuroplasticity to rebuild your dopamine baseline and master your impulses.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surface.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: dotColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dotColor,
                          boxShadow: isActionable
                              ? [
                                  BoxShadow(
                                    color: dotColor.withValues(alpha: 0.5),
                                    blurRadius: 6,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isActionable
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isActionable
                                ? Theme.of(context).colorScheme.onSurface
                                : Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                      Icon(
                        isActionable
                            ? Icons.play_circle_fill
                            : Icons.check_circle,
                        color: dotColor,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _UnloopCarousel extends StatelessWidget {
  const _UnloopCarousel();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      clipBehavior: Clip.none,
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: 300,
            child: _RetentionUnloopCard(),
          ),
          const SizedBox(width: 16),
          const SizedBox(
            width: 300,
            child: _UnloopTrapCard(
              title: 'Attention Unloop',
              description: 'Break the algorithmic trance. Reclaim your deep focus from short-form video.',
              icon: Icons.center_focus_strong,
            ),
          ),
          const SizedBox(width: 16),
          const SizedBox(
            width: 300,
            child: _UnloopTrapCard(
              title: 'Metabolic Unloop',
              description: 'Stabilize your daily energy. Break the cycle of sugar spikes and processed cravings.',
              icon: Icons.health_and_safety,
            ),
          ),
          const SizedBox(width: 16),
          const SizedBox(
            width: 300,
            child: _UnloopTrapCard(
              title: 'Virtual Unloop',
              description: 'Anchor yourself in reality. Disconnect from digital validation and virtual rewards.',
              icon: Icons.nature_people,
            ),
          ),
          const SizedBox(width: 16),
          const SizedBox(
            width: 300,
            child: _UnloopTrapCard(
              title: 'Impulse Unloop',
              description: 'Master the \'buy\' urge. Intercept the cycle of impulsive shopping and dopamine-chasing.',
              icon: Icons.account_balance_wallet,
            ),
          ),
        ],
      ),
    );
  }
}

class _UnloopTrapCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const _UnloopTrapCard({
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // For now, no action.
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Coming Soon',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                  ),
                ),
                Icon(
                  Icons.lock_outline,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
