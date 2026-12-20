#!/usr/bin/env python3
"""Compile Verbalith packs into gzip-compressed .json.gz bundles + SHA-256 manifest.json."""

from __future__ import annotations

import gzip
import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PACKS_DIR = ROOT / "packs"
DIST_PACKS_DIR = ROOT / "dist" / "packs"


def build_packs(output_dir: Path = DIST_PACKS_DIR) -> Path:
    output_dir.mkdir(parents=True, exist_ok=True)
    manifest_packs = []

    for pack_file in sorted(PACKS_DIR.glob("*.json")):
        raw_bytes = pack_file.read_bytes()
        data = json.loads(raw_bytes.decode("utf-8"))
        pack_id = data["pack_id"]
        gz_name = f"{pack_id}.json.gz"
        gz_path = output_dir / gz_name

        # Deterministic gzip compression (mtime=0) for reproducible SHA-256 hashes
        canonical_bytes = json.dumps(
            data, ensure_ascii=False, separators=(",", ":")
        ).encode("utf-8")
        with gz_path.open("wb") as fh:
            with gzip.GzipFile(
                filename=f"{pack_id}.json", mode="wb", fileobj=fh, mtime=0
            ) as gz:
                gz.write(canonical_bytes)

        gz_bytes = gz_path.read_bytes()
        digest = hashlib.sha256(gz_bytes).hexdigest()

        manifest_packs.append(
            {
                "pack_id": pack_id,
                "title": data["title"],
                "description": data["description"],
                "category": data["category"],
                "version": data["version"],
                "entry_count": len(data.get("entries", [])),
                "size_bytes": len(gz_bytes),
                "sha256": digest,
                "filename": gz_name,
                "license": data.get("license", "CC-BY-SA-4.0"),
                "bundled_in_core": bool(data.get("bundled_in_core", False)),
            }
        )
        print(
            f"[build_packs] Packed {gz_name}: "
            f"{len(data.get('entries', []))} entries, {len(gz_bytes)} bytes, sha256={digest[:12]}..."
        )

    manifest = {
        "schema_version": 1,
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "packs": manifest_packs,
    }
    manifest_path = output_dir / "manifest.json"
    manifest_path.write_text(
        json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    disp = manifest_path.relative_to(ROOT) if manifest_path.is_relative_to(ROOT) else manifest_path
    print(f"[build_packs] Wrote {disp} ({len(manifest_packs)} packs)")
    return manifest_path


if __name__ == "__main__":
    build_packs()
