---
name: hero-upstar-progression
description: >-
  Use this skill when analyzing hero or artifact star-up progression,
  star-tier percentile distributions, D1-D35 upgrade pacing, or star-stone
  consumption bottlenecks on ThinkingData project 41 (下方了).
---

# Hero & Artifact Star-Up Progression Skill (`下方了` v41)

## Critical Field Pitfalls (Must Check Every Time)
- **Hero `role_id` dual format**: In `role_obtain_log` / `role_upstar_log` / `role_back_star_log` / `role_lost_log`, `role_id` may contain either a Chinese hero name OR a numeric `heroid`. Always join `ta_ext.heroid_41` using **both** numeric ID (`cast(try_cast(role_id AS double) AS bigint)`) and trimmed name (`trim(cast(role_id AS varchar))`).
- **Artifact star bug (`nstar` is broken)**: `role_art_upstar_log.nstar` logs artifact *level*, NOT star. Always compute post-upgrade star as `cast(try_cast(ostar AS double) AS int) + 1` (`-1 -> 0★`, `4 -> 5★`, `9 -> 10★`, `14 -> 15★`, `19 -> 20★`, `29 -> 30★`).
- **Artifact state reconstruction**: Union `role_art_upstar_log` (`ostar + 1`) with `role_art_back_star_log` (`-1`, unactivated), then take `max_by(state_star, "#event_time")` per `(#user_id, ins_id)`.
- **12.21 skill thresholds**: Lowering star-stone cost for 10★/20★ to old 5★/15★ values did NOT move skill unlock thresholds — always evaluate **`≥10★ / ≥20★ / ≥30★`**, never `≥5★`.
- **Net star-stone consumption**: In `item_log` (`item_id IN (1000105, 1000106)`), always net out resets: **`change_reason = 791` (升星消耗) minus `change_reason = 793` (重置星级返还)**. Note `ta_ext.change_reason_41` ID column is misspelled **`change_reson`**.

## Standard Analysis Steps
1. Cohort strictly by server open date (`server_open_time`) and exclude internal recharge `cohort_20260705_114557`.
2. Stratify early-day artifact progression starting at **`D1`** by **dynamic VIP** (`vip_change_log` max level as of obs day: `V0 / V1-V3 / V4-V6 / V7+`).
3. Measure both **participation rate**, **net star-stone per active user**, **`≥10★/≥20★/≥30★` reach rate**, **hero count per user**, **artifact pay multiplier**, and **completed next-day/+3d retention** (`ev_date <= current_date - 2` for next-day).
4. Present ratios as `0~1` 4 decimals (`* 1e0`) in SQL and `2 位百分数` in ThinkingData `一维表`.

## Reference
- Canonical pitfalls: `knowledge/global/field_pitfalls.md`
- Active SQLs: `output/xiafangle_growth_artifact_open_day_v41.sql`, `output/xiafangle_growth_artifact_hero_tier_ret_v41.sql`
