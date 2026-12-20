import 'package:flutter/material.dart';

import '../../core/audio_service.dart';
import '../../core/settings_store.dart';
import '../../domain/models.dart';
import '../../domain/srs_scheduler.dart';

class StudyScreen extends StatefulWidget {
  final List<VocabEntry> entries;
  final AppSettings settings;
  final AudioService audio;
  final SrsScheduler scheduler;
  final void Function(VocabEntry entry, ReviewRating rating, DrillType drill) onReviewed;

  const StudyScreen({
    super.key,
    required this.entries,
    required this.settings,
    required this.audio,
    required this.scheduler,
    required this.onReviewed,
  });

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  DrillType _activeDrill = DrillType.flashcard;
  int _index = 0;
  bool _flipped = false;
  int _reviewsToday = 0;
  final TextEditingController _inputCtrl = TextEditingController();
  String? _feedback;

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _advance() {
    setState(() {
      _index += 1;
      _flipped = false;
      _feedback = null;
      _inputCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final queue = widget.entries
        .where((e) => widget.settings.matureSlang || !e.isMature)
        .toList();

    if (queue.isEmpty) {
      return const Center(child: Text('No cards available in current filter.'));
    }

    final entry = queue[_index % queue.length];
    final sense = entry.primarySense;
    final card = UserCard(id: 'card_${entry.id}', entryId: entry.id);
    final ipa = widget.settings.accent == 'en-US'
        ? (entry.ipaUs ?? '')
        : (entry.ipaUk ?? '');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        if (!widget.settings.zenMode) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DAILY GOAL · ${widget.scheduler.id.toUpperCase()}',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        '$_reviewsToday / ${widget.settings.dailyCap}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (_reviewsToday / widget.settings.dailyCap).clamp(0.0, 1.0),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // 5 Adaptive Drill Pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: DrillType.values.map((drill) {
              final selected = _activeDrill == drill;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(drill.name.toUpperCase()),
                  selected: selected,
                  onSelected: (_) => setState(() {
                    _activeDrill = drill;
                    _flipped = false;
                    _feedback = null;
                    _inputCtrl.clear();
                  }),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),

        // Active Drill Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Chip(
                      label: Text(entry.entryType.replaceAll('_', ' ').toUpperCase()),
                      visualDensity: VisualDensity.compact,
                    ),
                    if (entry.cefr != null)
                      Chip(label: Text(entry.cefr!), visualDensity: VisualDensity.compact),
                    Chip(
                      label: Text(entry.ieltsWorkSafe ? 'IELTS / Work Safe' : 'Casual Only'),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (_activeDrill == DrillType.cloze && sense?.clozeSentence != null) ...[
                  Text(
                    sense!.clozeSentence!.replaceAll('{{blank}}', '_______'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(sense.definition, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _inputCtrl,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Type the missing expression...',
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: () {
                      final ok = _inputCtrl.text.trim().toLowerCase() ==
                          entry.headword.toLowerCase();
                      setState(() {
                        _feedback = ok
                            ? 'Exact Active Recall match!'
                            : 'Target: ${entry.headword}';
                        _reviewsToday += 1;
                      });
                      widget.onReviewed(
                        entry,
                        ok ? ReviewRating.good : ReviewRating.hard,
                        DrillType.cloze,
                      );
                    },
                    child: const Text('Check Cloze Answer'),
                  ),
                  if (_feedback != null) ...[
                    const SizedBox(height: 10),
                    Text(_feedback!, style: const TextStyle(fontWeight: FontWeight.bold)),
                    TextButton(onPressed: _advance, child: const Text('Next Card')),
                  ],
                ] else ...[
                  Text(
                    entry.headword,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$ipa · ${entry.pos ?? ''}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => widget.audio.speak(
                          entry.headword,
                          accent: widget.settings.accent,
                          slow: false,
                        ),
                        icon: const Icon(Icons.volume_up, size: 18),
                        label: const Text('1.0x'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => widget.audio.speak(
                          entry.headword,
                          accent: widget.settings.accent,
                          slow: true,
                        ),
                        icon: const Icon(Icons.speed, size: 18),
                        label: const Text('0.75x'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (!_flipped)
                    FilledButton(
                      onPressed: () => setState(() => _flipped = true),
                      child: const Text('Show Meaning & Nuance'),
                    )
                  else ...[
                    if (sense != null) Text(sense.definition),
                    if (widget.settings.showSinhala &&
                        (entry.sinhalaHint?.isNotEmpty ?? false)) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0x1AF59E0B),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(entry.sinhalaHint!),
                      ),
                    ],
                    if (sense?.example1 != null) ...[
                      const SizedBox(height: 10),
                      Text('“${sense!.example1!}”',
                          style: const TextStyle(fontStyle: FontStyle.italic)),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: ReviewRating.values.map((r) {
                        final label = widget.scheduler.previewIntervalLabel(card, r);
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: OutlinedButton(
                              onPressed: () {
                                widget.onReviewed(entry, r, _activeDrill);
                                setState(() => _reviewsToday += 1);
                                _advance();
                              },
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(r.name[0].toUpperCase() + r.name.substring(1),
                                      style: const TextStyle(fontSize: 11)),
                                  Text(label, style: const TextStyle(fontSize: 10)),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
