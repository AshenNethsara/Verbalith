#!/usr/bin/env python3
"""Automated verification tests for Verbalith ETL pipeline, SQLite FTS5, and pack manifests."""

from __future__ import annotations

import gzip
import hashlib
import json
import sqlite3
import tempfile
import unittest
from pathlib import Path

from build_db import build_core_db
from build_packs import build_packs


class TestVerbalithETL(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.tmp_path = Path(self.tmp.name)

    def tearDown(self) -> None:
        self.tmp.cleanup()

    def test_core_db_build_and_fts5_search(self) -> None:
        db_path = build_core_db(output_path=self.tmp_path / "core_vocab.db", include_all=False)
        self.assertTrue(db_path.exists())

        conn = sqlite3.connect(db_path)
        try:
            # Core bundles core_b1_b2 + essential_idioms_phrasal
            entry_count = conn.execute("SELECT COUNT(*) FROM entries").fetchone()[0]
            self.assertGreaterEqual(entry_count, 10)

            # FTS5 prefix search works
            rows = conn.execute(
                """
                SELECT e.id, e.headword
                FROM entries_fts f
                JOIN entries e ON e.rowid = f.rowid
                WHERE entries_fts MATCH 'mitigat*'
                """
            ).fetchall()
            headwords = {r[1] for r in rows}
            self.assertIn("mitigate", headwords)
            self.assertIn("mitigation", headwords)

            # Word family linking via lemma_id
            family = conn.execute(
                "SELECT headword, pos FROM entries WHERE lemma_id = 'resilient'"
            ).fetchall()
            self.assertEqual(len(family), 2)

            # PG-13 safety filter defaults to non-mature
            mature_count = conn.execute(
                "SELECT COUNT(*) FROM entries WHERE is_mature = 1"
            ).fetchone()[0]
            self.assertEqual(mature_count, 0)
        finally:
            conn.close()

    def test_packs_and_manifest_sha256_integrity(self) -> None:
        manifest_path = build_packs(output_dir=self.tmp_path / "packs")
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))

        self.assertEqual(manifest["schema_version"], 1)
        self.assertGreaterEqual(len(manifest["packs"]), 4)

        for pack in manifest["packs"]:
            gz_path = manifest_path.parent / pack["filename"]
            self.assertTrue(gz_path.exists(), f"Missing {pack['filename']}")
            actual_hash = hashlib.sha256(gz_path.read_bytes()).hexdigest()
            self.assertEqual(actual_hash, pack["sha256"])
            self.assertEqual(gz_path.stat().st_size, pack["size_bytes"])

            with gzip.open(gz_path, "rt", encoding="utf-8") as fh:
                payload = json.load(fh)
            self.assertEqual(payload["pack_id"], pack["pack_id"])
            self.assertEqual(len(payload["entries"]), pack["entry_count"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
