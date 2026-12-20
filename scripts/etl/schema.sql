PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS entries (
  id TEXT PRIMARY KEY,
  headword TEXT NOT NULL,
  lemma_id TEXT,
  entry_type TEXT NOT NULL,       -- word | idiom | phrasal_verb | slang | collocation | connector | rewrite | upgrade
  pos TEXT,
  ipa_us TEXT,
  ipa_uk TEXT,
  cefr TEXT,
  register_tag TEXT,              -- formal | neutral | casual | slang
  region_tag TEXT,                -- global | us | uk | sl_sa
  ielts_work_safe INTEGER NOT NULL DEFAULT 1,
  is_mature INTEGER NOT NULL DEFAULT 0,
  sinhala_hint TEXT,
  usage_note TEXT,
  pack_id TEXT NOT NULL,
  source_license TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_entries_lemma ON entries(lemma_id);
CREATE INDEX IF NOT EXISTS idx_entries_type ON entries(entry_type);
CREATE INDEX IF NOT EXISTS idx_entries_cefr ON entries(cefr);
CREATE INDEX IF NOT EXISTS idx_entries_pack ON entries(pack_id);

CREATE TABLE IF NOT EXISTS senses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  entry_id TEXT NOT NULL REFERENCES entries(id) ON DELETE CASCADE,
  definition TEXT NOT NULL,
  example_1 TEXT,
  example_2 TEXT,
  cloze_sentence TEXT,
  synonyms_json TEXT,
  antonyms_json TEXT,
  collocations_json TEXT
);

CREATE INDEX IF NOT EXISTS idx_senses_entry ON senses(entry_id);

CREATE VIRTUAL TABLE IF NOT EXISTS entries_fts USING fts5(
  headword,
  sinhala_hint,
  usage_note,
  content='entries',
  content_rowid='rowid'
);

CREATE TRIGGER IF NOT EXISTS entries_ai AFTER INSERT ON entries BEGIN
  INSERT INTO entries_fts(rowid, headword, sinhala_hint, usage_note)
  VALUES (new.rowid, new.headword, COALESCE(new.sinhala_hint, ''), COALESCE(new.usage_note, ''));
END;

CREATE TRIGGER IF NOT EXISTS entries_ad AFTER DELETE ON entries BEGIN
  INSERT INTO entries_fts(entries_fts, rowid, headword, sinhala_hint, usage_note)
  VALUES ('delete', old.rowid, old.headword, COALESCE(old.sinhala_hint, ''), COALESCE(old.usage_note, ''));
END;

CREATE TRIGGER IF NOT EXISTS entries_au AFTER UPDATE ON entries BEGIN
  INSERT INTO entries_fts(entries_fts, rowid, headword, sinhala_hint, usage_note)
  VALUES ('delete', old.rowid, old.headword, COALESCE(old.sinhala_hint, ''), COALESCE(old.usage_note, ''));
  INSERT INTO entries_fts(rowid, headword, sinhala_hint, usage_note)
  VALUES (new.rowid, new.headword, COALESCE(new.sinhala_hint, ''), COALESCE(new.usage_note, ''));
END;

CREATE TABLE IF NOT EXISTS user_cards (
  id TEXT PRIMARY KEY,
  entry_id TEXT REFERENCES entries(id) ON DELETE SET NULL,
  custom_headword TEXT,
  enrichment_status TEXT NOT NULL DEFAULT 'COMPLETE', -- COMPLETE | PENDING | MANUAL
  state TEXT NOT NULL DEFAULT 'NEW',                  -- NEW | LEARNING | REVIEWING | MASTERED | KNOWN_SKIPPED
  stage INTEGER NOT NULL DEFAULT 1,                   -- 1 = Recognition, 2 = Active Recall
  active_recall_passed INTEGER NOT NULL DEFAULT 0,
  stability REAL NOT NULL DEFAULT 0.0,
  difficulty REAL NOT NULL DEFAULT 0.0,
  ease_factor REAL NOT NULL DEFAULT 2.5,
  interval_days INTEGER NOT NULL DEFAULT 0,
  reps INTEGER NOT NULL DEFAULT 0,
  lapses INTEGER NOT NULL DEFAULT 0,
  due_at INTEGER,
  simple_note TEXT,
  personal_example TEXT,
  mnemonic TEXT,
  source_context TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS decks (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  created_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS card_decks (
  card_id TEXT NOT NULL REFERENCES user_cards(id) ON DELETE CASCADE,
  deck_id TEXT NOT NULL REFERENCES decks(id) ON DELETE CASCADE,
  PRIMARY KEY (card_id, deck_id)
);

CREATE TABLE IF NOT EXISTS card_tags (
  card_id TEXT NOT NULL REFERENCES user_cards(id) ON DELETE CASCADE,
  tag TEXT NOT NULL,
  PRIMARY KEY (card_id, tag)
);

CREATE TABLE IF NOT EXISTS review_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  card_id TEXT NOT NULL REFERENCES user_cards(id) ON DELETE CASCADE,
  drill_type TEXT NOT NULL,       -- flashcard | mcq | cloze | scenario | dictation
  scheduler TEXT NOT NULL,        -- fsrs | sm2
  rating INTEGER NOT NULL,        -- 1=Again, 2=Hard, 3=Good, 4=Easy
  reviewed_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS installed_packs (
  pack_id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  version TEXT NOT NULL,
  entry_count INTEGER NOT NULL,
  sha256 TEXT NOT NULL,
  installed_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS scenarios (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  category TEXT NOT NULL,
  cefr TEXT,
  turns_json TEXT NOT NULL
);
