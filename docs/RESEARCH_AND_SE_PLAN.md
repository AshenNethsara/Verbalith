# Verbalith v3.0.0 — Market Research, SLA Pain Points & Software Engineering Plan

**Date:** December 2026  
**Target Platform:** Android (Flutter + SQLite, Split `arm64-v8a` / `armeabi-v7a` APKs)  
**Product Positioning:** Calm, offline-first, zero-bloat **Personal Vocabulary Vault** powered by **FSRS-5** spaced repetition (personal words only — zero exam/IELTS clutter, zero gamification burnout).

---

## 1. Competitive Landscape: Top Paid & Freemium Vocabulary Apps (Dec 2026)

| App | Platforms | Free Tier Limit | Monthly (USD) | Annual (USD) | Lifetime (USD) | Core Positioning | SRS Engine |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Readwise** | Android, iOS, Web | 30-day trial only | $12.99 (Full) / $6.99 (Lite) | $119.88 Full / $67.08 Lite | None | Highlight/reading vault | Proprietary Daily Review |
| **WordUp Pro** | Android, iOS, Web | Ads & feature gates | ~$4.99–$10.00 | ~$49.00 | ~$149.99 | 25k Knowledge Map + custom list | Proprietary SRS |
| **Vocabulary.com** | Android, iOS, Web | 10 VocabTrainer Qs/day | $12.99 | $59.99 | None | Pre-built lists + dictionary | Proprietary adaptive |
| **Anki (AnkiDroid/Mobile)** | Android, iOS, Desktop, Web | 100% free (Android/Desktop/Web) | $0 | $0 | $24.99 (iOS only) | Personal flashcard vault | **FSRS** + legacy SM-2 |
| **Quizlet Plus** | Android, iOS, Web | Ads, metered Learn/Test, no offline | $7.99 | $35.99 | None | Community + user sets | Proprietary adaptive |
| **LingQ** | Android, iOS, Web | 20 saved LingQs total | $14.99 / $29.99 | $119.99 / $269.99 | None | Reading input + word status | Status 1–4 + basic SRS |
| **LookUp+** | **Apple-only (No Android)** | Basic dictionary | $2.99 | $29.99 | $59.99 | Editorial dictionary + vault | Proprietary SRS |
| **ReWord** | Android, iOS | Ads + daily new-word cap | $2.99 | $15.99 | Offered | Pre-built decks + own words | Proprietary interval SRS |
| **Mochi** | Android, iOS, Web, Desktop | Unlimited offline local | $6.00 | $60.00 | None | Markdown note-cards | Simple multiplier + optional FSRS |
| **Memrise Pro** | Android, iOS, Web | Limited official lessons | $24.99 | $61.99 | $329.99 list | Official scenario courses | Proprietary smart review |

### Key Strategic Whitespace
1. **No true "LookUp for Android":** The calmest editorial personal word vault (LookUp) is Apple-only. Android users are forced to choose between intimidating AnkiDroid, ad/paywall-heavy ReWord, or noisy gamified apps (WordUp, Quizlet, Memrise).
2. **Capture-Friction Gap:** Users pay $49–$120/yr primarily to avoid typing definitions, IPA, and examples manually. 1-tap `dictionaryapi.dev` auto-fill with offline fallback eliminates this friction at $0 cost.
3. **Zero-Bloat FSRS:** Combining state-of-the-art **FSRS-5** scheduling with a calm, distraction-free dark OLED Material 3 interface directly bridges the gap between AnkiDroid's power and modern mobile craft.

---

## 2. Empirical Pain Points in English Vocabulary Development

| Pain Point | Empirical / Practitioner Evidence | Verbalith v3.0.0 Countermeasure |
| :--- | :--- | :--- |
| **Passive vs. Active Production Gap** | Receptive vocabulary (~87.2%) outpaces controlled productive vocabulary (~45.1%) nearly 2:1 (Karakoç & Köse, 2017); testing yields 61% vs 40% 1-week retention (Roediger & Karpicke, 2006). | **5 Active Recall Modes**: Flashcard, Context Cloze, Reverse Recall, Listen & Spell, and **Use in a Sentence** (Laufer & Hulstijn Evaluation = 2). |
| **Isolated Word-List Trap** | Nation's learning burden framework shows knowing a word requires context, collocations, morphology, and spoken form. | Core card captures Meaning + Example + IPA + UK/US Audio, with collapsible depth for Synonyms, Antonyms, Collocations, Word Family, Sinhala Hint, and Personal Note. |
| **Review Avalanche / Overdue Guilt** | Missing 3–7 days creates 150–300+ due cards ("Anki death spiral"), causing resets and abandonment. | **Gentle Catch-Up Queue**: sorts due cards by ascending FSRS-5 Retrievability $R(t,S)$ and caps daily sessions cleanly (configurable 10–40) with zero streak punishment. |
| **Leech Words & Ease Hell** | Legacy SM-2 pins hard cards at `EF = 1.3`, causing endless grinding; Anki flags leeches at 8 lapses (3–4 for recovery). | **FSRS-5 Mean Reversion** prevents ease hell; automatic **Leech Flag** (`lapses >= 4`) surfaces a calm "Needs Attention" drill shelf. |
| **Gamification Burnout & First-Open Overwhelm** | Leaderboards/streaks induce 11 PM anxiety and maladaptive goal orientation; dense dashboards scare new users away. | **Zero leaderboards, zero daily-goal guilt rings, zero Quick Capture bloat.** First open shows a single calm welcome card; Home has only 3 airy cards + `+` FAB. |
| **Word-Capture Friction** | Manual card entry is cited as the #1 tedium bottleneck on `r/Anki`. | **1-Tap Online Auto-Fill** (`dictionaryapi.dev`) with instant manual/offline fallback inside a one-handed bottom sheet. |
| **Audio / Spelling Disconnect** | English's opaque orthography causes learners to recognize spelling but miss spoken words. | Built-in UK/US `flutter_tts` pronunciation on Home Spotlight, Vault cards, and dedicated **Listen & Spell** mode. |

---

## 3. Software Engineering Plan

### 3.1 Requirements Traceability Matrix (RTM)

| Req ID | Requirement Description | Architecture Module | Verification Method |
| :--- | :--- | :--- | :--- |
| **FR-01** | Personal-only word CRUD with optional deep linguistic fields & custom tags | `domain/vault_word.dart`, `data/vault_repository.dart`, `features/vault/` | Unit + Manual UI Check |
| **FR-02** | 1-tap online dictionary auto-fill (`dictionaryapi.dev`) with graceful offline fallback | `data/dictionary_autofill_service.dart`, `features/vault/word_editor_sheet.dart` | Timeout/Error Handling |
| **FR-03** | Exact 19-parameter **FSRS-5** scheduling (`Again`, `Hard`, `Good`, `Easy`) with live interval preview | `domain/vault_word.dart` (`Fsrs5Engine`) | Unit Test Suite (`vault_srs_test.dart`) |
| **FR-04** | Anti-burnout **Gentle Catch-Up** queue (ascending retrievability $R(t,S)$, session cap) & automatic **Leech** tagging (`lapses >= 4`) | `domain/vault_word.dart` (`Fsrs5Engine.buildGentleQueue`) | Unit Test Suite (`vault_srs_test.dart`) |
| **FR-05** | 5 active recall practice modes (Flashcard, Cloze, Reverse, Listen, Sentence) | `features/practice/practice_screen.dart` | Static Analysis + Interactive Test |
| **FR-06** | Idempotent JSON backup/restore + CSV export | `data/vault_repository.dart` | Unit Test (Round-Trip Serialization) |
| **NFR-01** | Calm, zero-clutter first-open Android Material 3 UI (`Home` · `Practice` · `Vault` + `+` FAB, OLED Dark + Light) | `main.dart`, `core/theme.dart`, `features/home/home_screen.dart` | `flutter analyze` (0 issues) |
| **NFR-02** | Backward-compatible SQLite v1→v2 schema migration (`last_reviewed_at`, `is_leech`, `review_logs`) | `data/vault_repository.dart` | SQLite Migration Path |
| **NFR-03** | Compact split-ABI Release APKs (`arm64-v8a`, `armeabi-v7a`) built via automated CI | `.github/workflows/flutter-ci.yml` | GitHub Actions Green Build + SHA-256 |

### 3.2 Clean Architecture & Feature-First Structure
- **`lib/core/`**: Theme tokens (OLED `#09090B` Dark + Warm `#FAF9F6` Light), `SettingsStore` (`ChangeNotifier`), `AudioService` (`flutter_tts`).
- **`lib/domain/`**: Pure Dart immutable `VaultWord` entity, `Fsrs5Engine` (zero Flutter/UI imports, deterministic clock injection for unit testing).
- **`lib/data/`**: `VaultRepository` (SQLite v2 with versioned `onUpgrade`, `review_logs`, idempotent JSON import, CSV export) and `DictionaryAutoFillService`.
- **`lib/features/`**:
  - `home/home_screen.dart` — Calm Welcome (empty) or 3-Card Minimal Home (Today + Word Spotlight + 14-Day Rhythm & Leeches).
  - `practice/practice_screen.dart` — 5 Active Recall modes + FSRS-5 4-button rating bar with live interval preview.
  - `vault/vault_screen.dart` & `word_editor_sheet.dart` — Instant search, status/tag/leech filters, one-handed Add/Edit bottom sheet.

### 3.3 FSRS-5 Mathematical Core
- **Retrievability:** $R(t, S) = (1 + \frac{19}{81}\cdot\frac{t}{S})^{-0.5}$ (exact $R(S, S) = 0.90$)
- **Next Interval:** $I(r, S) = \text{clamp}(\text{round}(\frac{S}{19/81}\cdot(r^{-2} - 1)), 1, 365)$
- **Initial Stability & Difficulty:** $S_0(G) = w_{G-1}$, $D_0(G) = \text{clamp}(w_4 - e^{w_5(G-1)} + 1, 1, 10)$
- **Difficulty Mean Reversion:** $\Delta D = -w_6(G-3)$, $D' = D + \Delta D\frac{10-D}{9}$, $D'' = \text{clamp}(w_7 D_0(4) + (1-w_7)D', 1, 10)$
- **Same-Day Review Stability:** $S'(S, G) = S \cdot e^{w_{17}(G - 3 + w_{18})}$

### 3.4 Risk Mitigation & Verification Pyramid
- **SQLite Migration Safety:** `onUpgrade` checks version cleanly and adds columns with defaults so existing v2.0.0 users never lose data.
- **Offline / API Failure Resilience:** `dictionaryapi.dev` uses a 5-second timeout and never blocks manual saving; `flutter_tts` declares Android 11+ `TTS_SERVICE` query intent.
- **Automated CI Gate:** Every push to `main` executes `flutter analyze`, `flutter test`, and builds release split APKs (`arm64-v8a` & `armeabi-v7a`).
