import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/audio_service.dart';
import 'core/settings_store.dart';
import 'core/theme.dart';
import 'data/vault_repository.dart';
import 'domain/vault_word.dart';
import 'features/home/home_screen.dart';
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
  List<int> _heatmap14 = List.filled(14, 0);

  PracticeMode _practiceMode = PracticeMode.flashcard;
  String _practiceScope = 'due';
  final String _vaultStatus = 'all';
  final String _vaultTag = 'All';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final words = await _repo.getAllWords();
    final hm = await _repo.get14DayHeatmap();
    if (!mounted) return;
    setState(() {
      _words = words;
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
            content:
                Text(existing == null ? 'Saved to vault' : 'Word updated'),
          ),
        );
      }
    }
  }

  Future<void> _openSettingsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return ListenableBuilder(
          listenable: widget.settings,
          builder: (context, _) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Preferences & Backup',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Pronunciation Accent'),
                      trailing: FilledButton.tonal(
                        onPressed: widget.settings.toggleAccent,
                        child: Text(
                          widget.settings.accent == 'en-GB' ? 'UK' : 'US',
                        ),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Sinhala Hints (සිංහල)'),
                      value: widget.settings.showSinhala,
                      onChanged: (_) => widget.settings.toggleSinhala(),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Gentle Session Cap'),
                      subtitle: Text(
                        'Max ${widget.settings.sessionCap} due cards per session',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 15, label: Text('15')),
                          ButtonSegment(value: 20, label: Text('20')),
                          ButtonSegment(value: 30, label: Text('30')),
                        ],
                        selected: {
                          [15, 20, 30].contains(widget.settings.sessionCap)
                              ? widget.settings.sessionCap
                              : 20,
                        },
                        onSelectionChanged: (s) =>
                            widget.settings.setSessionCap(s.first),
                      ),
                    ),
                    const Divider(height: 24),
                    const Text(
                      'Vault Backup',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(this.context);
                              final json = _repo.exportJsonString(_words);
                              await Clipboard.setData(
                                ClipboardData(text: json),
                              );
                              if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text('JSON backup copied'),
                                ),
                              );
                            },
                            child: const Text('Copy JSON'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(this.context);
                              final csv = _repo.exportCsvString(_words);
                              await Clipboard.setData(ClipboardData(text: csv));
                              if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text('CSV backup copied'),
                                ),
                              );
                            },
                            child: const Text('Copy CSV'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.tonal(
                            onPressed: () async {
                              Navigator.pop(sheetCtx);
                              await _openImportDialog();
                            },
                            child: const Text('Import'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () async {
                            await _repo.seedStarterSamples();
                            await _refresh();
                            if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                          },
                          child: const Text('Load 3 sample words'),
                        ),
                        TextButton(
                          onPressed: () async {
                            await _repo.clearAll();
                            await _refresh();
                            if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: VerbalithColors.rose,
                          ),
                          child: const Text('Clear vault'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openImportDialog() async {
    final ctrl = TextEditingController();
    final imported = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import JSON Backup'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Paste Verbalith JSON array...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                final count = await _repo.importJsonString(ctrl.text);
                if (ctx.mounted) Navigator.pop(ctx, count);
              } catch (_) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Invalid JSON format')),
                  );
                }
              }
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (imported != null) {
      await _refresh();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Imported $imported words')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: widget.settings.toggleDark,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 20,
            ),
          ),
          IconButton(
            tooltip: 'Preferences & Backup',
            onPressed: _openSettingsSheet,
            icon: const Icon(Icons.tune_rounded, size: 20),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _tab,
              children: [
                HomeScreen(
                  words: _words,
                  heatmap14: _heatmap14,
                  settings: widget.settings,
                  audio: widget.audio,
                  onAddWord: () => _openEditor(),
                  onSeedSamples: () async {
                    await _repo.seedStarterSamples();
                    await _refresh();
                  },
                  onLaunchPractice: (mode, {String scope = 'due'}) {
                    setState(() {
                      _practiceMode = mode;
                      _practiceScope = scope;
                      _tab = 1;
                    });
                  },
                ),
                PracticeScreen(
                  words: _words,
                  initialMode: _practiceMode,
                  initialScope: _practiceScope,
                  settings: widget.settings,
                  audio: widget.audio,
                  onWordReviewed: (updated, rating, mode) async {
                    await _repo.recordReview(
                      updated,
                      rating: rating,
                      mode: mode,
                    );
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        backgroundColor: VerbalithColors.indigo,
        foregroundColor: Colors.white,
        tooltip: 'Add word',
        child: const Icon(Icons.add_rounded),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (idx) => setState(() => _tab = idx),
        height: 68,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt_rounded),
            label: 'Practice',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks_rounded),
            label: 'Vault',
          ),
        ],
      ),
    );
  }
}
