#!/usr/bin/env python3
"""Insert and backfill columns in an existing WeCom Sheet via wecom-cli.

Designed for incremental column expansion (e.g. adding 15留..20留, 22留..29留,
31留..44留 to existing retention tabs) with:
- 1:1 keyed row alignment (single or composite key, with date normalization)
- Percentage string ("12.34%") -> numeric float (0.1234) conversion so
  SUMPRODUCT/SUMIFS formulas evaluate numerically rather than as 0
- Automatic chunking to stay under wecom-cli batchset cell limits
- Rate-limit (errcode 850005) retry with backoff
- Optional style copy (only_fill_style) and formula autofill
"""

from __future__ import annotations

import argparse
import csv
import json
import os
import re
import subprocess
import tempfile
import time
from pathlib import Path
from typing import Iterable, Sequence

DEFAULT_CLI = os.path.join(
    os.environ.get("LOCALAPPDATA", ""),
    "GravityWeComReport",
    "wecom-cli",
    "node_modules",
    "@wecom",
    "cli-win32-x64",
    "bin",
    "wecom-cli.exe",
)


def norm_date(value: str) -> str:
    text = value.strip()
    m = re.match(r"^(\d{4})[/-](\d{1,2})[/-](\d{1,2})$", text)
    if m:
        return f"{m.group(1)}-{int(m.group(2)):02d}-{int(m.group(3)):02d}"
    return text


def parse_cell_value(value: str, parse_percent: bool = True) -> str | float:
    text = value.strip()
    if parse_percent and text.endswith("%"):
        try:
            return round(float(text[:-1]) / 100.0, 6)
        except ValueError:
            return text
    return text


def col_to_index(col: str) -> int:
    idx = 0
    for ch in col.strip().upper():
        idx = idx * 26 + (ord(ch) - ord("A") + 1)
    return idx


def index_to_col(idx: int) -> str:
    chars = []
    while idx > 0:
        idx, rem = divmod(idx - 1, 26)
        chars.append(chr(ord("A") + rem))
    return "".join(reversed(chars))


def build_lookup(
    src_rows: Sequence[Sequence[str]],
    key_indices: Sequence[int],
    target_cols: Sequence[str],
    date_key_pos: int = 0,
    parse_percent: bool = True,
) -> dict[tuple[str, ...], list[str | float]]:
    if not src_rows:
        raise ValueError("Source CSV is empty")
    header = [c.strip() for c in src_rows[0]]
    col_indices = [header.index(c) for c in target_cols]
    lookup: dict[tuple[str, ...], list[str | float]] = {}
    for row in src_rows[1:]:
        if len(row) <= max(key_indices):
            continue
        key_parts = []
        for pos, kidx in enumerate(key_indices):
            val = row[kidx].strip()
            if pos == date_key_pos:
                val = norm_date(val)
            key_parts.append(val)
        lookup[tuple(key_parts)] = [
            parse_cell_value(row[i], parse_percent=parse_percent) for i in col_indices
        ]
    return lookup


def align_rows(
    existing_keys: Sequence[Sequence[str]],
    lookup: dict[tuple[str, ...], list[str | float]],
    target_cols: Sequence[str],
    date_key_pos: int = 0,
    include_header: bool = True,
) -> tuple[list[list[str | float]], int, int]:
    out: list[list[str | float]] = [list(target_cols)] if include_header else []
    matched = 0
    missing = 0
    data_rows = existing_keys[1:] if include_header else existing_keys
    for row in data_rows:
        if not row or not row[0].strip():
            out.append([""] * len(target_cols))
            continue
        key_parts = []
        for pos, val in enumerate(row):
            v = val.strip()
            if pos == date_key_pos:
                v = norm_date(v)
            key_parts.append(v)
        key = tuple(key_parts)
        if key in lookup:
            out.append(list(lookup[key]))
            matched += 1
        else:
            out.append([""] * len(target_cols))
            missing += 1
    return out, matched, missing


class WeComSheetClient:
    def __init__(self, cli_path: str = DEFAULT_CLI, retries: int = 4, rate_limit_wait: float = 15.0):
        self.cli_path = cli_path
        self.retries = retries
        self.rate_limit_wait = rate_limit_wait

    def run(self, args: Sequence[str]) -> dict:
        for attempt in range(self.retries):
            res = subprocess.run(
                [self.cli_path, *args],
                capture_output=True,
                text=True,
                encoding="utf-8",
            )
            text = res.stdout.strip()
            if res.returncode == 0:
                idx = text.find("{")
                if idx == -1:
                    raise RuntimeError(f"Non-JSON CLI output: {text}")
                return json.loads(text[idx:])
            if "850005" in text and attempt < self.retries - 1:
                time.sleep(self.rate_limit_wait)
                continue
            raise RuntimeError(
                f"wecom-cli failed ({res.returncode}): {args}\nSTDOUT: {text}\nSTDERR: {res.stderr}"
            )
        raise RuntimeError("Exceeded retry limit")

    def read_range(self, docid: str, sheet: str, a1_range: str) -> list[list[str]]:
        data = self.run(["sheet", "ranges", "get", "--docid", docid, "--sheet-id", sheet, "--range", a1_range])
        return list(csv.reader(data.get("content", "").splitlines()))

    def insert_cols(self, docid: str, sheet: str, before_col: str, count: int) -> dict:
        payload = json.dumps({
            "docid": docid,
            "sheet": sheet,
            "position": before_col,
            "direction": "before",
            "count": count,
        })
        return self.run(["sheet", "dims", "insert", "--json", payload])

    def batchset_rows(
        self,
        docid: str,
        sheet: str,
        col_letter: str,
        start_row: int,
        rows: Sequence[Sequence[str | float]],
        chunk_rows: int = 400,
        delay_sec: float = 1.5,
    ) -> list[dict]:
        receipts = []
        for offset in range(0, len(rows), chunk_rows):
            chunk = rows[offset : offset + chunk_rows]
            rnum = start_row + offset
            with tempfile.NamedTemporaryFile("w", suffix=".csv", delete=False, encoding="utf-8", newline="") as tf:
                csv.writer(tf).writerows(chunk)
                tmp_path = tf.name
            try:
                receipts.append(
                    self.run([
                        "sheet", "cells", "batchset",
                        "--docid", docid,
                        "--sheet", sheet,
                        "--range", f"{col_letter}{rnum}",
                        "--file-path", tmp_path,
                    ])
                )
            finally:
                os.remove(tmp_path)
            if delay_sec > 0 and offset + chunk_rows < len(rows):
                time.sleep(delay_sec)
        return receipts

    def autofill(self, docid: str, sheet: str, source_range: str, fill_range: str, fill_type: str = "default") -> dict:
        payload: dict[str, str] = {
            "docid": docid,
            "sheet": sheet,
            "source_range": source_range,
            "fill_range": fill_range,
        }
        if fill_type != "default":
            payload["fill_type"] = fill_type
        return self.run(["sheet", "ranges", "autofill", "--json", json.dumps(payload)])


def parse_args(argv: Sequence[str] | None = None) -> argparse.Namespace:
    p = argparse.ArgumentParser(description="Insert and backfill columns into an existing WeCom Sheet")
    p.add_argument("--docid", required=True, help="Target WeCom Sheet docid")
    p.add_argument("--sheet", required=True, help="Target sheet_id or title")
    p.add_argument("--src-csv", required=True, help="Source CSV file exported from ThinkingData")
    p.add_argument("--cols", required=True, help="Comma-separated target columns to insert, e.g. 22留,23留")
    p.add_argument("--insert-before", required=True, help="Column letter to insert before, e.g. Y")
    p.add_argument("--key-range", required=True, help="Existing key column range template, e.g. C{s}:C{e} or A{s}:B{e}")
    p.add_argument("--src-key-cols", default="0", help="Comma-separated 0-based key column indices in source CSV")
    p.add_argument("--header-row", type=int, default=1, help="1-based header row in target sheet")
    p.add_argument("--end-row", type=int, required=True, help="1-based last data row in target sheet")
    p.add_argument("--skip-insert", action="store_true", help="Skip dims insert (if columns already inserted)")
    p.add_argument("--no-parse-percent", action="store_true", help="Keep percentage strings as text")
    p.add_argument("--copy-style-from", help="Optional column letter to copy number style from via only_fill_style")
    p.add_argument("--chunk-rows", type=int, default=400, help="Max rows per batchset call")
    p.add_argument("--cli", default=DEFAULT_CLI, help="Path to wecom-cli executable")
    p.add_argument("--dry-run", action="store_true", help="Preview alignment without writing online")
    return p.parse_args(argv)


def main(argv: Sequence[str] | None = None) -> int:
    args = parse_args(argv)
    target_cols = [c.strip() for c in args.cols.split(",") if c.strip()]
    key_indices = [int(x.strip()) for x in args.src_key_cols.split(",")]
    with open(args.src_csv, "r", encoding="utf-8-sig") as f:
        src_rows = list(csv.reader(f))

    lookup = build_lookup(
        src_rows,
        key_indices=key_indices,
        target_cols=target_cols,
        parse_percent=not args.no_parse_percent,
    )
    client = WeComSheetClient(cli_path=args.cli)

    existing_keys: list[list[str]] = []
    for s in range(args.header_row, args.end_row + 1, 500):
        e = min(s + 499, args.end_row)
        existing_keys.extend(client.read_range(args.docid, args.sheet, args.key_range.format(s=s, e=e)))
        time.sleep(1.0)

    out_rows, matched, missing = align_rows(existing_keys, lookup, target_cols, include_header=True)
    end_col = index_to_col(col_to_index(args.insert_before) + len(target_cols) - 1)
    print(f"Prepared {len(out_rows)} rows ({matched} matched, {missing} missing) -> {args.insert_before}{args.header_row}:{end_col}{args.end_row}")

    if args.dry_run:
        print("Dry-run enabled: no online changes made.")
        return 0

    if not args.skip_insert:
        client.insert_cols(args.docid, args.sheet, args.insert_before, len(target_cols))
        time.sleep(1.5)

    receipts = client.batchset_rows(
        args.docid, args.sheet, args.insert_before, args.header_row, out_rows, chunk_rows=args.chunk_rows
    )
    total_written = sum(int(r.get("written_count", 0)) for r in receipts)
    print(f"Wrote {total_written} cells across {len(receipts)} batch(es).")

    if args.copy_style_from:
        data_start = args.header_row + 1
        src_rng = f"{args.copy_style_from}{data_start}:{args.copy_style_from}{args.end_row}"
        dst_rng = f"{args.insert_before}{data_start}:{end_col}{args.end_row}"
        client.autofill(args.docid, args.sheet, src_rng, dst_rng, fill_type="only_fill_style")
        print(f"Copied style {src_rng} -> {dst_rng}.")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
