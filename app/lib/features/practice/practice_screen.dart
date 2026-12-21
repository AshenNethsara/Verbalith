import 'package:flutter/material.dart';
import '../../core/audio_service.dart';
import '../../core/settings_store.dart';
import '../../core/theme.dart';
import '../../domain/vault_word.dart';

class PracticeScreen extends StatefulWidget {
  final List<VaultWord> words;
  final PracticeMode initialMode;
  final String initialScope;
  final SettingsStore settings;
  final AudioService audio;
  final Future<void> Function(VaultWord updatedWord) onWordReviewed;
  final Future<void> Function(VaultWord updatedWord) onSaveSentence;
  final VoidCallback onAddWord;

  const PracticeScreen({
    super.key,
    required this.words,
    required this.initialMode,
    required this.initialScope,
    required this.settings,
    required this.audio,
    required this.onWordReviewed,
    required this.onSaveSentence,
    required this.onAddWord,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late PracticeMode _mode;
  late String _scope;
  List<VaultWord> _queue = [];
  int _idx = 0;
  bool _revealed = false;
  String? _typedFeedback;
  final _answerCtrl = TextEditingController();
  final _sentenceCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _scope = widget.initialScope;
    _rebuildQueue();
  }

  @override
  void didUpdateWidget(covariant PracticeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialMode != widget.initialMode ||
        oldWidget.initialScope != widget.initialScope) {
      _mode = widget.initialMode;
      _scope = widget.initialScope;
      _rebuildQueue();
    }
  }

  @override
  void dispose() {
    _answerCtrl.dispose();
    _sentenceCtrl.dispose();
    super.dispose();
  }

  void _rebuildQueue() {
    List<VaultWord> pool = List.of(widget.words);
    if (_scope == 'due') {
      final due = pool.where((w) => w.status != WordStatus.mastered).toList();
      pool = due.isNotEmpty ? due : pool;
    } else if (_scope == 'weak') {
      pool = pool
          .where((w) => w.lapses > 0 || w.status == WordStatus.learning)
          .toList();
    } else if (_scope == 'starred') {
      pool = pool.where((w) => w.starred).toList();
    }
    _queue = pool;
    _idx = 0;
    _revealed = false;
    _typedFeedback = null;
    _answerCtrl.clear();
    _sentenceCtrl.clear();
  }

  String _makeCloze(String example, String word) {
    if (example.trim().isEmpty) return 'Recall the word "$word" in context.';
    final regex = RegExp('\\b${RegExp.escape(word)}[a-zA-Z]*\\b', caseSensitive: false);
    if (regex.hasMatch(example)) {
      return example.replaceFirst(regex, '______');
    }
    return example;
  }

  void _checkTyped(VaultWord item) {
    final typed = _answerCtrl.text.trim().toLowerCase();
    setState(() {
      _typedFeedback =
          (typed.isNotEmpty && typed == item.word.toLowerCase()) ? 'exact' : 'review';
      _revealed = true;
    });
  }

  Future<void> _rate(VaultWord item, ReviewRating rating) async {
    final updated = VaultSrsEngine.review(item, rating, mode: _mode);
    await widget.onWordReviewed(updated);
    if (!mounted) return;
    setState(() {
      _idx += 1;
      _revealed = false;
      _typedFeedback = null;
      _answerCtrl.clear();
      _sentenceCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? Colors.white60 : Colors.black54;
    final cardBg =
        isDark ? VerbalithColors.surfaceDark : VerbalithColors.surfaceLight;
    final cardBorder =
        isDark ? VerbalithColors.borderDark : VerbalithColors.borderLight;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // 5-Mode Selector
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: PracticeMode.values.map((m) {
              final active = m == _mode;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(m.label, style: const TextStyle(fontSize: 12)),
                  selected: active,
                  onSelected: (_) {
                    setState(() {
                      _mode = m;
                      _revealed = false;
                      _typedFeedback = null;
                      _answerCtrl.clear();
                      _sentenceCtrl.clear();
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),

        // Scope Selector
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final entry in const [
                ('due', 'Due'),
                ('weak', 'Needs Attention'),
                ('starred', 'Starred'),
                ('all', 'All Words'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(entry.$2, style: const TextStyle(fontSize: 11)),
                    selected: _scope == entry.$1,
                    onSelected: (_) {
                      setState(() {
                        _scope = entry.$1;
                        _rebuildQueue();
                      });
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Progress Bar
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            minHeight: 5,
            value: _queue.isEmpty
                ? 0
                : (_idx / _queue.length).clamp(0.0, 1.0),
            backgroundColor: isDark
                ? Colors.white.withOpacity(0.08)
                : Colors.black.withOpacity(0.08),
            valueColor: const AlwaysStoppedAnimation(VerbalithColors.indigo),
          ),
        ),
        const SizedBox(height: 16),

        // Drill Card
        Container(
          padding: const EdgeInsets.all(22),
          constraints: const BoxConstraints(minHeight: 340),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: cardBorder),
          ),
          child: _queue.isEmpty
              ? _buildEmpty(muted)
              : _idx >= _queue.length
                  ? _buildComplete(muted)
                  : _buildCard(_queue[_idx], isDark, muted),
        ),
      ],
    );
  }

  Widget _buildEmpty(Color muted) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.inbox_rounded, size: 36, color: VerbalithColors.indigo),
        const SizedBox(height: 12),
        const Text('No words in this filter',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text('Add words to your personal vault or switch to All Words.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: muted)),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: widget.onAddWord,
          child: const Text('Add Word'),
        ),
      ],
    );
  }

  Widget _buildComplete(Color muted) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.check_circle_rounded,
            size: 42, color: VerbalithColors.emerald),
        const SizedBox(height: 12),
        const Text('Practice Complete',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text('Reviewed ${_queue.length} words from your vault.',
            style: TextStyle(fontSize: 13, color: muted)),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () => setState(_rebuildQueue),
          child: const Text('Practice Again'),
        ),
      ],
    );
  }

  Widget _buildCard(VaultWord item, bool isDark, Color muted) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${_idx + 1} / ${_queue.length} · ${item.pos}',
                style: TextStyle(fontSize: 12, color: muted)),
            IconButton(
              onPressed: () =>
                  widget.audio.speak(item.word, accent: widget.settings.accent),
              icon: const Icon(Icons.volume_up_rounded, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Mode-specific Prompt
        if (_mode == PracticeMode.flashcard) ...[
          Text(
            item.word,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
          ),
          if (item.ipa.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              item.ipa,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: muted),
            ),
          ],
        ] else if (_mode == PracticeMode.cloze) ...[
          Text(
            '"${_makeCloze(item.example, item.word)}"',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            'Hint: ${item.meaning}',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: muted),
          ),
          if (!_revealed) _buildTypedRow(item, 'Type missing word...'),
        ] else if (_mode == PracticeMode.reverse) ...[
          Text(
            '"${item.meaning}"',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
          ),
          if (item.synonyms.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Synonyms: ${item.synonyms.join(', ')}',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ],
          if (!_revealed) _buildTypedRow(item, 'Type the exact word...'),
        ] else if (_mode == PracticeMode.listen) ...[
          Center(
            child: FilledButton.icon(
              onPressed: () =>
                  widget.audio.speak(item.word, accent: widget.settings.accent),
              style: FilledButton.styleFrom(
                backgroundColor: VerbalithColors.indigo,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              icon: const Icon(Icons.volume_up_rounded),
              label: const Text('Play Pronunciation'),
            ),
          ),
          if (!_revealed) _buildTypedRow(item, 'Type what you heard...'),
        ] else ...[
          Text(
            item.word,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(item.meaning,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: muted)),
          const SizedBox(height: 12),
          TextField(
            controller: _sentenceCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: "Write your own sentence using '${item.word}'...",
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: () async {
              final text = _sentenceCtrl.text.trim();
              if (text.isNotEmpty) {
                final updated = item.copyWith(
                  userSentences: [text, ...item.userSentences],
                );
                await widget.onSaveSentence(updated);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sentence saved to word')),
                  );
                }
              }
              if (mounted) setState(() => _revealed = true);
            },
            child: const Text('Save Sentence & Reveal'),
          ),
        ],

        // Revealed Deep Details
        if (_revealed) ...[
          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.word,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: VerbalithColors.indigo,
                ),
              ),
              if (_typedFeedback != null)
                Chip(
                  label: Text(
                    _typedFeedback == 'exact' ? 'Exact match' : 'Check spelling',
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(item.meaning, style: const TextStyle(fontSize: 14)),
          if (item.example.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('"${item.example}"',
                style: TextStyle(
                    fontSize: 12, fontStyle: FontStyle.italic, color: muted)),
          ],
          if (item.collocations.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: item.collocations
                  .map((c) => Chip(
                        label: Text(c, style: const TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            ),
          ],
          if (item.synonyms.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Synonyms: ${item.synonyms.join(', ')}',
                style: TextStyle(fontSize: 12, color: muted)),
          ],
          if (item.antonyms.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Antonyms: ${item.antonyms.join(', ')}',
                style: TextStyle(fontSize: 12, color: muted)),
          ],
          if (item.wordFamily.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Family: ${item.wordFamily.join(' · ')}',
                style: TextStyle(fontSize: 12, color: muted)),
          ],
          if (widget.settings.showSinhala && item.sinhalaHint.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('සිංහල: ${item.sinhalaHint}',
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: VerbalithColors.indigo)),
          ],
        ],

        const SizedBox(height: 20),

        // Action Bar
        if (!_revealed)
          FilledButton(
            onPressed: () => setState(() => _revealed = true),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('Reveal Full Card',
                style: TextStyle(fontWeight: FontWeight.w600)),
          )
        else
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () => _rate(item, ReviewRating.again),
                  style: FilledButton.styleFrom(
                    backgroundColor: VerbalithColors.rose.withOpacity(0.14),
                    foregroundColor: VerbalithColors.rose,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Again',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () => _rate(item, ReviewRating.good),
                  style: FilledButton.styleFrom(
                    backgroundColor: VerbalithColors.indigo.withOpacity(0.14),
                    foregroundColor: VerbalithColors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Good',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () => _rate(item, ReviewRating.mastered),
                  style: FilledButton.styleFrom(
                    backgroundColor: VerbalithColors.emerald.withOpacity(0.14),
                    foregroundColor: VerbalithColors.emerald,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Mastered',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildTypedRow(VaultWord item, String hint) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _answerCtrl,
              textAlign: TextAlign.center,
              decoration: InputDecoration(hintText: hint),
              onSubmitted: (_) => _checkTyped(item),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => _checkTyped(item),
            style: FilledButton.styleFrom(
              backgroundColor: VerbalithColors.indigo,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Check'),
          ),
        ],
      ),
    );
  }
}
