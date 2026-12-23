---
name: popup-pack-crossgame-audit
description: >-
  Use this skill when auditing push/popup gift pack configs, verifying live
  SKU contents against item_log, bucketing packs by price tier, or comparing
  monetization pack structures across games (e.g., 下方了 vs 步步).
---

# Popup Pack Audit & Cross-Game Comparison Skill

## Critical Rules
- **Verify actual granted items**: Never assume bundle contents from store display names or `product_type_two` alone (e.g., `乐园优惠/钜惠` packs actually grant event items, not source crystals). When config sheets are missing or ambiguous, join `pay_log` to same-second `item_log` / `money_log`.
- **Actual consumption payment grain**:
  - `一步两步` (v22): raw popup type is `PayStorePopUp`; voucher purchase is `PayStoreVoucher`; voucher redemption is `pay_log.change_reason = 5` with `payment = 0` (restore unit value via median cash price by `product_id`).
  - `下方了` (v41): cash-first + token consumption (`payment/100` or `token_payment/100`), exclude `product_type_two = '代金券'` and non-diamond direct top-ups; watch for static `price` misalignment in `ta_ext.product_id_name_41` (prefer `ROUND(pay_amt, 2)` from orders).

## Workflow
1. **Normalize pack families & price tiers**: Group numbered series (e.g., `冰川礼包(1~9)`) and bucket orders into clear price tiers (`1-30元 低价破冰`, `45元 中低打包`, `60-128元 主力档`, `128+ 高档`).
2. **Build two-view diagnostic workbook** (via `scripts/xlsx_diagnosis_kit.py`):
   - **View 1**: Executive side-by-side summary (trigger timing, price tier revenue share, LTV multiplier contribution, key structural gaps).
   - **View 2**: Full SKU/family detail with actual granted items verified against `item_log`.
3. **Highlight actionable gaps**: Compare `D1-D30` mature cohorts on equivalent maturity days; flag missing price tiers, duplicate triggers, or zero-order high tiers (`128+`).
4. **Deliver**: Audit formulas/totals and optionally run `excel-to-wecom-visual` for 2x PNGs & WeCom sync.

## Reference Scripts (Historical)
- `parse_bubu_popup.py`, `parse_xiafangle_popup.py`, `compare_popup_configs.py`, `build_push_pack_report.py`, `live_sku_check.py` (sessions `2cb25040`, `56c424f2`).
