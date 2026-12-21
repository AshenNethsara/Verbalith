import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore extends ChangeNotifier {
  static const _kDark = 'v2_dark_mode';
  static const _kSinhala = 'v2_show_sinhala';
  static const _kAccent = 'v2_accent';
  static const _kDailyGoal = 'v2_daily_goal';

  bool isDark = true;
  bool showSinhala = true;
  String accent = 'en-GB';
  int dailyGoal = 10;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    isDark = prefs.getBool(_kDark) ?? true;
    showSinhala = prefs.getBool(_kSinhala) ?? true;
    accent = prefs.getString(_kAccent) ?? 'en-GB';
    dailyGoal = prefs.getInt(_kDailyGoal) ?? 10;
    notifyListeners();
  }

  Future<void> toggleDark() async {
    isDark = !isDark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDark, isDark);
  }

  Future<void> toggleSinhala() async {
    showSinhala = !showSinhala;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSinhala, showSinhala);
  }

  Future<void> toggleAccent() async {
    accent = accent == 'en-GB' ? 'en-US' : 'en-GB';
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAccent, accent);
  }

  Future<void> setDailyGoal(int goal) async {
    dailyGoal = goal.clamp(5, 50);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kDailyGoal, dailyGoal);
  }
}
