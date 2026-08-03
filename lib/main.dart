import 'package:flutter/material.dart';

import 'app.dart';
import 'core/settings/app_settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settingsController = AppSettingsController();
  await settingsController.load();

  runApp(MoneyManagerApp(settingsController: settingsController));
}
