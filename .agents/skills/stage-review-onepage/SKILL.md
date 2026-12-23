---
name: stage-review-onepage
description: >-
  Use this skill when producing one-page executive review workbooks comparing
  multiple stages or games (e.g., 下方了 vs 步步, first-role vs multi-server
  roll-up LTV/retention/ARPU, D1-D7/D30 R-tier ladders).
---

# Stage Review & Cross-Game One-Page Report Skill

## When to Use
- Major version stage comparisons, D1/D7/D30 cohort reviews, or cross-game benchmarks (`下方了` vs `步步`, multi-test comparisons).

## Standard Structure
1. **Header & metadata strip**: Role vs account grain, date cohorts, maturity cutoff, and exact payment definition (cash vs token/voucher handling).
2. **Unified R-tier ladder**:
   - `ALL_合计`, `a_free`, `b_(0,6]`, `c_(6,30]`, `d_(30,100]`, `e_(100,300]`, `f_(300,500]`, `g_(500,1000]`, `h_(1000,+)`.
3. **Dual-scope comparison when roll-servers exist**:
   - Show **`含滚服` (account roll-up)** side-by-side with **`首角色` (first role)** across `D1 / D2 / D30 LTV`, `D30 倍率`, and `D2~D30 留存`, plus `30日滚服率` and `滚服贡献金额占比`.
4. **Visual hierarchy**:
   - Blue/navy headers (`1F4E79` / `2F5597`) for base metrics; **deep orange headers (`C65911`) + light yellow cells (`FFF2CC`)** for key takeaway/multiplier gap columns.
   - Green (`008000`) for positive gaps and red (`C00000`) for negative gaps.
   - Compute totals by weighted sum (`sum(new_users * LTV)`) instead of unweighted averages of tier ratios.
5. **Validation**:
   - Reconcile tier-weighted `D1/D30` sums against `ALL_合计` row before exporting.
   - Pair with `excel-to-wecom-visual` to produce 2x Retina screenshots and sync to WeCom if requested.

## Reference Scripts (Historical)
- `build_onepage_report.py` / `build_d1_d7_stage_report.py` / `build_unified_ltv_ret_arpu_stage...` (session `ec7e96ed`).
