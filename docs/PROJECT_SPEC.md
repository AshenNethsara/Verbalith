# Verbalith — Project Specification & Architecture

**Status:** Discovery Locked (30/30 Decisions Finalized)  
**Target Platform:** Android (Flutter + SQLite/FTS5)  
**License / Model:** 100% Free, Ad-Free, Open-License Datasets  
**Target Audience:** Public release — B1+ (B1–C2) learners with Exam (IELTS/Academic) & Career (Workplace/IT) tracks, global-ready with optional Sinhala hints  

## 1. Executive Summary

`Verbalith` is an offline-first, deterministic Android vocabulary and practical English mastery app built with Flutter. It solves the core gap faced by intermediate-to-advanced (B1+) learners: turning passive word recognition into active, natural spoken and written fluency across IELTS, academic, workplace/IT, and everyday real-world English.

Instead of relying on cloud paywalls or unpredictable LLMs, the app combines a lean (`< 30 MB`) pre-bundled SQLite core database with on-demand downloadable content packs, dual scientific Spaced Repetition schedulers (**FSRS** default + optional **SM-2**), a **5-drill progressive learning engine**, and a **3-tier US/UK pronunciation system**.

## 2. Locked 30-Point Specification Matrix

| # | Area | Locked Decision |
| :--- | :--- | :--- |
| 1 | Audience & Release | Day-1 public release (Sri Lankan & global learners) |
| 2 | Proficiency & Tracks | B1+ (B1–C2) with IELTS, Academic, and Workplace/IT tracks |
| 3 | Skill Progression | Progressive 2-stage flow: Stage 1 Recognition -> Stage 2 Active Recall |
| 4 | Language & Hints | English-first UI & definitions + optional Sinhala hint toggle (ON/OFF) |
| 5 | Business Model | 100% Free & ad-free |
| 6 | Tech Stack | Flutter (Dart) + SQLite (`sqflite` / FTS5 full-text search) |
| 7 | Offline Strategy | Offline core + on-demand downloadable packs (GitHub Releases / CDN) |
| 8 | Backup & Sync | Local-first + optional Google Drive (`appDataFolder`) backup + manual JSON/CSV |
| 9 | Quick-Capture | User-configurable: in-app add default + optional Android `ACTION_PROCESS_TEXT` Quick-Add & Home Screen Widget |
| 10 | Base APK Budget | Ultra-lightweight (`< 30 MB`) base APK |
| 11 | Adding Words | Offline SQLite auto-fill + online open dictionary API fallback + offline "Pending Enrichment" queue |
| 12 | Organization | Custom Decks + flexible Tags + smart auto-filters (CEFR, Register, Pack, Status) |
| 13 | Personal Notes | User-configurable card detail level (Minimal / Simple Note / Structured: Example + Mnemonic + Source) |
| 14 | Bulk Import/Export | JSON (full SRS backup) + CSV/TXT bulk import & export (Anki `.apkg` deferred to v2) |
| 15 | Word Families | Independent cards per word/POS + smart duplicate check + clickable Word Family chips |
| 16 | SRS Algorithm | User-selectable **FSRS** (default) or **Classic SM-2** in Settings |
| 17 | Practice Modes | Full 5 Adaptive Drills (Flashcard, Context MCQ, Cloze, Scenario/Register Match, Listening/Dictation) |
| 18 | Study UX & Stats | User-selectable **Calm & Gentle Motivation** (default: goal ring, heatmap, grace-day streak) or **Zen Minimal Mode** |
| 19 | Daily Caps & Alerts | Customizable daily new-word cap (default 10/day) + optional single local daily reminder |
| 20 | Mastery Rules | Auto-Mastered by SRS threshold (21+ days stability + active recall passed) + 1-tap "Already Know" skip |
| 21 | Curated Packs | Pre-bundled Core B1–B2 + Essential Idioms/Phrasal Verbs; Day-1 downloadable IELTS, Academic (NAWL), Workplace/IT, Slang, C1–C2 |
| 22 | Content Curation | Cleaned open-license base + curated learner-friendly examples & usage notes for Idioms, Slang, IELTS, and IT |
| 23 | Word Card Depth | Rich Layered Card (clean top summary + expandable Collocations, Synonyms/Antonyms, Word Family, Nuance Note) |
| 24 | Audio & Accents | 3-Tier Hybrid: Online real human audio (cached) -> Offline Android Neural TTS (US/UK, 0.75x/1.0x, 0 MB) -> Optional Piper/Sherpa-ONNX HD voice pack (~18 MB) |
| 25 | AI / LLM Policy | 100% Static / Deterministic offline engine (zero LLM calls, zero API keys, zero hallucinations) |
| 26 | Practical Categories | Full Practical Suite: Vocab, Idioms, Slang, Phrasal Verbs, Collocations, Connectors, Polite/Workplace Rewrites |
| 27 | Register & Safety | Clean PG-13 Slang default + optional Mature/Edgy Slang toggle (OFF by default) + Register, Region (`US/UK/Global`), & `IELTS/Work Safe` badges |
| 28 | Real-World Dialogues | Interactive "Choose Your Reply" branching chat scenarios with tap-to-save expressions & audio |
| 29 | Natural Upgrades | Global "Textbook -> Natural" pack + optional downloadable "Sri Lankan / South Asian -> International Native" Upgrades pack |
| 30 | Release Strategy | Phased rollout: **v1.0 Core MVP** -> **v1.1 Immersion & OS Integration** -> **v2.0 Ecosystem** |

## 3. Pedagogical Architecture (English Learning Design)

### 3.1 Progressive 2-Stage Acquisition Pipeline
Every item in a learner's study queue moves through a deterministic 5-state lifecycle: `NEW` -> `LEARNING` -> `REVIEWING` -> `MASTERED` (with `KNOWN_SKIPPED` for 1-tap skipping of already-known B1+ words).

- **Stage 1 — Passive Recognition (`NEW` / early `LEARNING`):** Low-friction exposure using **Smart Flashcards** and **Context MCQ** so the learner anchors meaning, register, and pronunciation in real sentences.
- **Stage 2 — Active Production (`LEARNING` / `REVIEWING`):** Once a card passes initial stability, the drill engine automatically upgrades reviews into **Fill-in-the-Blank Cloze** (with optional first-letter hint), **Scenario/Register Match**, and **Listening/Typing Dictation**.
- **Mastery Gate:** A card reaches `MASTERED` automatically once its SRS interval/stability crosses 21+ days **and** it has passed at least one Stage 2 Active Recall drill (or immediately via manual user override).

### 3.2 Full Practical English Taxonomy
All content types share one unified study engine via `entry_type`:
- **Vocabulary (`word`):** B1–C2 general, IELTS, academic, and IT/workplace terms with word families.
- **Idioms (`idiom`):** Figurative expressions with literal-vs-actual meaning clarity and usage warnings.
- **Phrasal Verbs (`phrasal_verb`):** Separable/inseparable patterns essential for natural spoken fluency.
- **Slang (`slang`):** Tagged by region (`US`, `UK`, `Global`), register, and safety tier (`pg13` default; `mature` hidden unless explicitly enabled in Settings).
- **Collocations (`collocation`):** High-frequency word pairings (*mitigate risk*, *stark contrast*, *meet a deadline*).
- **Discourse Markers & Connectors (`connector`):** IELTS Writing/Speaking and meeting transitions (*that being said*, *on the flip side*, *nevertheless*).
- **Polite vs. Direct / Workplace Rewrites (`rewrite`):** Side-by-side tone upgrades for emails, standups, and interviews.
- **Natural Native Upgrades (`upgrade`):** Side-by-side comparisons fixing textbook stiffness (Global pack) and L1-transfer habits (optional Sri Lankan/South Asian pack, e.g., *"passed out from uni"* -> *"graduated from university"*, *"revert back"* -> *"get back to me"*).

### 3.3 Rich Layered Card Layout
To prevent cognitive overload while supporting B1+ depth:
1. **Always Visible (Top Layer):** Headword/expression, IPA transcription, US/UK audio buttons (1.0x & 0.75x), Part of Speech, CEFR badge, Register/Region/`IELTS Safe` chips, top 1–2 concise learner definitions, 1–2 natural example sentences, and optional Sinhala nuance hint (when toggled ON).
2. **Tap-to-Expand (Deep Layer):** Collocations, Synonyms & Antonyms with nuance contrast, clickable Word Family chips, Usage/Common Mistake warning, and the user's configured Personal Notes layer (Minimal / Simple Note / Structured Example + Mnemonic + Source).

## 4. Technical & Android Architecture

### 4.1 Flutter Stack & Performance Budget
- **Framework:** Flutter (Dart), Material 3 with Light/Dark themes and Calm/Zen UI toggle.
- **Local Storage:** SQLite via `sqflite` with **FTS5** virtual tables for `< 15 ms` instant prefix/full-text search across 10,000+ entries.
- **APK Size Budget (`< 30 MB`):** Flutter engine (~16–20 MB) + compressed core B1–B2 & Essential Idioms/Phrasal Verbs SQLite DB (~4–8 MB). Zero heavy ML runtimes or ad SDKs bundled in the base APK.
- **Low-End Device Resilience:** Background `Isolate` parsing for pack imports/JSON backups, paginated list rendering, and strict memory caps so 2–4 GB RAM Android devices remain smooth.

### 4.2 Dual SRS Engine (Strategy Pattern)
Implement an abstract `SrsScheduler` interface in pure Dart with two interchangeable engines selectable in Settings:
- **`FsrsScheduler` (Default):** Pure-Dart FSRS v5 algorithm storing `stability`, `difficulty`, `elapsed_days`, `scheduled_days`, `reps`, `lapses`, and `due_at`.
- **`Sm2Scheduler` (Optional):** Classic SM-2 storing `ease_factor`, `interval_days`, `reps`, and `due_at`.
- Both schedulers share unified rating actions (`Again`, `Hard`, `Good`, `Easy`) and log every review to `review_logs` for heatmaps and retention stats.

### 4.3 Word Auto-Fill & Offline Enrichment Queue
1. **Primary Lookup (0 ms, Offline):** Query local SQLite core DB + any installed packs.
2. **Online Fallback (Rare Words):** Query free, keyless open APIs in priority order: Free Dictionary API (`api.dictionaryapi.dev`) -> Wikimedia/Wiktionary REST API -> Datamuse API (synonyms/collocations).
3. **Offline Queue:** If the word is absent locally and the device is offline, save it immediately with `enrichment_status = 'PENDING'` (plus optional user note). When connectivity returns, a background/1-tap sync enriches definition, IPA, and examples without overwriting user edits.

### 4.4 3-Tier Hybrid Pronunciation Engine
1. **Tier 1 (Online + Local Cache):** Stream real human pronunciation MP3s from Wiktionary/Free Dictionary API and cache played clips in an LRU disk cache (`max 50 MB`).
2. **Tier 2 (Offline Default — 0 MB):** Android built-in Google Neural TTS via `flutter_tts` supporting `en-US` and `en-GB` voices plus `0.75x` slow playback.
3. **Tier 3 (Optional Downloadable Pack — v1.1):** Lightweight open-source **Piper / Sherpa-ONNX** neural voice packs (`~15–20 MB` per US/UK voice) downloadable via the in-app Pack Manager for devices with robotic stock TTS.

### 4.5 Pack Manager & Backup Architecture
- **Downloadable Packs:** Hosted as versioned, gzip-compressed `.json.gz` or `.sqlite.gz` bundles on GitHub Releases / Cloudflare CDN with SHA-256 integrity verification and atomic SQLite `INSERT OR REPLACE` import in a background isolate.
- **Backup & Restore:**
  - **v1.0:** Full JSON backup/restore (user cards, SRS states, decks, tags, notes, settings) + CSV/TXT bulk word import/export.
  - **v1.1:** Optional Google Drive `appDataFolder` one-tap backup & restore (zero custom backend server required).

## 5. Core SQLite Database Schema

```sql
-- Master dictionary & curated pack entries
CREATE TABLE entries (
  id TEXT PRIMARY KEY,
  headword TEXT NOT NULL,
  lemma_id TEXT,                  -- Links word family members (e.g., analyze -> analysis)
  entry_type TEXT NOT NULL,       -- word | idiom | phrasal_verb | slang | collocation | connector | rewrite | upgrade
  pos TEXT,                       -- noun | verb | adj | adv | phrase
  ipa_us TEXT,
  ipa_uk TEXT,
  cefr TEXT,                      -- B1 | B2 | C1 | C2
  register_tag TEXT,              -- formal | neutral | casual | slang
  region_tag TEXT,                -- global | us | uk | sl_sa
  ielts_work_safe INTEGER DEFAULT 1,
  is_mature INTEGER DEFAULT 0,    -- Hidden unless user enables Mature Slang toggle
  sinhala_hint TEXT,              -- Optional Sinhala meaning/nuance
  usage_note TEXT,                -- Nuance, common mistake, or "When NOT to use"
  pack_id TEXT NOT NULL,
  source_license TEXT NOT NULL    -- e.g., CC-BY-SA-4.0, CC-BY-4.0, Original
);

-- Definitions (top 1-2 learner senses per entry)
CREATE TABLE senses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  entry_id TEXT NOT NULL REFERENCES entries(id) ON DELETE CASCADE,
  definition TEXT NOT NULL,
  example_1 TEXT,
  example_2 TEXT,
  cloze_sentence TEXT,            -- Pre-formatted sentence with {{blank}} for Cloze drill
  synonyms_json TEXT,             -- JSON array of strings
  antonyms_json TEXT,
  collocations_json TEXT
);

-- Instant full-text search index
CREATE VIRTUAL TABLE entries_fts USING fts5(
  headword, sinhala_hint, content='entries', content_rowid='rowid'
);

-- User's personal word bank & SRS state
CREATE TABLE user_cards (
  id TEXT PRIMARY KEY,
  entry_id TEXT REFERENCES entries(id) ON DELETE SET NULL,
  custom_headword TEXT,           -- For user-added words not yet in local DB
  enrichment_status TEXT DEFAULT 'COMPLETE', -- COMPLETE | PENDING | MANUAL
  state TEXT NOT NULL DEFAULT 'NEW',         -- NEW | LEARNING | REVIEWING | MASTERED | KNOWN_SKIPPED
  stage INTEGER NOT NULL DEFAULT 1,          -- 1 = Recognition, 2 = Active Recall
  active_recall_passed INTEGER DEFAULT 0,
  -- FSRS / SM-2 fields
  stability REAL DEFAULT 0.0,
  difficulty REAL DEFAULT 0.0,
  ease_factor REAL DEFAULT 2.5,
  interval_days INTEGER DEFAULT 0,
  reps INTEGER DEFAULT 0,
  lapses INTEGER DEFAULT 0,
  due_at INTEGER,                 -- Epoch ms
  -- User notes (visibility controlled by Settings)
  simple_note TEXT,
  personal_example TEXT,
  mnemonic TEXT,
  source_context TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE decks (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  created_at INTEGER NOT NULL
);

CREATE TABLE card_decks (
  card_id TEXT NOT NULL REFERENCES user_cards(id) ON DELETE CASCADE,
  deck_id TEXT NOT NULL REFERENCES decks(id) ON DELETE CASCADE,
  PRIMARY KEY (card_id, deck_id)
);

CREATE TABLE card_tags (
  card_id TEXT NOT NULL REFERENCES user_cards(id) ON DELETE CASCADE,
  tag TEXT NOT NULL,
  PRIMARY KEY (card_id, tag)
);

CREATE TABLE review_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  card_id TEXT NOT NULL REFERENCES user_cards(id) ON DELETE CASCADE,
  drill_type TEXT NOT NULL,       -- flashcard | mcq | cloze | scenario | dictation
  scheduler TEXT NOT NULL,        -- fsrs | sm2
  rating INTEGER NOT NULL,        -- 1=Again, 2=Hard, 3=Good, 4=Easy
  reviewed_at INTEGER NOT NULL
);

-- Installed packs registry
CREATE TABLE installed_packs (
  pack_id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  version TEXT NOT NULL,
  entry_count INTEGER NOT NULL,
  sha256 TEXT NOT NULL,
  installed_at INTEGER NOT NULL
);

-- v1.1 Interactive branching chat scenarios
CREATE TABLE scenarios (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  category TEXT NOT NULL,         -- ielts | workplace | it | daily
  cefr TEXT,
  turns_json TEXT NOT NULL        -- Branching dialogue nodes + linked entry_ids
);
```

## 6. Open-License Dataset Sources & ETL Pipeline

All datasets used in this project must be 100% copyright-safe for public Play Store and GitHub distribution, with full attribution listed on an in-app **Credits & Open Licenses** screen.

| Dataset / Source | Role in App | License |
| :--- | :--- | :--- |
| **Kaikki.org (English Wiktionary Extract)** | Base definitions, IPA (US/UK), POS, etymology/forms, idioms, phrasal verbs, audio URLs | CC BY-SA 4.0 |
| **Open English WordNet (OEWN)** | Clean synonyms, antonyms, lemma/word-family linking | CC BY 4.0 |
| **NGSL, NAWL, & BSL** (Browne, Culligan & Phillips) | Scientifically ranked General, Academic, and Business frequency packs | CC BY-SA 4.0 |
| **Tatoeba Corpus** | Natural everyday example sentences & Cloze drill source sentences | CC BY 2.0 |
| **CMU Pronouncing Dictionary** | Fallback phonetic pronunciation mapping | BSD 2-Clause |
| **Curated Original Packs** | IELTS Band 7–9, IT/Software Engineering English, Register/Rewrite drills, Interactive Scenarios, Optional Sinhala hints, & Sri Lankan/South Asian -> Native Upgrades | Project Open License (e.g., MIT / CC BY-SA 4.0) |

### Offline Python ETL Pipeline (`/scripts/etl/`)
1. **Filter & Clean:** Parse Kaikki JSONL + OEWN + NGSL/NAWL/BSL; strip archaic/obsolete senses; retain top 1–2 modern learner definitions per POS.
2. **Enrich & Link:** Attach Tatoeba example sentences, auto-generate `cloze_sentence` blanks, compute `lemma_id` word families, and attach register/CEFR tags.
3. **Pack & Compress:** Build the base `core_b1_b2.db` (`< 8 MB`) for bundling in `assets/db/`, and emit individual `.json.gz` downloadable packs + `manifest.json` (with versions & SHA-256 hashes) for GitHub Releases.

## 7. Phased Release Roadmap

### Phase 1 — v1.0 Core MVP
- **Database & ETL:** Python ETL pipeline generating Core B1–B2 + Essential Idioms/Phrasal Verbs SQLite DB (`< 30 MB` total APK) + Day-1 downloadable packs (IELTS, Academic NAWL, Workplace/IT, Slang, C1–C2, Global & Sri Lankan Natural Upgrades).
- **Personal Word Bank:** Instant FTS5 search, offline DB auto-fill + online open API fallback + offline pending queue, Custom Decks, flexible Tags, smart filters, Word Family chips, Rich Layered Cards, optional Sinhala hint toggle, user-configurable Note Detail Level.
- **Learning Engine:** Dual SRS (**FSRS** default + **SM-2** option), Progressive 2-stage flow, **Full 5 Adaptive Drills**, 1-tap "Already Know" skip, customizable daily new-word cap, single optional local notification.
- **Audio & UX:** Tier 1 Online Human Audio (cached) + Tier 2 Offline Android Neural TTS (US/UK, 0.75x/1.0x), Calm Motivation vs. Zen Minimal Mode toggle, PG-13 default + Mature Slang toggle, JSON full backup/restore + CSV/TXT bulk import/export, Credits & Licenses screen.

### Phase 2 — v1.1 Immersion & Android Integration
- **Interactive "Choose Your Reply" Chat Scenarios** (branching real-world dialogues for IELTS, IT interviews, workplace, and daily life with tap-to-save expressions & multi-voice TTS).
- **Google Drive (`appDataFolder`) Backup & Restore.**
- **Android Text-Selection Quick-Add (`ACTION_PROCESS_TEXT`)** to capture words from Chrome, PDFs, or WhatsApp in one tap.
- **Home Screen Widget** (Word/Idiom of the Day + Due Review Counter).
- **Optional Piper / Sherpa-ONNX HD Offline Neural Voice Packs** (`~18 MB` US/UK downloads).

### Phase 3 — v2.0 Ecosystem
- Anki `.apkg` import/export support.
- Community-contributed custom pack format & validator CLI.
- Optional web/desktop companion using the shared Flutter codebase.

## 8. Recommended GitHub Repository Structure

```text
verbalith/
├── README.md
├── LICENSE
├── docs/
│   ├── PROJECT_SPEC.md
│   ├── DATASET_LICENSES.md
│   └── PACK_FORMAT.md
├── scripts/
│   └── etl/
│       ├── fetch_sources.py
│       ├── build_core_db.py
│       ├── build_packs.py
│       └── generate_manifest.py
├── packs/                      # Curated original JSON sources (IELTS, IT, Upgrades, Scenarios)
└── app/                        # Flutter Android application
    ├── pubspec.yaml
    ├── android/
    ├── assets/
    │   └── db/core_vocab.db
    ├── lib/
    │   ├── core/               # Theme, settings, constants, audio engine
    │   ├── data/               # SQLite/FTS5 DAOs, API fallback, pack downloader, backup
    │   ├── domain/             # FSRS & SM-2 schedulers, drill progression engine
    │   └── features/           # Word Bank, Study Drills, Packs, Scenarios, Stats, Settings
    └── test/                   # Unit tests for FSRS/SM-2, drill state machine, FTS5 search
```
