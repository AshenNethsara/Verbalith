import 'package:flutter/material.dart';

import 'core/audio_service.dart';
import 'core/settings_store.dart';
import 'core/theme.dart';
import 'data/database_helper.dart';
import 'domain/models.dart';
import 'domain/srs_scheduler.dart';
import 'features/bank/word_bank_screen.dart';
import 'features/packs/packs_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/study/study_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VerbalithApp());
}

class VerbalithApp extends StatefulWidget {
  const VerbalithApp({super.key});

  @override
  State<VerbalithApp> createState() => _VerbalithAppState();
}

class _VerbalithAppState extends State<VerbalithApp> {
  AppSettings _settings = const AppSettings();
  final AudioService _audio = AudioService();
  List<VocabEntry> _entries = const [];
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final loadedSettings = await SettingsStore.load();
    final entries = await DatabaseHelper.instance.fetchEntries(
      includeMature: loadedSettings.matureSlang,
    );
    if (!mounted) return;
    setState(() {
      _settings = loadedSettings;
      _entries = entries;
    });
  }

  Future<void> _updateSettings(AppSettings next) async {
    setState(() => _settings = next);
    await SettingsStore.save(next);
  }

  SrsScheduler get _scheduler =>
      _settings.srsMode == SrsMode.fsrs ? FsrsScheduler() : Sm2Scheduler();

  @override
  Widget build(BuildContext context) {
    final screens = [
      StudyScreen(
        entries: _entries,
        settings: _settings,
        audio: _audio,
        scheduler: _scheduler,
        onReviewed: (_, __, ___) {},
      ),
      WordBankScreen(settings: _settings, audio: _audio),
      const PacksScreen(),
      SettingsScreen(settings: _settings, onChanged: _updateSettings),
    ];

    return MaterialApp(
      title: 'Verbalith',
      debugShowCheckedModeBanner: false,
      theme: VerbalithTheme.lightTheme(),
      darkTheme: VerbalithTheme.darkTheme(),
      themeMode: _settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Verbalith', style: TextStyle(fontWeight: FontWeight.w800)),
          actions: [
            TextButton(
              onPressed: () =>
                  _updateSettings(_settings.copyWith(showSinhala: !_settings.showSinhala)),
              child: Text(
                'සිං',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _settings.showSinhala
                      ? VerbalithTheme.amberAccent
                      : Colors.grey,
                ),
              ),
            ),
            TextButton(
              onPressed: () => _updateSettings(
                _settings.copyWith(
                  accent: _settings.accent == 'en-US' ? 'en-GB' : 'en-US',
                ),
              ),
              child: Text(_settings.accent == 'en-US' ? 'US' : 'UK'),
            ),
          ],
        ),
        body: IndexedStack(index: _tabIndex, children: screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.psychology_outlined), label: 'Study'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Word Bank'),
            NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'Packs'),
            NavigationDestination(icon: Icon(Icons.tune_outlined), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}
