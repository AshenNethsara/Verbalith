import 'package:flutter/material.dart';
import 'core/audio_service.dart';
import 'core/settings_store.dart';
import 'core/theme.dart';
import 'data/vault_repository.dart';
import 'domain/vault_word.dart';
import 'features/bento/bento_home_screen.dart';
import 'features/practice/practice_screen.dart';
import 'features/vault/vault_screen.dart';
import 'features/vault/word_editor_sheet.dart';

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
  final SettingsStore _settings = SettingsStore();
  final AudioService _audio = AudioService();

  @override
  void initState() {
    super.initState();
    _settings.load();
  }

  @override
  void dispose() {
    _audio.stop();
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Verbalith',
          debugShowCheckedModeBanner: false,
          theme: VerbalithTheme.light(),
          darkTheme: VerbalithTheme.dark(),
          themeMode: _settings.isDark ? ThemeMode.dark : ThemeMode.light,
          home: VerbalithShell(settings: _settings, audio: _audio),
        );
      },
    );
  }
}

class VerbalithShell extends StatefulWidget {
  final SettingsStore settings;
  final AudioService audio;

  const VerbalithShell({
    super.key,
    required this.settings,
    required this.audio,
  });

  @override
  State<VerbalithShell> createState() => _VerbalithShellState();
}

class _VerbalithShellState extends State<VerbalithShell> {
  final _repo = VaultRepository.instance;
  int _tab = 0;
  bool _loading = true;
  List<VaultWord> _words = [];
  int _todayReviews = 0;
  List<int> _heatmap14 = List.filled(14, 0);

  PracticeMode _practiceMode = PracticeMode.flashcard;
  String _practiceScope = 'due';
  String _vaultStatus = 'all';
  String _vaultTag = 'All';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final words = await _repo.getAllWords();
    final today = await _repo.getTodayReviewCount();
    final hm = await _repo.get14DayHeatmap();
    if (!mounted) return;
    setState(() {
      _words = words;
      _todayReviews = today;
      _heatmap14 = hm;
      _loading = false;
    });
  }

  Future<void> _openEditor({VaultWord? existing}) async {
    final result = await showModalBottomSheet<VaultWord>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WordEditorSheet(existing: existing),
    );
    if (result != null) {
      await _repo.upsertWord(result);
      await _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(existing == null ? 'Saved to vault' : 'Word updated'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border =
        isDark ? VerbalithColors.borderDark : VerbalithColors.borderLight;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: isDark ? Colors.white : const Color(0xFF18181B),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                'V',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.black : Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Verbalith',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: widget.settings.toggleAccent,
            style: TextButton.styleFrom(
              minimumSize: const Size(38, 34),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(
              widget.settings.accent == 'en-GB' ? 'UK' : 'US',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          TextButton(
            onPressed: widget.settings.toggleSinhala,
            style: TextButton.styleFrom(
              minimumSize: const Size(38, 34),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              foregroundColor: widget.settings.showSinhala
                  ? VerbalithColors.indigo
                  : (isDark ? Colors.white54 : Colors.black45),
            ),
            child: const Text('සිං',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
          IconButton(
            onPressed: widget.settings.toggleDark,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 19,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 2),
            child: FilledButton.icon(
              onPressed: () => _openEditor(),
              style: FilledButton.styleFrom(
                backgroundColor:
                    isDark ? Colors.white : const Color(0xFF18181B),
                foregroundColor: isDark ? Colors.black : Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: const Size(0, 34),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Add',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _tab,
              children: [
                BentoHomeScreen(
                  words: _words,
                  todayReviews: _todayReviews,
                  heatmap14: _heatmap14,
                  settings: widget.settings,
                  audio: widget.audio,
                  onAddWord: () => _openEditor(),
                  onLaunchPractice: (mode, {String scope = 'due'}) {
                    setState(() {
                      _practiceMode = mode;
                      _practiceScope = scope;
                      _tab = 1;
                    });
                  },
                  onOpenVaultFilter: ({String? status, String? tag}) {
                    setState(() {
                      _vaultStatus = status ?? 'all';
                      _vaultTag = tag ?? 'All';
                      _tab = 2;
                    });
                  },
                  onExportJson: () => _repo.exportJsonString(_words),
                  onExportCsv: () => _repo.exportCsvString(_words),
                  onImportJson: (raw) async {
                    final count = await _repo.importJsonString(raw);
                    await _refresh();
                    return count;
                  },
                ),
                PracticeScreen(
                  words: _words,
                  initialMode: _practiceMode,
                  initialScope: _practiceScope,
                  settings: widget.settings,
                  audio: widget.audio,
                  onWordReviewed: (updated) async {
                    await _repo.recordReview(updated);
                    await _refresh();
                  },
                  onSaveSentence: (updated) async {
                    await _repo.upsertWord(updated);
                    await _refresh();
                  },
                  onAddWord: () => _openEditor(),
                ),
                VaultScreen(
                  words: _words,
                  initialStatus: _vaultStatus,
                  initialTag: _vaultTag,
                  settings: widget.settings,
                  audio: widget.audio,
                  onAddWord: () => _openEditor(),
                  onEditWord: (w) => _openEditor(existing: w),
                  onToggleStar: (w) async {
                    await _repo.upsertWord(w.copyWith(starred: !w.starred));
                    await _refresh();
                  },
                  onToggleMastered: (w) async {
                    final next = w.status == WordStatus.mastered
                        ? WordStatus.learning
                        : WordStatus.mastered;
                    await _repo.upsertWord(w.copyWith(status: next));
                    await _refresh();
                  },
                  onDeleteWord: (id) async {
                    await _repo.deleteWord(id);
                    await _refresh();
                  },
                  onSeedSamples: () async {
                    await _repo.seedStarterSamples();
                    await _refresh();
                  },
                  onClearAll: () async {
                    await _repo.clearAll();
                    await _refresh();
                  },
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isDark
                ? VerbalithColors.elevatedDark
                : VerbalithColors.surfaceLight,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              _NavDockItem(
                label: 'Bento',
                icon: Icons.grid_view_rounded,
                active: _tab == 0,
                onTap: () => setState(() => _tab = 0),
              ),
              _NavDockItem(
                label: 'Practice',
                icon: Icons.bolt_rounded,
                active: _tab == 1,
                onTap: () => setState(() => _tab = 1),
              ),
              _NavDockItem(
                label: 'Vault',
                icon: Icons.layers_rounded,
                active: _tab == 2,
                onTap: () => setState(() => _tab = 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavDockItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _NavDockItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark ? Colors.white : const Color(0xFF18181B);
    final activeFg = isDark ? Colors.black : Colors.white;
    final inactiveFg = isDark ? Colors.white54 : Colors.black54;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: active ? activeFg : inactiveFg),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? activeFg : inactiveFg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
