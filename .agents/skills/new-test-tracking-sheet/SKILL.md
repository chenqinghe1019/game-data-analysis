---
name: new-test-tracking-sheet
description: >-
  Use this skill when auditing tracking events for new games or multi-test
  batches (e.g., 弯月勇者 1测~5测, 暴弹飞射), generating denoised payment item
  comparisons, or building daily test-period retention workbooks.
---

# New-Test Tracking & Denoised Payment Sheet Skill

## Workflow
1. **Verify project identity & tracking schema first**:
   - Check project ID and unit rules before writing SQL (e.g., `下方了` v41, `弯月勇者` v44, `步步` v22, `暴弹飞射` v42 where `payment` is NOT `/100`, `萝卜4` v37).
   - Confirm event names (`下方了` mainline start is `battle_star`; `暴弹飞射` is `battle_start`), `create_role_time` type, and whether `season` / `channel_id` exist.
2. **Multi-test batch comparison (`1测..5测`)**:
   - Compute per-`(测试期次, 开服天数)` total revenue denominator strictly from raw orders.
   - Roll up standard commercial checks (adjust names per game): `七日目标`, `付费签到基金`, `VIP礼包`, `弹出礼包`, `主线战令`, `活动/星际战令`, `首充`, `特权卡`.
   - Flag missing/untriggered events, suspicious zeros, or schema mismatches clearly in orange/red without fabricating estimates.
3. **Denoised payment & daily retention tables**:
   - Exclude internal/test accounts and vouchers; report cash vs token separately when applicable.
   - Leave incomplete future retention days blank (never `0`).
4. **Formatting & verification**:
   - Consistent palette (`2B78E4` blue base header, `ED7D31` orange highlight header, `FFF8E7` light highlight fill, `Microsoft YaHei`).
   - Cross-check sum of payment categories against total test-batch revenue (`diff < 0.01`).

## Reference Scripts (Historical)
- `build_tracking_xlsx.py` / `build_denoised_payment_xlsx.py` / `build_retention_xlsx.py` (sessions `b97679b4`, `214ff01a`).
