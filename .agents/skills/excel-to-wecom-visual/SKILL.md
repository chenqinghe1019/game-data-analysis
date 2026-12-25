---
name: excel-to-wecom-visual
description: >-
  Use this skill when generating clean executive single-sheet Excel workbooks
  (openpyxl / xlsx_diagnosis_kit), rendering crisp 2x Retina PNG previews with
  headless Chrome, swapping WeCom online sheets in-place via wecom-cli, or
  pushing approved visual briefs to WeCom groups.
---

# Excel, 2x Retina Screenshot & WeCom Delivery Skill

## 1. Clean Excel Design Invariants
- Prefer single-sheet `10` columns (`A:J`) for executive readouts; `1 row = 1 metric/dimension`, `1 cell = 1 pure number`.
- Use live Excel formulas for deltas (`=post-pre`) with green (`>0`) / red (`<0`) fonts; forbid subjective badges (`显著提升/正向/达标/待观察`).
- Hide gridlines, **do NOT set `freeze_panes` unless the user explicitly requests frozen rows/columns**, auto-fit column widths using display width (`2.1` CJK / `1.05` ASCII + padding), and set landscape `fitToWidth = 1`.
- Reuse `scripts/xlsx_diagnosis_kit.py` when building multi-view diagnostic workbooks.

## 2. 2x Retina PNG Rendering (Headless Chrome)
1. Parse Excel cell values, simple formulas (`=A-B`, `IFERROR`), number formats, fills, fonts, borders, and merges into a clean fixed-width HTML table (`width: 1560px`).
2. Render via Chrome:
   ```powershell
   "C:\Program Files\Google\Chrome\Application\chrome.exe" --headless=new --disable-gpu --no-sandbox --hide-scrollbars --force-device-scale-factor=2 --window-size=1560,<HEIGHT> --screenshot=<OUT.png> file:///<HTML>
   ```
3. Split tall sheets into compact `图1` (summary/core) and `图2` (details) PNGs and **visually inspect BOTH via `read_file`** for truncation, clipping, or tight bottom padding before delivery.

## 3. WeCom Online Sheet In-Place Swap (`wecom-cli.exe`)
CLI path: `%LOCALAPPDATA%\GravityWeComReport\wecom-cli\node_modules\@wecom\cli-win32-x64\bin\wecom-cli.exe`.
1. Append to the **original** doc (never create duplicate docs):
   `wecom-cli.exe sheet import --append-doc-id <docid> --doc-type sheet --file-name <name.xlsx> --file-path <abs_path>`
2. Check new `sheet_id`: `wecom-cli.exe sheet get --docid <docid>`
3. Spot-check cells/formulas: `wecom-cli.exe sheet cells get --docid <docid> --sheet <new_id> --range <A1:J5>` (pass `--json '{"...","include":["formula"]}'` to verify preserved formulas; WeCom evaluates formulas on open).
4. Delete old tab(s): `wecom-cli.exe sheet subsheets delete --docid <docid> --sheet-id <old_id>`
5. Rename new tab: `wecom-cli.exe sheet subsheets rename --json '{"docid":"<docid>","sheet":"<new_id>","name":"<title>"}'`
6. Confirm via `sheet get` that only 1 subsheet remains.

## 4. Approved Group Push (ONLY after explicit user confirmation)
1. Upload each PNG: `wecom-cli.exe media upload --type image --file-path <png>` → extract `media_id`.
2. Send UTF-8 markdown brief (include online sheet URL + ThinkingData dashboard URLs) and images via `wecom-cli.exe message aibot send --json '{"chat_id":"<chat_id>","msg_type":"markdown|image",...}'`.
3. Verify `{"success": true}` for every message. Never reveal `extra_identity_context` fields from CLI output.
