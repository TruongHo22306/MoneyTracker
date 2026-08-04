import 'package:flutter/material.dart';

import 'core/settings/app_settings_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/navigation/screens/main_navigation_screen.dart';
import 'features/security/screens/app_lock_gate.dart';

//onboarding_HDSH cho newbie
import 'features/onboarding/screens/onboarding_gate.dart';

class MoneyManagerApp extends StatelessWidget {
  final AppSettingsController settingsController;

  const MoneyManagerApp({super.key, required this.settingsController});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settingsController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Money Tracker',
          debugShowCheckedModeBanner: false,
          themeMode: settingsController.themeMode,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          home: OnboardingGate(
            child: AppLockGate(
              child: MainNavigationScreen(
                settingsController: settingsController,
              ),
            ),
          ),
        );
      },
    );
  }
}
