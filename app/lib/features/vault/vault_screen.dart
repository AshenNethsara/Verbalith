import 'package:flutter/material.dart';
import '../../core/audio_service.dart';
import '../../core/settings_store.dart';
import '../../core/theme.dart';
import '../../domain/vault_word.dart';

class VaultScreen extends StatefulWidget {
  final List<VaultWord> words;
  final String initialStatus;
  final String initialTag;
  final SettingsStore settings;
  final AudioService audio;
  final VoidCallback onAddWord;
  final void Function(VaultWord word) onEditWord;
  final Future<void> Function(VaultWord word) onToggleStar;
  final Future<void> Function(VaultWord word) onToggleMastered;
  final Future<void> Function(String id) onDeleteWord;
  final Future<void> Function() onSeedSamples;
  final Future<void> Function() onClearAll;

  const VaultScreen({
    super.key,
    required this.words,
    required this.initialStatus,
    required this.initialTag,
    required this.settings,
    required this.audio,
    required this.onAddWord,
    required this.onEditWord,
    required this.onToggleStar,
    required this.onToggleMastered,
    required this.onDeleteWord,
    required this.onSeedSamples,
    required this.onClearAll,
  });

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  late String _statusFilter;
  late String _tagFilter;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _statusFilter = widget.initialStatus;
    _tagFilter = widget.initialTag;
  }

  @override
  void didUpdateWidget(covariant VaultScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialStatus != widget.initialStatus) {
      _statusFilter = widget.initialStatus;
    }
    if (oldWidget.initialTag != widget.initialTag) {
      _tagFilter = widget.initialTag;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? Colors.white60 : Colors.black54;
    final cardBg =
        isDark ? VerbalithColors.surfaceDark : VerbalithColors.surfaceLight;
    final cardBorder =
        isDark ? VerbalithColors.borderDark : VerbalithColors.borderLight;

    final allTags = <String>{};
    for (final w in widget.words) {
      allTags.addAll(w.tags.where((t) => t.trim().isNotEmpty));
    }
    final sortedTags = allTags.toList()..sort();

    final q = _query.trim().toLowerCase();
    final filtered = widget.words.where((w) {
      final statusOk = switch (_statusFilter) {
        'starred' => w.starred,
        'new' => w.status == WordStatus.newWord,
        'learning' => w.status == WordStatus.learning,
        'mastered' => w.status == WordStatus.mastered,
        _ => true,
      };
      final tagOk = _tagFilter == 'All' || w.tags.contains(_tagFilter);
      final qOk = q.isEmpty ||
          w.word.toLowerCase().contains(q) ||
          w.meaning.toLowerCase().contains(q) ||
          w.synonyms.join(' ').toLowerCase().contains(q) ||
          w.tags.join(' ').toLowerCase().contains(q) ||
          w.personalNote.toLowerCase().contains(q);
      return statusOk && tagOk && qOk;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'My Vault',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            Row(
              children: [
                TextButton(
                  onPressed: widget.onSeedSamples,
                  child: const Text('Samples', style: TextStyle(fontSize: 12)),
                ),
                TextButton(
                  onPressed: widget.onClearAll,
                  style: TextButton.styleFrom(
                      foregroundColor: VerbalithColors.rose),
                  child: const Text('Clear', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded, size: 18),
            hintText: 'Search words, meanings, synonyms, tags...',
          ),
        ),
        const SizedBox(height: 10),

        // Status Pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final entry in const [
                ('all', 'All'),
                ('starred', 'Starred'),
                ('new', 'New'),
                ('learning', 'Learning'),
                ('mastered', 'Mastered'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(entry.$2, style: const TextStyle(fontSize: 12)),
                    selected: _statusFilter == entry.$1,
                    onSelected: (_) => setState(() => _statusFilter = entry.$1),
                  ),
                ),
            ],
          ),
        ),

        // Custom Tags Bar
        if (sortedTags.isNotEmpty) ...[
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: const Text('All Tags', style: TextStyle(fontSize: 11)),
                    selected: _tagFilter == 'All',
                    onSelected: (_) => setState(() => _tagFilter = 'All'),
                  ),
                ),
                for (final t in sortedTags)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text('#$t', style: const TextStyle(fontSize: 11)),
                      selected: _tagFilter == t,
                      onSelected: (_) => setState(() => _tagFilter = t),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: cardBorder),
            ),
            child: Column(
              children: [
                const Text('No words yet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(
                  'Your vault stays clean — add only the words you want to master.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: muted),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: widget.onAddWord,
                  child: const Text('Add First Word'),
                ),
              ],
            ),
          )
        else
          for (final w in filtered)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: VerbalithColors.indigo.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(w.pos,
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: VerbalithColors.indigo)),
                          ),
                          const SizedBox(width: 8),
                          Text(w.status.label,
                              style: TextStyle(fontSize: 11, color: muted)),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () => widget.onToggleStar(w),
                            icon: Icon(
                              w.starred
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 18,
                              color: w.starred ? VerbalithColors.amber : muted,
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () => widget.audio.speak(
                              w.word,
                              accent: widget.settings.accent,
                            ),
                            icon: const Icon(Icons.volume_up_rounded, size: 18),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () => widget.onEditWord(w),
                            icon: const Icon(Icons.edit_outlined, size: 17),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () => widget.onToggleMastered(w),
                            icon: Icon(
                              Icons.check_circle_outline_rounded,
                              size: 18,
                              color: w.status == WordStatus.mastered
                                  ? VerbalithColors.emerald
                                  : muted,
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () => widget.onDeleteWord(w.id),
                            icon: const Icon(Icons.delete_outline_rounded,
                                size: 18, color: VerbalithColors.rose),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    spacing: 8,
                    children: [
                      Text(w.word,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      if (w.ipa.isNotEmpty)
                        Text(w.ipa,
                            style: TextStyle(
                                fontSize: 12,
                                fontFamily: 'monospace',
                                color: muted)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(w.meaning, style: const TextStyle(fontSize: 14)),
                  if (w.example.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('"${w.example}"',
                        style: TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: muted)),
                  ],
                  if (w.hasDeepDetails)
                    Theme(
                      data: Theme.of(context)
                          .copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: const EdgeInsets.only(bottom: 4),
                        title: Text('Deep details',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: muted)),
                        children: [
                          if (w.collocations.isNotEmpty)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: w.collocations
                                    .map((c) => Chip(
                                          label: Text(c,
                                              style:
                                                  const TextStyle(fontSize: 11)),
                                          visualDensity: VisualDensity.compact,
                                        ))
                                    .toList(),
                              ),
                            ),
                          if (w.synonyms.isNotEmpty)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Synonyms: ${w.synonyms.join(', ')}',
                                  style: TextStyle(fontSize: 12, color: muted)),
                            ),
                          if (w.antonyms.isNotEmpty)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Antonyms: ${w.antonyms.join(', ')}',
                                  style: TextStyle(fontSize: 12, color: muted)),
                            ),
                          if (w.wordFamily.isNotEmpty)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Family: ${w.wordFamily.join(' · ')}',
                                  style: TextStyle(fontSize: 12, color: muted)),
                            ),
                          if (w.personalNote.isNotEmpty)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Note: ${w.personalNote}',
                                  style: TextStyle(fontSize: 12, color: muted)),
                            ),
                          if (w.userSentences.isNotEmpty)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'My sentence: "${w.userSentences.first}"',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: VerbalithColors.emerald),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (w.tags.isNotEmpty ||
                      (widget.settings.showSinhala && w.sinhalaHint.isNotEmpty))
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Wrap(
                              spacing: 6,
                              children: w.tags
                                  .map((t) => Text('#$t',
                                      style: TextStyle(
                                          fontSize: 11, color: muted)))
                                  .toList(),
                            ),
                          ),
                          if (widget.settings.showSinhala &&
                              w.sinhalaHint.isNotEmpty)
                            Text(
                              w.sinhalaHint,
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: VerbalithColors.indigo),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
      ],
    );
  }
}
