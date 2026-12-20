import 'package:flutter/material.dart';

import '../../core/settings_store.dart';
import '../../data/database_helper.dart';

class SettingsScreen extends StatelessWidget {
  final AppSettings settings;
  final ValueChanged<AppSettings> onChanged;

  const SettingsScreen({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Card(
          child: Column(
            children: [
              ListTile(
                title: const Text('SRS Algorithm'),
                subtitle: const Text('FSRS (default) or Classic SM-2'),
                trailing: SegmentedButton<SrsMode>(
                  segments: const [
                    ButtonSegment(value: SrsMode.fsrs, label: Text('FSRS')),
                    ButtonSegment(value: SrsMode.sm2, label: Text('SM-2')),
                  ],
                  selected: {settings.srsMode},
                  onSelectionChanged: (s) =>
                      onChanged(settings.copyWith(srsMode: s.first)),
                ),
              ),
              ListTile(
                title: Text('Daily New-Word Cap (${settings.dailyCap}/day)'),
                subtitle: Slider(
                  value: settings.dailyCap.toDouble(),
                  min: 5,
                  max: 30,
                  divisions: 5,
                  onChanged: (v) =>
                      onChanged(settings.copyWith(dailyCap: v.round())),
                ),
              ),
              ListTile(
                title: const Text('Card Note Detail Level'),
                trailing: DropdownButton<NoteLevel>(
                  value: settings.noteLevel,
                  items: NoteLevel.values
                      .map((n) => DropdownMenuItem(value: n, child: Text(n.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) onChanged(settings.copyWith(noteLevel: v));
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Obsidian Dark Theme'),
                value: settings.darkMode,
                onChanged: (v) => onChanged(settings.copyWith(darkMode: v)),
              ),
              SwitchListTile(
                title: const Text('Zen Minimal Mode'),
                subtitle: const Text('Hide streaks & goal bar for pure focus'),
                value: settings.zenMode,
                onChanged: (v) => onChanged(settings.copyWith(zenMode: v)),
              ),
              SwitchListTile(
                title: const Text('Sinhala Nuance Hints (සිංහල)'),
                value: settings.showSinhala,
                onChanged: (v) => onChanged(settings.copyWith(showSinhala: v)),
              ),
              SwitchListTile(
                title: const Text('Default 0.75x Slow Audio'),
                value: settings.slowAudio,
                onChanged: (v) => onChanged(settings.copyWith(slowAudio: v)),
              ),
              SwitchListTile(
                title: const Text('Include Mature / Edgy Slang'),
                subtitle: const Text('OFF by default (PG-13 student-safe)'),
                value: settings.matureSlang,
                onChanged: (v) => onChanged(settings.copyWith(matureSlang: v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.download_outlined),
                title: const Text('Export JSON Full Backup'),
                onTap: () async {
                  final json = await DatabaseHelper.instance.exportJsonBackup();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Backup JSON generated (${json.length} bytes)')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.verified_user_outlined),
                title: const Text('Credits & Open Dataset Licenses'),
                subtitle: const Text('Wiktionary/Kaikki, OEWN, NGSL/NAWL/BSL, Tatoeba, CMUdict'),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'Verbalith',
                    applicationVersion: '1.0.0',
                    applicationLegalese:
                        '100% Free & Ad-Free. Code: MIT. Datasets: CC BY-SA 4.0 / CC BY 4.0 / CC BY 2.0 / BSD.',
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
