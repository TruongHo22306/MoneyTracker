import 'package:shared_preferences/shared_preferences.dart';

class AppTourService {
  AppTourService._();

  static const String _activeKey = 'interactive_tour_active';
  static const String _completedKey = 'interactive_tour_completed';
  static const String _stepKey = 'interactive_tour_step';

  static Future<bool> isActive() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_activeKey) ?? false;
  }

  static Future<bool> isCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_completedKey) ?? false;
  }

  static Future<int> getCurrentStep() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_stepKey) ?? 0;
  }

  static Future<void> start() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool(_completedKey) ?? false;

    if (completed) {
      await prefs.setBool(_activeKey, false);
      await prefs.setInt(_stepKey, 0);
      return;
    }

    await prefs.setBool(_activeKey, true);
    await prefs.setBool(_completedKey, false);
    await prefs.setInt(_stepKey, 0);
  }

  static Future<void> saveStep(int step) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_stepKey, step);
  }

  static Future<void> finish() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_activeKey, false);
    await prefs.setBool(_completedKey, true);
    await prefs.setInt(_stepKey, 0);
  }

  static Future<void> skip() async {
    await finish();
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_activeKey);
    await prefs.remove(_completedKey);
    await prefs.remove(_stepKey);
  }
}
