import 'package:flutter/material.dart';

import '../../core/audio_service.dart';
import '../../core/settings_store.dart';
import '../../data/database_helper.dart';
import '../../domain/models.dart';

class WordBankScreen extends StatefulWidget {
  final AppSettings settings;
  final AudioService audio;

  const WordBankScreen({
    super.key,
    required this.settings,
    required this.audio,
  });

  @override
  State<WordBankScreen> createState() => _WordBankScreenState();
}

class _WordBankScreenState extends State<WordBankScreen> {
  String _query = '';
  String _typeFilter = 'all';
  List<VocabEntry> _entries = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant WordBankScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings.matureSlang != widget.settings.matureSlang) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final rows = await DatabaseHelper.instance.fetchEntries(
      query: _query,
      entryType: _typeFilter,
      includeMature: widget.settings.matureSlang,
    );
    if (!mounted) return;
    setState(() {
      _entries = rows;
      _loading = false;
    });
  }

  Future<void> _openDetailSheet(VocabEntry entry) async {
    final family = entry.lemmaId != null
        ? await DatabaseHelper.instance.fetchWordFamily(entry.lemmaId!, entry.id)
        : const <VocabEntry>[];

    if (!mounted) return;
    final sense = entry.primarySense;
    final ipa = widget.settings.accent == 'en-US'
        ? (entry.ipaUs ?? '')
        : (entry.ipaUk ?? '');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.headword,
                        style: Theme.of(ctx)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text('$ipa · ${entry.pos ?? ''} · ${entry.cefr ?? ''}'),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () => widget.audio.speak(
                    entry.headword,
                    accent: widget.settings.accent,
                    slow: widget.settings.slowAudio,
                  ),
                  icon: const Icon(Icons.volume_up),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (sense != null) Text(sense.definition),
            if (widget.settings.showSinhala &&
                (entry.sinhalaHint?.isNotEmpty ?? false)) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0x1AF59E0B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(entry.sinhalaHint!),
              ),
            ],
            if (sense?.example1 != null) ...[
              const SizedBox(height: 12),
              Text('• “${sense!.example1!}”',
                  style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
            if (sense?.example2 != null) ...[
              const SizedBox(height: 6),
              Text('• “${sense!.example2!}”',
                  style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
            const SizedBox(height: 12),
            ExpansionTile(
              initiallyExpanded: true,
              title: const Text('Collocations, Word Family & Nuance'),
              childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              children: [
                if (sense != null && sense.collocations.isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: sense.collocations
                          .map((c) => Chip(label: Text(c)))
                          .toList(),
                    ),
                  ),
                if (family.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 6,
                      children: family
                          .map(
                            (f) => ActionChip(
                              label: Text('${f.headword} (${f.pos ?? ''})'),
                              onPressed: () {
                                Navigator.pop(ctx);
                                _openDetailSheet(f);
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
                if (entry.usageNote?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 8),
                  Text('Usage Note: ${entry.usageNote!}'),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const types = [
      ('all', 'All'),
      ('word', 'Words'),
      ('idiom', 'Idioms'),
      ('phrasal_verb', 'Phrasal'),
      ('slang', 'Slang'),
      ('upgrade', 'Upgrades'),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Instant FTS5 search (word, Sinhala, note)...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              isDense: true,
            ),
            onChanged: (v) {
              _query = v;
              _load();
            },
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: types.map((t) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(t.$2),
                  selected: _typeFilter == t.$1,
                  onSelected: (_) {
                    _typeFilter = t.$1;
                    _load();
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: _entries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final e = _entries[i];
                    return Card(
                      child: ListTile(
                        title: Text(
                          e.headword,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (e.primarySense != null)
                              Text(
                                e.primarySense!.definition,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            if (widget.settings.showSinhala &&
                                (e.sinhalaHint?.isNotEmpty ?? false))
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  e.sinhalaHint!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFF59E0B),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        trailing: Text(e.cefr ?? ''),
                        onTap: () => _openDetailSheet(e),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
