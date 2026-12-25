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

## Daily LTV growth delivery (下方了, v41)

- The initial request on 2026-12-24 specified daily `wecom-cli` delivery of absolute LTV and multipliers at D1–D7, D14, D30, D45, and D60, by week with daily detail for the latest week. The initial implementation status is historical, superseded on 2026-12-25 by the readable repository implementation below.
- [下方了 LTV daily report](../../../.codex/tools/gravity-report/ltv/README.md) is the reuse entry for v41. The implementation uses TA report 3912 on dashboard 41_2182_0, all-channel `nb_open_id` cohorts, data through yesterday, weekly aggregates and the latest seven cohort dates. A weekly node is shown only for a fully mature cohort. Weekly LTV is weighted by daily cohort size; multipliers divide the unrounded weekly node LTV by D1 for the same cohort and remain blank when D1 is zero.
- Verified on 2026-12-25 from repository sources `report.py`, `publish.py`, and `test_report.py`. Five offline tests passed, including cohort weighting, missing dates, zero denominator, message layout, and simulated receipts and duplicate protection. Live delivery to the current recipient was not independently verified. These implementation settings apply to 下方了 only.

## Reference Scripts (Historical)
- `refresh_ltv_20261214.py` / `update_ltv_14_60.py` / `fix_ltv_dates.py` (session `d9335331`).
