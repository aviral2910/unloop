import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:unloop/core/widgets/unloop_logo.dart';
import 'package:unloop/features/streak/domain/break_instance.dart';
import 'package:unloop/features/streak/presentation/controllers/streak_controller.dart';
import 'package:unloop/features/streak/presentation/pages/streak_page.dart';
import 'package:flutter_animate/flutter_animate.dart';

class OnboardingPage extends HookConsumerWidget {
  final Widget? nextScreen;
  const OnboardingPage({super.key, this.nextScreen});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageController = usePageController();
    final selectedReasons = useState<Set<String>>({});

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Theme.of(context).colorScheme.surface,
                    Theme.of(context).colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.3),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: PageView(
              controller: pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _WhyJourneyScreen(
                  onNext: () {
                    pageController.nextPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOutCubic,
                    );
                  },
                ),
                _PersonalizeTriggersScreen(
                  selectedReasons: selectedReasons.value,
                  onToggleReason: (id) {
                    final current = Set<String>.from(selectedReasons.value);
                    if (current.contains(id)) {
                      current.remove(id);
                    } else if (current.length < 5) {
                      current.add(id);
                    }
                    selectedReasons.value = current;
                  },
                  onStart: () async {
                    await ref
                        .read(streakControllerProvider.notifier)
                        .startJourney(selectedReasons.value.toList());

                    if (context.mounted) {
                      if (nextScreen != null) {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (context) => nextScreen!),
                        );
                      } else {
                        Navigator.of(context).pop();
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WhyJourneyScreen extends HookWidget {
  final VoidCallback onNext;

  const _WhyJourneyScreen({required this.onNext});

  @override
  Widget build(BuildContext context) {
    final animationController = useAnimationController(
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    final scaleAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );

    final glowAnimation = Tween<double>(begin: 10.0, end: 30.0).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          Column(
            mainAxisSize: MainAxisSize.min,
            children:
                [
                      AnimatedBuilder(
                        animation: animationController,
                        builder: (context, child) {
                          return Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primary.withValues(alpha: 0.2),
                                  blurRadius: glowAnimation.value,
                                  spreadRadius: glowAnimation.value / 2,
                                ),
                              ],
                            ),
                            child: Transform.scale(
                              scale: scaleAnimation.value,
                              child: const UnloopLogo(size: 120),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 64),
                      Text(
                        'Retention Unloop',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.6,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          children: [
                            const TextSpan(
                              text: 'Break free from ',
                            ),
                            const TextSpan(
                              text: 'PMO (Porn, Masturbation & Orgasm)',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFFD700), // Golden color
                              ),
                            ),
                            const TextSpan(
                              text: ' and preserve your ',
                            ),
                            TextSpan(
                              text: 'Vital Energy'
                                  .toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFFD700), // Golden color
                              ),
                            ),
                            const TextSpan(
                              text:
                                  '.\nLet your mind\'s reward system naturally heal as you master your impulses.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      const _FeatureRow(
                        icon: Icons.auto_graph,
                        text: 'Track your days of true self-mastery',
                      ),
                      const SizedBox(height: 16),
                      const _FeatureRow(
                        icon: Icons.psychology,
                        text: 'Identify and understand your triggers',
                      ),
                      const SizedBox(height: 16),
                      const _FeatureRow(
                        icon: Icons.energy_savings_leaf,
                        text: 'Preserve your vital energy for good',
                      ),
                    ]
                    .animate(interval: 50.ms)
                    .fadeIn(
                      delay: 300.ms,
                      duration: 600.ms,
                      curve: Curves.easeOutCubic,
                    )
                    .slideY(
                      delay: 300.ms,
                      begin: 0.1,
                      end: 0,
                      curve: Curves.easeOutCubic,
                    ),
          ),
          const Spacer(),
          SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: onNext,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Enter the Unloop',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              )
              .animate()
              .fadeIn(delay: 800.ms, duration: 600.ms)
              .slideY(
                delay: 800.ms,
                begin: 0.1,
                end: 0,
                curve: Curves.easeOutCubic,
              ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.9),
            ),
          ),
        ),
      ],
    );
  }
}

class _PersonalizeTriggersScreen extends StatelessWidget {
  final Set<String> selectedReasons;
  final Function(String) onToggleReason;
  final VoidCallback onStart;

  const _PersonalizeTriggersScreen({
    required this.selectedReasons,
    required this.onToggleReason,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final availableReasons = BreakReason.all
        .where((r) => r.id != 'other')
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
              padding: const EdgeInsets.fromLTRB(32, 48, 32, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Know Your Triggers',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.2),
                  const SizedBox(height: 16),
                  Text(
                    'Select up to 5 triggers that you want to be mindful of. We will use these to personalize your insights.',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${selectedReasons.length}/5 selected',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: selectedReasons.length == 5
                          ? Theme.of(context).colorScheme.error
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            )
            .animate()
            .fadeIn(delay: 300.ms, duration: 600.ms)
            .slideY(
              delay: 300.ms,
              begin: 0.05,
              end: 0,
              curve: Curves.easeOutCubic,
            ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: availableReasons.length,
            itemBuilder: (context, index) {
              final reason = availableReasons[index];
              final isSelected = selectedReasons.contains(reason.id);

              return GestureDetector(
                onTap: () {
                  if (!isSelected && selectedReasons.length >= 5) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('You can only select up to 5 triggers.'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                    return;
                  }
                  onToggleReason(reason.id);
                },
                behavior: HitTestBehavior.opaque,
                child:
                    Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Theme.of(
                                    context,
                                  ).colorScheme.primary.withValues(alpha: 0.1)
                                : Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.primary.withValues(alpha: 0.5)
                                  : Theme.of(context).colorScheme.outline
                                        .withValues(alpha: 0.1),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      reason.title,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      reason.description,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.transparent,
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(context).colorScheme.outline
                                              .withValues(alpha: 0.3),
                                    width: 2,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        size: 16,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        )
                        .animate(delay: 300.ms + (index * 50).ms)
                        .fadeIn(duration: 500.ms)
                        .slideX(
                          begin: 0.05,
                          end: 0,
                          curve: Curves.easeOutCubic,
                        ),
              );
            },
          ),
        ),
        Padding(
              padding: const EdgeInsets.all(32.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: selectedReasons.isNotEmpty ? onStart : null,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Start Journey',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            )
            .animate()
            .fadeIn(delay: 700.ms, duration: 600.ms)
            .slideY(
              delay: 700.ms,
              begin: 0.1,
              end: 0,
              curve: Curves.easeOutCubic,
            ),
      ],
    );
  }
}
