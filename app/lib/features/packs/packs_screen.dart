import 'package:flutter/material.dart';

class PacksScreen extends StatelessWidget {
  const PacksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final downloadablePacks = const [
      (
        'IELTS Band 7–9 & Workplace/IT',
        'Academic connectors, high-scoring collocations, and diplomatic code-review rewrites.',
        'ielts_it_pack.json.gz',
      ),
      (
        'Sri Lankan / South Asian -> Native Upgrades',
        'Side-by-side upgrades fixing common L1-transfer habits for IELTS and global teams.',
        'sl_native_upgrades.json.gz',
      ),
      (
        'Academic Word List (NAWL) & C1–C2',
        'Open-license New Academic Word List curated for university & research fluency.',
        'nawl_c1_c2.json.gz',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BUNDLED OFFLINE CORE (< 30 MB APK)',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFF59E0B),
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Core B1–B2 Vocabulary + Essential Idioms & Phrasal Verbs are pre-bundled in SQLite FTS5. Download specialty packs on demand via GitHub Releases with SHA-256 verification.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...downloadablePacks.map(
          (p) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                title: Text(p.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(p.$2),
                trailing: FilledButton.tonal(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ready to fetch ${p.$3} from Releases manifest')),
                    );
                  },
                  child: const Text('Install'),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
