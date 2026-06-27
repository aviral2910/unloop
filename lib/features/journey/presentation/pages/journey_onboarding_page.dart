import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:unloop/features/journey/presentation/controllers/journey_controller.dart';
import 'package:unloop/features/journey/presentation/pages/soul_journey_path_page.dart';

class JourneyOnboardingPage extends HookConsumerWidget {
  const JourneyOnboardingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                    Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: _IntroScreen(
              onStart: () async {
                await ref.read(journeyControllerProvider.notifier).startJourney();
                if (context.mounted) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context) => const SoulJourneyPathPage()),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroScreen extends HookWidget {
  final VoidCallback onStart;

  const _IntroScreen({required this.onStart});

  @override
  Widget build(BuildContext context) {
    final animationController = useAnimationController(
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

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
            children: [
              AnimatedBuilder(
                animation: animationController,
                builder: (context, child) {
                  return Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.2),
                          blurRadius: glowAnimation.value,
                          spreadRadius: glowAnimation.value / 2,
                        ),
                      ],
                    ),
                    child: Icon(Icons.psychology, size: 120, color: Theme.of(context).colorScheme.secondary),
                  );
                },
              ),
              const SizedBox(height: 64),
              Text(
                'Neural Rewire',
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
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  children: const [
                    TextSpan(
                      text: 'Your brain\'s dopamine pathways have been hijacked by instant gratification.\n\n',
                    ),
                    TextSpan(
                      text: 'This journey will help you harness ',
                    ),
                    TextSpan(
                      text: 'neuroplasticity',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.cyanAccent,
                      ),
                    ),
                    TextSpan(
                      text: ' to rebuild your natural dopamine baseline and master your impulses.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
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
              onPressed: onStart,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Start Rewiring',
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
