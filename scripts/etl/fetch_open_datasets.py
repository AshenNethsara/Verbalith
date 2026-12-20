#!/usr/bin/env python3
"""Registry & downloader helper for copyright-safe open-license upstream English datasets.

All listed datasets are openly licensed (CC BY-SA 4.0, CC BY 4.0, CC BY 2.0, BSD).
Downloaded raw files are cached in scripts/etl/raw_cache/ (gitignored).
"""

from __future__ import annotations

import argparse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CACHE_DIR = ROOT / "scripts" / "etl" / "raw_cache"
USER_AGENT = "Verbalith-ETL/1.0 (+https://github.com/AshenNethsara/Verbalith)"

OPEN_SOURCES = {
    "cmudict": {
        "name": "CMU Pronouncing Dictionary",
        "license": "BSD-2-Clause",
        "url": "https://raw.githubusercontent.com/cmusphinx/cmudict/master/cmudict.dict",
        "filename": "cmudict.dict",
        "notes": "Fallback US phonetic pronunciations.",
    },
    "ngsl_info": {
        "name": "NGSL / NAWL / BSL (New General Service List Project)",
        "license": "CC-BY-SA-4.0",
        "url": "https://www.newgeneralservicelist.com/",
        "filename": None,
        "notes": "Download official CSV/XLSX wordlists (NGSL 1.2, NAWL 1.2, BSL 1.2) from the NGSL project page into scripts/etl/raw_cache/.",
    },
    "kaikki_info": {
        "name": "Kaikki.org English Wiktionary JSONL Extract",
        "license": "CC-BY-SA-4.0",
        "url": "https://kaikki.org/dictionary/English/",
        "filename": None,
        "notes": "Download the English JSONL dump (raw-wiktextract-data.jsonl.gz) into scripts/etl/raw_cache/ for bulk B1-C2 dictionary enrichment.",
    },
    "oewn_info": {
        "name": "Open English WordNet (OEWN)",
        "license": "CC-BY-4.0",
        "url": "https://en-word.net/",
        "filename": None,
        "notes": "Download latest OEWN release JSON/XML for synonyms, antonyms, and lemma word families.",
    },
    "tatoeba_info": {
        "name": "Tatoeba English Sentence Corpus",
        "license": "CC-BY-2.0",
        "url": "https://tatoeba.org/en/downloads",
        "filename": None,
        "notes": "Download English sentences TSV (eng_sentences.tsv.bz2) for natural examples and Cloze drills.",
    },
}


def list_sources() -> None:
    print("Verbalith Open-License Upstream Dataset Registry:\n")
    for key, meta in OPEN_SOURCES.items():
        mode = "auto-download" if meta["filename"] else "manual/bulk download"
        print(f"- {key} [{meta['license']}] ({mode})")
        print(f"  {meta['name']} -> {meta['url']}")
        print(f"  {meta['notes']}\n")


def fetch_source(key: str) -> None:
    if key not in OPEN_SOURCES:
        raise SystemExit(f"Unknown source '{key}'. Run --list to view available sources.")
    meta = OPEN_SOURCES[key]
    if not meta["filename"]:
        print(f"[info] {meta['name']} is a bulk dataset. Please download from: {meta['url']}")
        print(f"       Place the downloaded file in: {CACHE_DIR}")
        return

    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    dest = CACHE_DIR / meta["filename"]
    req = urllib.request.Request(meta["url"], headers={"User-Agent": USER_AGENT})
    print(f"[fetch] Downloading {meta['name']} -> {dest.relative_to(ROOT)} ...")
    with urllib.request.urlopen(req, timeout=30) as resp:
        dest.write_bytes(resp.read())
    print(f"[fetch] Saved {dest.stat().st_size:,} bytes ({meta['license']})")


def main() -> None:
    parser = argparse.ArgumentParser(description="Verbalith open-license dataset registry & fetcher.")
    parser.add_argument("--list", action="store_true", help="List all supported open-license datasets.")
    parser.add_argument("--fetch", type=str, help="Download a supported dataset key (e.g. cmudict).")
    args = parser.parse_args()

    if args.fetch:
        fetch_source(args.fetch)
    else:
        list_sources()


if __name__ == "__main__":
    main()
