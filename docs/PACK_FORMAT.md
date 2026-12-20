# Verbalith Pack & Manifest Format Specification

Downloadable packs keep the base Android APK under `30 MB` while allowing learners to install specialized tracks (IELTS, Academic, Workplace/IT, Slang, C1–C2, Natural Upgrades) on demand.

## 1. Distribution Hosting
- Packs are compiled by `scripts/etl/build_packs.py` into gzip-compressed JSON files (`<pack_id>.json.gz`) alongside a single `manifest.json`.
- Hosted as static release assets on GitHub Releases (or Cloudflare R2/CDN) — zero backend server cost.

## 2. `manifest.json` Schema

```json
{
  "schema_version": 1,
  "generated_at": "2026-12-20T07:45:00Z",
  "packs": [
    {
      "pack_id": "sl_native_upgrades",
      "title": "Sri Lankan & South Asian -> Native Upgrades",
      "description": "Side-by-side upgrades fixing common L1-transfer phrases for IELTS and international workplaces.",
      "category": "upgrades",
      "version": "1.0.0",
      "entry_count": 12,
      "size_bytes": 2410,
      "sha256": "<64-char-hex>",
      "filename": "sl_native_upgrades.json.gz",
      "license": "CC-BY-SA-4.0",
      "bundled_in_core": false
    }
  ]
}
```

## 3. Pack JSON Structure (`<pack_id>.json`)

```json
{
  "pack_id": "ielts_it_pack",
  "title": "IELTS Band 7-9 & Workplace/IT English",
  "description": "High-impact academic connectors, IT standup/code-review vocabulary, and polite rewrites.",
  "category": "exam_career",
  "version": "1.0.0",
  "license": "CC-BY-SA-4.0",
  "bundled_in_core": false,
  "entries": [
    {
      "id": "w_mitigate_v",
      "headword": "mitigate",
      "lemma_id": "mitigate",
      "entry_type": "word",
      "pos": "verb",
      "ipa_us": "/ˈmɪt.ɪ.ɡeɪt/",
      "ipa_uk": "/ˈmɪt.ɪ.ɡeɪt/",
      "cefr": "C1",
      "register_tag": "formal",
      "region_tag": "global",
      "ielts_work_safe": true,
      "is_mature": false,
      "sinhala_hint": "අවදානම හෝ හානිය අඩු කරනවා / සමනය කරනවා",
      "usage_note": "Always mitigate a negative thing (risk, impact, damage) — never mitigate a positive outcome.",
      "source_license": "CC-BY-SA-4.0",
      "senses": [
        {
          "definition": "To make something harmful, unpleasant, or bad less severe or serious.",
          "example_1": "Rate limiting helps mitigate the risk of DDoS attacks.",
          "example_2": "Early intervention can significantly mitigate climate-related losses.",
          "cloze_sentence": "We added automated backups to {{blank}} the risk of data loss.",
          "synonyms": ["alleviate", "reduce", "curb"],
          "antonyms": ["aggravate", "exacerbate"],
          "collocations": ["mitigate risk", "mitigate the impact", "mitigate damage"]
        }
      ]
    }
  ]
}
```

## 4. Client Verification Rules (Flutter)
1. Download `manifest.json` and compare `version` / `sha256` against `installed_packs`.
2. Download `<filename>` to a temporary file and verify its SHA-256 hash before decompressing.
3. Parse JSON inside a background `Isolate` and upsert into SQLite inside a single transaction (`BEGIN ... COMMIT`), rebuilding FTS5 triggers automatically.
