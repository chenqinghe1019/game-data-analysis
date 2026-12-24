---
name: ltv-cohort-refresh
description: >-
  Use this skill when refreshing rolling long-term LTV (D1-D60) cohort tables
  into existing WeCom online sheets (e.g., 微小/抖小 分媒体, 分首日R LTV,
  14-60 day mature roll-ups) without breaking top summary formulas.
---

# Long-Term LTV Cohort Rolling Refresh Skill

## Core Rule: Expand Formulas Safely Before Writing
Always insert new rows **before the last existing data row** (not appended below) so top-level summary formulas (`$23:$268`) auto-expand to cover the full range.

## Step-by-Step Procedure
1. **Prepare source CSV** (exported from ThinkingData dashboard, never IDE):
   - Normalize dates (`norm_date`), sort strictly ascending by cohort date.
   - **Exclude today's incomplete date** so immature partial-day cohorts never corrupt daily averages.
2. **Connect via `WeComSheetClient`** (`.codex/skills/thinkingdata-analysis/scripts/wecom_insert_cols.py`).
3. **Count existing rows vs incoming rows**:
   - Read date column range (e.g., `C23:C268`) to compute `new_rows_needed = len(data) - existing_count`.
4. **Insert rows & autofill helper formulas**:
   - If `new_rows_needed > 0`:
     - Call `sheet dims insert --json '{"docid":"<doc>","sheet":"<sheet>","position":"<last_row>","direction":"before","count":<new_rows_needed>}'`.
     - Sleep `~1.5s`, then call `client.autofill(doc, sheet, 'A<prev>:B<prev>', 'A<last_row>:B<new_end>')` to copy leading helper/month-key formulas into newly inserted rows.
5. **Chunked batch write** (stay under WeCom cell limit):
   - Write via `client.batchset_rows(doc, sheet, 'C', 23, data, chunk_rows=45, delay_sec=2.0)` (keep `rows × cols <= 5000` cells per call).
6. **Mandatory post-write verification**:
   - Read tail 3 rows (`A<end-2>:G<end>`), previous month summary row, and current month summary row.
   - Inspect summary cell formula (`--include formula`) to confirm range auto-expanded (e.g., `$23:$277`).
   - Leave immature future LTV nodes blank (`NULL`), never `0`.

## Daily LTV growth delivery (2026-12-24, requirements only)

- The user asked for a daily `wecom-cli` delivery of LTV absolute values and multipliers at D1–D7, D14, D30, D45, and D60. Show cohorts by week, with the latest week also broken down by day.
- Applicable games and channels, account/role grain, payment basis, multiplier denominator, week boundaries, and recipient/sending time are pending confirmation. Use the confirmed project definition and check [node maturity](../../../knowledge/global/lifecycle_maturity.md) before publishing.
- No daily delivery source or successful send was verified. The ChatGPT report records a CLI launch failure; existing WeCom sheet refresh and hourly report delivery do not verify this workflow.

## Reference Scripts (Historical)
- `refresh_ltv_20261214.py` / `update_ltv_14_60.py` / `fix_ltv_dates.py` (session `d9335331`).
