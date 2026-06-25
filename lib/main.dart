import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'features/streak/data/streak_repository.dart';
import 'features/splash/presentation/pages/splash_page.dart';
import 'package:device_preview/device_preview.dart';
import 'core/providers/device_preview_provider.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const UnloopApp(),
    ),
  );
}

class UnloopApp extends ConsumerWidget {
  const UnloopApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDevicePreviewEnabled = ref.watch(devicePreviewEnabledProvider);

    return DevicePreview(
      enabled: isDevicePreviewEnabled,
      builder: (context) => MaterialApp(
        title: 'Unloop',
        theme: AppTheme.darkTheme,
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        useInheritedMediaQuery: true,
        home: const SplashPage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
