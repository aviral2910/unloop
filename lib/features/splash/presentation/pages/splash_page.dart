import 'dart:ui' as ui;
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:unloop/core/widgets/unloop_logo.dart';
import '../../../../features/home/presentation/pages/home_page.dart';

class SplashPage extends HookWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Animation controller for continuous rotation
    final rotationController = useAnimationController(
      duration: const Duration(seconds: 24),
    );

    // Faster intro sequence for the splash screen
    final introController = useAnimationController(
      duration: const Duration(milliseconds: 1500),
    );

    useEffect(() {
      rotationController.repeat();
      introController.forward().then((_) {
        // Navigate to HomePage after animation completes, with a nice fade transition
        Future.delayed(const Duration(milliseconds: 500), () {
          if (context.mounted) {
            Navigator.of(context).pushReplacement(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const HomePage(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                transitionDuration: const Duration(milliseconds: 500),
              ),
            );
          }
        });
      });
      return null;
    }, const []);

    return Scaffold(
      backgroundColor: const Color(
        0xFF1A1A1A,
      ), // Matches native splash screen exactly
      body: Center(
        child: const Hero(
          tag: 'unloop_logo_hero',
          child: UnloopLogo(size: 260),
        ),
      ),
    );
  }
}
