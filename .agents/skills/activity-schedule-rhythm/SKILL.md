---
name: activity-schedule-rhythm
description: >-
  Use this skill when diagnosing activity schedule changes, S1->S2->S3 season
  transitions, server-merge rhythm shifts, or activity leaderboard cumulative
  recharge thresholds (e.g., 下方了 v41).
---

# Activity Schedule & Season Rhythm Diagnosis Skill

## Critical Field Pitfall
- **`battle_star` does NOT carry a `season` field** in `下方了` (v41). Never reference `battle_star.season`; derive S1→S2→S3 transition dates per server open date from `pay_log.season`, then slice events by event date.
- Always exclude internal recharge cohorts (`cohort_20260705_114557`) and separate pure pre-change vs pure post-change servers whenever evaluating a schedule change.

## Standard Workflows
1. **Schedule before/after comparison**:
   - Align activity days on the server lifecycle axis (`D1..D60`, flagging S2 entry around `D24/D25`).
   - Use ThinkingData long-term multiplier reports (`41_6572` for pay subcategory, `41_6574` for pay item) with continuous **`D1~D7` cumulative multipliers** plus daily increments (`D2增量..D24增量`) and S2 segments (`D25_30 / D31_45 / D46_60`).
2. **Leaderboard cumulative-recharge threshold analysis**:
   - Group orders by `(season, zone/region, activity_cycle, user_id)`.
   - Compute Top 1 / Top 3 / Top 10 / Top N cumulative recharge thresholds and distribution percentiles (`P50 / P75 / P90`).
   - Output clean comparison tables (green/red deltas when comparing seasons or versions) and verify totals match raw `pay_log`.
3. **Document findings objectively**: Keep schedule observations separate from permanent business口径; cite exact cohorts and sample sizes (especially small whale samples).

## S1–S3 activity recharge Top 10 (下方了, v41)

- On 2026-12-23, the user requested recharge amount detail for the Top 10 of each activity in S1, S2, and S3. The scope is confirmed. Ranking identity, cross-server aggregation, activity-instance boundaries, payment basis, and tie handling still need confirmation for this request.
- The leaderboard threshold workflow above is a separate use case. For this request, confirm the reporting grain and payment basis before ranking or reusing a draft. The ChatGPT draft was reported as not run in ThinkingData. Its complete SQL is not available in the repository.

## Reference Assets
- [下方了 project facts](../../../knowledge/projects/xiafangle/FACTS.md) links to the long-term LTV monitoring reports and records their SQL archive status.
- The referenced `xiafangle_s1_s2_s3_activity_top10_pay_detail_v41.sql` remains pending archive and verification.
- Historical scripts: `build_s2_rhythm_change_diagnosis.py`, `build_rank_threshold_excel.py` (sessions `cec1fa6e`, `32b0f59b`).
