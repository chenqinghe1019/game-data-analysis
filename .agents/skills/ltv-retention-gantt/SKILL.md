---
name: ltv-retention-gantt
description: >-
  Use this skill when building D1-D30 LTV, retention, or monetization mirror
  Gantt-chart diagnostic Excel workbooks across games (e.g., 下方了 vs 步步,
  暴弹飞射) to compare lifecycle-day pacing and spot monetization gaps.
---

# LTV & Retention Gantt Diagnostic Skill

## Workflow
1. **Align cohort & maturity window**:
   - Confirm subject grain (role `#user_id` vs account `#account_id`), server scope (`domain = 'release'`), exclude internal recharge cohorts, and pick completed lifecycle windows only (e.g., full `D30`).
   - Confirm payment denominator & unit per project (`下方了` v41: `payment / 100`, token consumption included, vouchers excluded; `暴弹飞射` v42: `payment` is NOT divided by 100).
2. **Sort & normalize daily lifecycle rows**:
   - Order strictly by lifecycle day (`日龄` `1..N`).
   - When comparing cross-game monetization (e.g., `步步` vs `下方了`), map raw categories into unified buckets:
     - `活动礼包` (`PayStoreActivity*` / `活动礼包` / `赛季礼包`)
     - `战令体系` (`PayStoreBattlePass*` / `常驻战令` / `限时战令`)
     - `弹窗/推送礼包` (`PayStorePopUp` / `事件礼包`)
     - `首充/签到/每日特惠` (`PayStoreFristSpec` / `PayStorePaySign` / `PayStoreOfferActivity1` / `首充礼包` / `七日目标`)
     - `特权卡/商城/常规限购` (`PayStoreMonthCard` / `PayStoreNormal` / `PayStoreMonthlyGift` / `PayStoreWeeklyGift` / `PayStoreDailyGift` / `PayStoreGem` / `商城礼包`)
     - `其他/玩法杂项` (remaining categories)
3. **Build Gantt Excel layout**:
   - Left sticky metadata columns (module / unified bucket / key metrics); right horizontal lifecycle-day grid (`D1..D30`).
   - Apply heatmap fills for active monetization intensity and highlight gaps/anomalies (red/green deltas) rather than writing subjective labels.
   - Keep numbers pure (`0.00%` for shares/retention, `0.0000` for LTV multipliers).
4. **Verify & deliver**:
   - Audit for zero formula errors, no missing unmapped categories, and no clipped headers.
   - Hand off to `excel-to-wecom-visual` for 2x Retina preview PNGs and in-place WeCom online sheet sync if requested.

## Reference Scripts (Historical)
- `build_gantt_diagnosis_excel.py` / `build_baodan_gantt_excel.py` (session `dcd0aaf1`).
