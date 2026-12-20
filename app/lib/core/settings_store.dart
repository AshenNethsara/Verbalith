import 'package:shared_preferences/shared_preferences.dart';

enum SrsMode { fsrs, sm2 }

enum NoteLevel { minimal, simple, structured }

class AppSettings {
  final bool darkMode;
  final SrsMode srsMode;
  final bool zenMode;
  final bool showSinhala;
  final NoteLevel noteLevel;
  final String accent; // 'en-US' | 'en-GB'
  final bool slowAudio;
  final bool matureSlang;
  final int dailyCap;

  const AppSettings({
    this.darkMode = true,
    this.srsMode = SrsMode.fsrs,
    this.zenMode = false,
    this.showSinhala = true,
    this.noteLevel = NoteLevel.structured,
    this.accent = 'en-US',
    this.slowAudio = false,
    this.matureSlang = false,
    this.dailyCap = 10,
  });

  AppSettings copyWith({
    bool? darkMode,
    SrsMode? srsMode,
    bool? zenMode,
    bool? showSinhala,
    NoteLevel? noteLevel,
    String? accent,
    bool? slowAudio,
    bool? matureSlang,
    int? dailyCap,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      srsMode: srsMode ?? this.srsMode,
      zenMode: zenMode ?? this.zenMode,
      showSinhala: showSinhala ?? this.showSinhala,
      noteLevel: noteLevel ?? this.noteLevel,
      accent: accent ?? this.accent,
      slowAudio: slowAudio ?? this.slowAudio,
      matureSlang: matureSlang ?? this.matureSlang,
      dailyCap: dailyCap ?? this.dailyCap,
    );
  }
}

class SettingsStore {
  static Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      darkMode: prefs.getBool('darkMode') ?? true,
      srsMode: (prefs.getString('srsMode') == 'sm2') ? SrsMode.sm2 : SrsMode.fsrs,
      zenMode: prefs.getBool('zenMode') ?? false,
      showSinhala: prefs.getBool('showSinhala') ?? true,
      noteLevel: NoteLevel.values.firstWhere(
        (e) => e.name == (prefs.getString('noteLevel') ?? 'structured'),
        orElse: () => NoteLevel.structured,
      ),
      accent: prefs.getString('accent') ?? 'en-US',
      slowAudio: prefs.getBool('slowAudio') ?? false,
      matureSlang: prefs.getBool('matureSlang') ?? false,
      dailyCap: prefs.getInt('dailyCap') ?? 10,
    );
  }

  static Future<void> save(AppSettings s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', s.darkMode);
    await prefs.setString('srsMode', s.srsMode.name);
    await prefs.setBool('zenMode', s.zenMode);
    await prefs.setBool('showSinhala', s.showSinhala);
    await prefs.setString('noteLevel', s.noteLevel.name);
    await prefs.setString('accent', s.accent);
    await prefs.setBool('slowAudio', s.slowAudio);
    await prefs.setBool('matureSlang', s.matureSlang);
    await prefs.setInt('dailyCap', s.dailyCap);
  }
}
