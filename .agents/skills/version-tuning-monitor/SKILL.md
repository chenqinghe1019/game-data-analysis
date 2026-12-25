---
name: version-tuning-monitor
description: >-
  Use this skill when creating, updating, analyzing, exporting, or reporting
  game version-tuning monitoring dashboards on ThinkingData (ta-data.feiyu.com),
  rebuilding single-sheet comparison workbooks with 2x Retina preview PNGs,
  updating WeCom online sheets in-place, or pushing version-tuning summaries to
  WeCom groups.
---

# Version Tuning Monitor Runbook

## 1. End-to-End 6-Stage Flow
1. **Align scope & cutoff**: Confirm changed items, target pay subcategories, `cutoff_dt`, and primary LTV multiplier / retention metrics (no raw headcount, no old-player cross-sections, no subjective badges).
2. **Update ThinkingData reports (1 report per turn)**:
   - Pure open-date cohort only: `ev_date < cutoff_dt` (`1_调整前`) vs `open_date >= cutoff_dt` (`2_调整后`); completed full days only (`ev_date < current_date` and `cutoff_dt + (open_day - 1) < current_date`).
   - Ratios output `0~1` 4 decimals via `ROUND(num * 1e0 / NULLIF(den, 0), 4)`.
   - Set chart to `一维表` + `2 位百分数` + `图内筛选器`; save and `page.reload()` verifying no `_temp`.
   - Single-tab browser discipline (`browser` subagent with `Model: "inherit"`, never touch user tabs).
3. **Export CSVs strictly from Dashboard pages** (`#/panel/panel/...`, never `#/tga/ide/...`); confirm headers and rows contain zero `盘中*` or `跨版过渡`.
4. **Build single-sheet Excel + 2x Retina PNGs**:
   - Strictly `10` cols (`A:J`), 1 row = 1 metric/dimension, 1 cell = 1 pure number, green (`>0`) / red (`<0`) formula delta columns (`=post-pre`), drop redundant detail tables.
   - Render via headless Chrome (`--headless=new --force-device-scale-factor=2 --window-size=1560,<H>`).
   - Run automated audit (0 formula errors / forbidden keywords) and visually inspect BOTH PNGs via `read_file`.
5. **Swap original WeCom online sheet in-place** (`wecom-cli.exe` at `%LOCALAPPDATA%\GravityWeComReport\wecom-cli\node_modules\@wecom\cli-win32-x64\bin\wecom-cli.exe`):
   - `sheet import --append-doc-id <docid> --doc-type sheet --file-name <name> --file-path <xlsx>`
   - `sheet get --docid <docid>` → inspect new `sheet_id` → `sheet cells get` verify data/formulas
   - `sheet subsheets delete --docid <docid> --sheet-id <old_id>`
   - `sheet subsheets rename --json '{"docid":"<docid>","sheet":"<new_id>","name":"<title>"}'`
   - Confirm via `sheet get` that only 1 subsheet remains. Never create duplicate docs.
6. **Push to WeCom group (ONLY after explicit user approval)**:
   - Upload images: `media upload --type image --file-path <png>` → get `media_id`.
   - Send markdown brief (including online sheet URL + dashboard URLs) and images via `message aibot send --json '{"chat_id":"<id>","msg_type":"markdown|image",...}'`.
   - Verify `success: true` for every send; never leak internal identity fields from CLI output.

## 2. Project Reference (`《下方了》` v41, 2026-12-21 Cycle)
- ThinkingData dashboards: `41_2348` (核心评估), `41_2344` (养成线), `41_2345` (细项); long-term D1~D7 multiplier reports: `41_6572` (付费小类), `41_6574` (付费项).
- WeCom sheet `docid`: `e3_AHIAXniAAIQCNdbjKsl3wSY2r4We1_a`; group `chat_id`: `wrBxtDDwAAvBJM41oI0GWfGIGcvdmOmA` (`产品体验群v`).
- Field pitfalls (always verify latest): `knowledge/global/field_pitfalls.md` (artifact `ostar+1`, real thresholds `≥10★/≥20★/≥30★`, net star-stone `791 - 793`, `change_reson` typo, 1-3 post-pass denominator, high-gacha `1000006`, Bainiangzi deploy-then-ult).
