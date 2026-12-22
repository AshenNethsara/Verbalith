import 'package:flutter/material.dart';
import '../../core/audio_service.dart';
import '../../core/settings_store.dart';
import '../../core/theme.dart';
import '../../domain/vault_word.dart';

class HomeScreen extends StatefulWidget {
  final List<VaultWord> words;
  final List<int> heatmap14;
  final SettingsStore settings;
  final AudioService audio;
  final VoidCallback onAddWord;
  final Future<void> Function() onSeedSamples;
  final void Function(PracticeMode mode, {String scope}) onLaunchPractice;

  const HomeScreen({
    super.key,
    required this.words,
    required this.heatmap14,
    required this.settings,
    required this.audio,
    required this.onAddWord,
    required this.onSeedSamples,
    required this.onLaunchPractice,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _spotlightIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface =
        isDark ? VerbalithColors.surfaceDark : VerbalithColors.surfaceLight;
    final border =
        isDark ? VerbalithColors.borderDark : VerbalithColors.borderLight;
    final muted = isDark ? Colors.white60 : Colors.black54;

    // FIRST OPEN / EMPTY STATE: Single calm welcome card, zero clutter
    if (widget.words.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 96),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: VerbalithColors.indigo.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: VerbalithColors.indigo,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Your vocabulary vault is ready.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add only the words you want to remember. Review them anytime with calm FSRS-5 spaced repetition.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13.5, height: 1.45, color: muted),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: widget.onAddWord,
                    style: FilledButton.styleFrom(
                      backgroundColor: VerbalithColors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text(
                      'Add your first word',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: widget.onSeedSamples,
                  child: Text(
                    'Try 3 sample words',
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // POPULATED HOME: Clean 3-card calm stack (no Daily Goal card, no Quick Capture card)
    final total = widget.words.length;
    final mastered =
        widget.words.where((w) => w.status == WordStatus.mastered).length;
    final gentleDue = Fsrs5Engine.buildGentleQueue(
      widget.words,
      scope: 'due',
      sessionCap: widget.settings.sessionCap,
    );
    final dueCount = gentleDue.length;
    final spot = widget.words[_spotlightIndex % total];
    final weakWords = widget.words
        .where((w) => w.isLeech || w.lapses > 0)
        .take(4)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        // 1. Hero Today Card (Single clear CTA, Gentle Catch-Up session count)
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TODAY',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                  color: muted,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                dueCount > 0
                    ? '$dueCount ${dueCount == 1 ? 'word' : 'words'} to review'
                    : 'All caught up',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$total in your vault · $mastered mastered',
                style: TextStyle(fontSize: 12.5, color: muted),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => widget.onLaunchPractice(
                    PracticeMode.flashcard,
                    scope: 'due',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: VerbalithColors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Start Practice',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded, size: 17),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Editorial Word Spotlight Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'From Your Vault',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: muted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: VerbalithColors.indigo.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      spot.pos,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: VerbalithColors.indigo,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Listen',
                    onPressed: () => widget.audio.speak(
                      spot.word,
                      accent: widget.settings.accent,
                    ),
                    icon: const Icon(Icons.volume_up_rounded, size: 19),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    tooltip: 'Next word',
                    onPressed: () => setState(() => _spotlightIndex += 1),
                    icon: const Icon(Icons.shuffle_rounded, size: 19),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: 10,
                children: [
                  Text(
                    spot.word,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  if (spot.ipa.isNotEmpty)
                    Text(
                      spot.ipa,
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: 'monospace',
                        color: muted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                spot.meaning,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: isDark ? Colors.white.withOpacity(0.86) : Colors.black87,
                ),
              ),
              if (spot.example.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '"${spot.example}"',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    color: muted,
                  ),
                ),
              ],
              if (widget.settings.showSinhala &&
                  spot.sinhalaHint.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  spot.sinhalaHint,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: VerbalithColors.indigo,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3. Subtle 14-Day Rhythm & Needs Attention (Leech) Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Last 14 days',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final count in widget.heatmap14)
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: count == 0
                                ? (isDark
                                    ? Colors.white.withOpacity(0.06)
                                    : Colors.black.withOpacity(0.07))
                                : count <= 3
                                    ? VerbalithColors.emerald.withOpacity(0.45)
                                    : VerbalithColors.emerald,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (weakWords.isNotEmpty) ...[
                const SizedBox(height: 14),
                Divider(height: 1, color: border),
                const SizedBox(height: 12),
                const Text(
                  'Needs attention',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: VerbalithColors.rose,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: weakWords.map((w) {
                    return ActionChip(
                      onPressed: () => widget.onLaunchPractice(
                        PracticeMode.flashcard,
                        scope: 'weak',
                      ),
                      backgroundColor: VerbalithColors.rose.withOpacity(0.12),
                      side: BorderSide.none,
                      label: Text(
                        w.isLeech ? '${w.word} · leech' : w.word,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: VerbalithColors.rose,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
