#!/usr/bin/env python3
"""Build Verbalith's pre-bundled SQLite + FTS5 core database (core_vocab.db)."""

from __future__ import annotations

import hashlib
import json
import sqlite3
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCHEMA_PATH = ROOT / "scripts" / "etl" / "schema.sql"
PACKS_DIR = ROOT / "packs"
OUTPUT_DB = ROOT / "app" / "assets" / "db" / "core_vocab.db"


def sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def insert_pack(conn: sqlite3.Connection, pack_path: Path) -> int:
    data = json.loads(pack_path.read_text(encoding="utf-8"))
    pack_id = data["pack_id"]
    entries = data.get("entries", [])

    for entry in entries:
        conn.execute(
            """
            INSERT OR REPLACE INTO entries (
                id, headword, lemma_id, entry_type, pos, ipa_us, ipa_uk,
                cefr, register_tag, region_tag, ielts_work_safe, is_mature,
                sinhala_hint, usage_note, pack_id, source_license
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                entry["id"],
                entry["headword"],
                entry.get("lemma_id"),
                entry["entry_type"],
                entry.get("pos"),
                entry.get("ipa_us"),
                entry.get("ipa_uk"),
                entry.get("cefr"),
                entry.get("register_tag"),
                entry.get("region_tag", "global"),
                1 if entry.get("ielts_work_safe", True) else 0,
                1 if entry.get("is_mature", False) else 0,
                entry.get("sinhala_hint"),
                entry.get("usage_note"),
                pack_id,
                entry.get("source_license", data.get("license", "CC-BY-SA-4.0")),
            ),
        )
        conn.execute("DELETE FROM senses WHERE entry_id = ?", (entry["id"],))
        for sense in entry.get("senses", []):
            conn.execute(
                """
                INSERT INTO senses (
                    entry_id, definition, example_1, example_2, cloze_sentence,
                    synonyms_json, antonyms_json, collocations_json
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    entry["id"],
                    sense["definition"],
                    sense.get("example_1"),
                    sense.get("example_2"),
                    sense.get("cloze_sentence"),
                    json.dumps(sense.get("synonyms", []), ensure_ascii=False),
                    json.dumps(sense.get("antonyms", []), ensure_ascii=False),
                    json.dumps(sense.get("collocations", []), ensure_ascii=False),
                ),
            )

    conn.execute(
        """
        INSERT OR REPLACE INTO installed_packs (
            pack_id, title, version, entry_count, sha256, installed_at
        ) VALUES (?, ?, ?, ?, ?, ?)
        """,
        (
            pack_id,
            data["title"],
            data["version"],
            len(entries),
            sha256_file(pack_path),
            int(time.time() * 1000),
        ),
    )
    return len(entries)


def build_core_db(output_path: Path = OUTPUT_DB, include_all: bool = False) -> Path:
    output_path.parent.mkdir(parents=True, exist_ok=True)
    if output_path.exists():
        output_path.unlink()

    conn = sqlite3.connect(output_path)
    try:
        conn.executescript(SCHEMA_PATH.read_text(encoding="utf-8"))
        total_entries = 0
        bundled_packs = 0

        for pack_file in sorted(PACKS_DIR.glob("*.json")):
            pack_meta = json.loads(pack_file.read_text(encoding="utf-8"))
            if include_all or pack_meta.get("bundled_in_core", False):
                count = insert_pack(conn, pack_file)
                total_entries += count
                bundled_packs += 1
                print(f"[build_db] Loaded {pack_meta['pack_id']}: {count} entries")

        conn.commit()
        conn.execute("VACUUM")
    finally:
        conn.close()

    size_kb = output_path.stat().st_size / 1024
    print(
        f"[build_db] Built {output_path.relative_to(ROOT) if output_path.is_relative_to(ROOT) else output_path} "
        f"({bundled_packs} packs, {total_entries} entries, {size_kb:.1f} KB)"
    )
    return output_path


if __name__ == "__main__":
    build_core_db()
