# Verbalith

**Offline-first, deterministic Android vocabulary & practical English mastery app built with Flutter and SQLite/FTS5.**

`Verbalith` is designed for **B1+ (B1–C2)** learners who already know basic English grammar and want to bridge the gap from passive recognition to active, natural fluency across **IELTS**, **Academic**, **Workplace/IT**, and **real-world spoken English**.

- **100% Free & Ad-Free** — No subscriptions, no paywalls, no ad SDK bloat.
- **Offline-First (`< 30 MB` base APK)** — Pre-bundled SQLite/FTS5 core + on-demand downloadable packs verified by SHA-256.
- **Deterministic & Verified** — Zero LLM hallucinations, zero API keys required; built on open-license linguistic datasets and curated practical English packs.
- **Progressive 2-Stage Learning** — Stage 1 Passive Recognition -> Stage 2 Active Production across **5 adaptive drills** (Flashcard, Context MCQ, Cloze, Scenario/Register Match, Listening/Dictation).
- **Dual Scientific SRS** — Pure-Dart **FSRS** (default) + optional **Classic SM-2** scheduler.
- **Practical English Suite** — Vocabulary, Idioms, Phrasal Verbs, Slang (PG-13 default + optional Mature toggle), Collocations, Discourse Markers, Polite/Workplace Rewrites, and Natural Native Upgrades (Global + optional Sri Lankan/South Asian pack).
- **English-First + Optional Sinhala Hints** — Clean English immersion with an on-demand Sinhala nuance toggle.
- **3-Tier Hybrid Audio** — Online real human pronunciation (cached) -> Offline Android Neural TTS (`en-US` / `en-GB`, `0.75x` / `1.0x`) -> Optional Piper/Sherpa-ONNX HD offline voice pack (v1.1).

## Repository Structure

```text
Verbalith/
├── README.md
├── LICENSE
├── docs/
│   ├── PROJECT_SPEC.md         # Locked 30-point product & engineering specification
│   ├── DATASET_LICENSES.md     # Open-license compliance & attribution registry
│   └── PACK_FORMAT.md          # Downloadable .json.gz pack & manifest.json spec
├── packs/                      # Curated open-source JSON seed & specialty packs
│   ├── core_b1_b2_seed.json
│   ├── essential_idioms_phrasal.json
│   ├── ielts_it_pack.json
│   └── sl_native_upgrades.json
├── scripts/
│   └── etl/
│       ├── schema.sql          # Production SQLite + FTS5 schema
│       ├── fetch_open_datasets.py
│       ├── build_db.py         # Builds core_vocab.db (SQLite + FTS5)
│       ├── build_packs.py      # Builds compressed .json.gz packs + manifest.json
│       └── test_etl.py         # Automated DB, FTS5, & SHA-256 verification tests
└── app/                        # Flutter Android application (next milestone)
```

## Quick Start (Dataset ETL Pipeline)

Requires Python 3.10+ (standard library only — zero pip dependencies required for core builds).

```bash
# 1. Build the pre-bundled SQLite + FTS5 core database
python3 scripts/etl/build_db.py

# 2. Build compressed downloadable packs (.json.gz) + SHA-256 manifest.json
python3 scripts/etl/build_packs.py

# 3. Run automated ETL & database integrity tests
python3 scripts/etl/test_etl.py
```

## Phased Roadmap

- **v1.0 Core MVP:** Personal Word Bank (auto-fill, decks, tags, word families, rich layered cards, optional Sinhala hints), FSRS/SM-2 + 5 Adaptive Drills, Core Offline Pack (`< 30 MB`) + Pack Downloader, Human+TTS Audio, JSON/CSV Backup, Calm/Zen UI.
- **v1.1 Immersion & Android Integration:** Interactive "Choose Your Reply" branching chat scenarios, Google Drive `appDataFolder` backup, Android `ACTION_PROCESS_TEXT` Quick-Add, Home Screen Widget, and optional Piper/Sherpa-ONNX HD offline neural voices.
- **v2.0 Ecosystem:** Anki `.apkg` import/export and community pack validator CLI.

## Documentation & Licenses

- Full Specification: [`docs/PROJECT_SPEC.md`](docs/PROJECT_SPEC.md)
- Dataset Licenses & Attribution: [`docs/DATASET_LICENSES.md`](docs/DATASET_LICENSES.md)
- Pack & Manifest Format: [`docs/PACK_FORMAT.md`](docs/PACK_FORMAT.md)
- Code License: [MIT](LICENSE)
