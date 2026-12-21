import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/audio_service.dart';
import '../../core/settings_store.dart';
import '../../core/theme.dart';
import '../../domain/vault_word.dart';

class BentoHomeScreen extends StatefulWidget {
  final List<VaultWord> words;
  final int todayReviews;
  final List<int> heatmap14;
  final SettingsStore settings;
  final AudioService audio;
  final VoidCallback onAddWord;
  final void Function(PracticeMode mode, {String scope}) onLaunchPractice;
  final void Function({String? status, String? tag}) onOpenVaultFilter;
  final String Function() onExportJson;
  final String Function() onExportCsv;
  final Future<int> Function(String rawJson) onImportJson;

  const BentoHomeScreen({
    super.key,
    required this.words,
    required this.todayReviews,
    required this.heatmap14,
    required this.settings,
    required this.audio,
    required this.onAddWord,
    required this.onLaunchPractice,
    required this.onOpenVaultFilter,
    required this.onExportJson,
    required this.onExportCsv,
    required this.onImportJson,
  });

  @override
  State<BentoHomeScreen> createState() => _BentoHomeScreenState();
}

class _BentoHomeScreenState extends State<BentoHomeScreen> {
  int _spotlightIdx = 0;

  void _showBackupDialog({required bool isCsv}) {
    final content = isCsv ? widget.onExportCsv() : widget.onExportJson();
    final title = isCsv ? 'CSV Export' : 'JSON Vault Backup';
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              content,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: content));
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$title copied to clipboard')),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  void _showImportDialog() {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import JSON Backup'),
        content: TextField(
          controller: ctrl,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: 'Paste your exported Verbalith JSON array here...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                final count = await widget.onImportJson(ctrl.text.trim());
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Imported $count words into vault')),
                );
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invalid JSON backup format')),
                );
              }
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? Colors.white60 : Colors.black54;
    final cardBorder =
        isDark ? VerbalithColors.borderDark : VerbalithColors.borderLight;
    final cardBg =
        isDark ? VerbalithColors.surfaceDark : VerbalithColors.surfaceLight;

    final total = widget.words.length;
    final mastered =
        widget.words.where((w) => w.status == WordStatus.mastered).length;
    final learning =
        widget.words.where((w) => w.status == WordStatus.learning).length;
    final fresh =
        widget.words.where((w) => w.status == WordStatus.newWord).length;
    final dueCount = learning + fresh;
    final starredCount = widget.words.where((w) => w.starred).length;

    final weakWords = widget.words
        .where((w) => w.lapses > 0 || w.status == WordStatus.learning)
        .toList()
      ..sort((a, b) => b.lapses.compareTo(a.lapses));

    final tagCounts = <String, int>{};
    for (final w in widget.words) {
      for (final t in w.tags) {
        if (t.trim().isNotEmpty) {
          tagCounts[t.trim()] = (tagCounts[t.trim()] ?? 0) + 1;
        }
      }
    }
    final sortedTags = tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final VaultWord? spotlight =
        total == 0 ? null : widget.words[_spotlightIdx % total];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Text(
          'PERSONAL VOCABULARY STUDIO',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.4,
            color: muted,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Your words. Deep mastery.',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5),
        ),
        const SizedBox(height: 16),

        // Tile 1: Hero 5-Mode Practice Launcher
        _BentoTile(
          bg: cardBg,
          border: cardBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded,
                      size: 14, color: VerbalithColors.indigo),
                  SizedBox(width: 6),
                  Text(
                    'Spaced Repetition Studio',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: VerbalithColors.indigo,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                total == 0
                    ? 'Vault is empty'
                    : dueCount > 0
                        ? '$dueCount ${dueCount == 1 ? 'word' : 'words'} to review'
                        : 'All words mastered',
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5),
              ),
              const SizedBox(height: 4),
              Text(
                '5 active recall drills built purely from the words you save.',
                style: TextStyle(fontSize: 13, color: muted),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () =>
                        widget.onLaunchPractice(PracticeMode.flashcard),
                    style: FilledButton.styleFrom(
                      backgroundColor: VerbalithColors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 16),
                    label: const Text('Flashcard',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                  for (final mode in const [
                    PracticeMode.cloze,
                    PracticeMode.reverse,
                    PracticeMode.listen,
                    PracticeMode.sentence,
                  ])
                    ActionChip(
                      onPressed: () => widget.onLaunchPractice(mode),
                      label: Text(mode.label,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                      backgroundColor: isDark
                          ? Colors.white.withOpacity(0.06)
                          : Colors.black.withOpacity(0.05),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Row 2: Daily Goal Ring + Quick Capture Bento Pair
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _BentoTile(
                bg: cardBg,
                border: cardBorder,
                minHeight: 196,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Daily Goal',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: muted)),
                        Text('$total words',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: muted)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: 84,
                      height: 84,
                      child: CustomPaint(
                        painter: _GoalRingPainter(
                          progress: (widget.todayReviews /
                                  math.max(1, widget.settings.dailyGoal))
                              .clamp(0.0, 1.0),
                          trackColor: isDark
                              ? Colors.white.withOpacity(0.08)
                              : Colors.black.withOpacity(0.08),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${widget.todayReviews}/${widget.settings.dailyGoal}',
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                              Text('today',
                                  style: TextStyle(fontSize: 10, color: muted)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: SizedBox(
                        height: 5,
                        child: Row(
                          children: [
                            Expanded(
                              flex: math.max(total == 0 ? 1 : 0, mastered),
                              child: Container(color: VerbalithColors.emerald),
                            ),
                            Expanded(
                              flex: learning,
                              child: Container(color: VerbalithColors.amber),
                            ),
                            Expanded(
                              flex: fresh,
                              child: Container(color: VerbalithColors.sky),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('M:$mastered',
                            style: TextStyle(fontSize: 10, color: muted)),
                        Text('L:$learning',
                            style: TextStyle(fontSize: 10, color: muted)),
                        Text('N:$fresh',
                            style: TextStyle(fontSize: 10, color: muted)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: widget.onAddWord,
                borderRadius: BorderRadius.circular(24),
                child: _BentoTile(
                  bg: isDark
                      ? VerbalithColors.elevatedDark
                      : const Color(0xFF18181B),
                  border: isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.transparent,
                  minHeight: 196,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.add_rounded,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(height: 24),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quick Capture',
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.white60,
                                fontWeight: FontWeight.w500),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Add a new word',
                            style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Colors.white),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Manual or 1-tap online auto-fill.',
                            style:
                                TextStyle(fontSize: 11, color: Colors.white60),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Tile 4: Vault Spotlight
        _BentoTile(
          bg: cardBg,
          border: cardBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text('Vault Spotlight',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: muted)),
                      if (spotlight != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: VerbalithColors.indigo.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            spotlight.pos,
                            style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: VerbalithColors.indigo),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (spotlight != null)
                    Row(
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => widget.audio.speak(
                            spotlight.word,
                            accent: widget.settings.accent,
                          ),
                          icon: const Icon(Icons.volume_up_rounded, size: 18),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () =>
                              setState(() => _spotlightIdx = (_spotlightIdx + 1) % total),
                          icon: const Icon(Icons.shuffle_rounded, size: 18),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (spotlight == null)
                Text(
                  'Your vault is empty. Tap "+ Add" to capture your first word.',
                  style: TextStyle(fontSize: 13, color: muted),
                )
              else ...[
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 8,
                  children: [
                    Text(
                      spotlight.word,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w700),
                    ),
                    if (spotlight.ipa.isNotEmpty)
                      Text(
                        spotlight.ipa,
                        style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'monospace',
                            color: muted),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(spotlight.meaning, style: const TextStyle(fontSize: 14)),
                if (spotlight.collocations.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: spotlight.collocations
                        .take(3)
                        .map(
                          (c) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withOpacity(0.06)
                                  : Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(c,
                                style: const TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.w500)),
                          ),
                        )
                        .toList(),
                  ),
                ],
                if (spotlight.example.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    '"${spotlight.example}"',
                    style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: muted),
                  ),
                ],
                if (widget.settings.showSinhala &&
                    spotlight.sinhalaHint.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'සිංහල: ${spotlight.sinhalaHint}',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: VerbalithColors.indigo),
                  ),
                ],
                if (spotlight.wordFamily.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Family: ${spotlight.wordFamily.join(' · ')}',
                    style: TextStyle(fontSize: 11, color: muted),
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Tile 5: 14-Day Activity Heatmap
        _BentoTile(
          bg: cardBg,
          border: cardBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('14-Day Practice Rhythm',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: muted)),
                  const Text('Consistency',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: VerbalithColors.emerald)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final count in widget.heatmap14)
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: count == 0
                                ? (isDark
                                    ? Colors.white.withOpacity(0.06)
                                    : Colors.black.withOpacity(0.07))
                                : count <= 3
                                    ? VerbalithColors.emerald.withOpacity(0.35)
                                    : count <= 6
                                        ? VerbalithColors.emerald
                                            .withOpacity(0.68)
                                        : VerbalithColors.emerald,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Tile 6: Needs Attention
        _BentoTile(
          bg: cardBg,
          border: cardBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: VerbalithColors.rose,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('Needs Attention',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: muted)),
                    ],
                  ),
                  TextButton(
                    onPressed: () => widget.onLaunchPractice(
                      PracticeMode.flashcard,
                      scope: 'weak',
                    ),
                    child: const Text('Drill weak words',
                        style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              if (weakWords.isEmpty)
                Text('No weak words right now — strong retention.',
                    style: TextStyle(fontSize: 12, color: muted))
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: weakWords.take(5).map((w) {
                    return ActionChip(
                      onPressed: () {
                        final idx = widget.words.indexWhere((x) => x.id == w.id);
                        if (idx >= 0) setState(() => _spotlightIdx = idx);
                      },
                      label: Text(
                        w.lapses > 0 ? '${w.word} · ${w.lapses}x' : w.word,
                        style: const TextStyle(
                          fontSize: 12,
                          color: VerbalithColors.rose,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      backgroundColor: VerbalithColors.rose.withOpacity(0.12),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Tile 7: Tags + Backup Strip
        _BentoTile(
          bg: cardBg,
          border: cardBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR TAGS & BACKUP',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                    color: muted),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    onPressed: () => widget.onOpenVaultFilter(status: 'starred'),
                    label: Text('★ Starred ($starredCount)',
                        style: const TextStyle(
                            fontSize: 12,
                            color: VerbalithColors.amber,
                            fontWeight: FontWeight.w600)),
                    backgroundColor: VerbalithColors.amber.withOpacity(0.12),
                    side: BorderSide.none,
                  ),
                  for (final entry in sortedTags.take(6))
                    ActionChip(
                      onPressed: () => widget.onOpenVaultFilter(tag: entry.key),
                      label: Text('#${entry.key} (${entry.value})',
                          style: const TextStyle(fontSize: 12)),
                      backgroundColor: isDark
                          ? Colors.white.withOpacity(0.06)
                          : Colors.black.withOpacity(0.05),
                      side: BorderSide.none,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _showBackupDialog(isCsv: false),
                    icon: const Icon(Icons.download_rounded, size: 15),
                    label: const Text('JSON Backup',
                        style: TextStyle(fontSize: 12)),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _showBackupDialog(isCsv: true),
                    icon: const Icon(Icons.table_chart_outlined, size: 15),
                    label: const Text('CSV', style: TextStyle(fontSize: 12)),
                  ),
                  OutlinedButton.icon(
                    onPressed: _showImportDialog,
                    icon: const Icon(Icons.upload_rounded, size: 15),
                    label:
                        const Text('Import', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BentoTile extends StatelessWidget {
  final Color bg;
  final Color border;
  final Widget child;
  final double? minHeight;

  const _BentoTile({
    required this.bg,
    required this.border,
    required this.child,
    this.minHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: minHeight != null ? BoxConstraints(minHeight: minHeight!) : null,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border, width: 1),
      ),
      child: child,
    );
  }
}

class _GoalRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  _GoalRingPainter({required this.progress, required this.trackColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 8) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5;

    final progPaint = Paint()
      ..color = VerbalithColors.emerald
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GoalRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.trackColor != trackColor;
}
