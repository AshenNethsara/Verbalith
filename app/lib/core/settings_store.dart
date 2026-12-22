import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore extends ChangeNotifier {
  static const _kDark = 'v3_dark_mode';
  static const _kSinhala = 'v3_show_sinhala';
  static const _kAccent = 'v3_accent';
  static const _kSessionCap = 'v3_gentle_session_cap';
  static const _kRetention = 'v3_desired_retention';

  bool isDark = true;
  bool showSinhala = true;
  String accent = 'en-GB';
  int sessionCap = 20;
  double desiredRetention = 0.90;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    isDark = prefs.getBool(_kDark) ?? true;
    showSinhala = prefs.getBool(_kSinhala) ?? true;
    accent = prefs.getString(_kAccent) ?? 'en-GB';
    sessionCap = prefs.getInt(_kSessionCap) ?? 20;
    desiredRetention = prefs.getDouble(_kRetention) ?? 0.90;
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

  Future<void> setSessionCap(int cap) async {
    sessionCap = cap.clamp(10, 50);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kSessionCap, sessionCap);
  }
}
