-- Step 6（下方了肉鸽配置表深度分析）：基于 t_s_skill_rouge 编码规则
--   技能组ID 前4位 = 所属英雄ID，第5位 = 技能阶段（1=基础 / 2=进阶 / 3=6级大招）
--   按 (account_id, battle_uid) 精确还原单局真实肉鸽次数、单局涉及英雄数、单局Top1英雄集中度与6级大招解锁局占比
--   按 关卡段 × D14累计付费状态（免费 vs 付费）拆解

WITH
xf_raw_cohort AS (
    SELECT "#account_id" AS account_id, MIN(DATE(create_role_time)) AS create_date
    FROM ta.v_user_41
    WHERE domain = 'release' AND "#account_id" IS NOT NULL AND create_role_time IS NOT NULL
    GROUP BY "#account_id"
    HAVING MIN(DATE(create_role_time)) BETWEEN DATE '2026-11-23' AND DATE '2026-12-03'
),
xf_battle_d1_d7 AS (
    SELECT e."#account_id" AS account_id,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 1 AND TRY_CAST(e.map_id AS BIGINT) = 3 THEN 1 ELSE 0 END) AS pass_1_3_d1,
           COUNT(DISTINCT CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 2 AND 7 THEN TRY_CAST(e.map_id AS BIGINT) END) AS d2_d7_pass
    FROM ta.v_event_41 e INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'battle_result' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-09'
      AND TRY_CAST(e.battle_type AS BIGINT) = 1 AND TRY_CAST(e.battle_result AS DOUBLE) IN (1.0, 2.0)
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
    GROUP BY 1
),
xf_act_d2_d7 AS (
    SELECT e."#account_id" AS account_id,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 2 THEN 1 ELSE 0 END) AS d2_l,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 7 THEN 1 ELSE 0 END) AS d7_l
    FROM ta.v_event_41 e INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'in_out_log' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-09'
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 IN (2, 7)
    GROUP BY 1
),
xf_pay_d1_d14 AS (
    SELECT e."#account_id" AS account_id,
           SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 7 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS pay_d7,
           SUM(COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0) AS pay_d14
    FROM ta.v_event_41 e INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'pay_log' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-16'
      AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
    GROUP BY 1
),
xf_clean_cohort AS (
    SELECT c.account_id, c.create_date,
           CASE WHEN COALESCE(p.pay_d14, 0.0) > 0.0 THEN '2_付费用户' ELSE '1_免费用户' END AS pay_grp
    FROM xf_raw_cohort c
    INNER JOIN xf_battle_d1_d7 b ON c.account_id = b.account_id AND b.pass_1_3_d1 = 1
    LEFT JOIN xf_act_d2_d7 a ON c.account_id = a.account_id
    LEFT JOIN xf_pay_d1_d14 p ON c.account_id = p.account_id
    WHERE NOT (COALESCE(a.d2_l, 0) = 1 AND COALESCE(a.d7_l, 0) = 1 AND b.d2_d7_pass <= 3 AND COALESCE(p.pay_d7, 0.0) = 0.0)
),
xf_rogue_unnest AS (
    SELECT
        c.pay_grp,
        CASE
            WHEN TRY_CAST(e.map_id AS BIGINT) BETWEEN 3 AND 5 THEN '1_03-05关(1-3~2-2)'
            WHEN TRY_CAST(e.map_id AS BIGINT) BETWEEN 6 AND 10 THEN '2_06-10关(2-3~4-1)'
            WHEN TRY_CAST(e.map_id AS BIGINT) BETWEEN 11 AND 15 THEN '3_11-15关(4-2~5-3)'
            WHEN TRY_CAST(e.map_id AS BIGINT) BETWEEN 16 AND 20 THEN '4_16-20关(6-1~7-2)'
            WHEN TRY_CAST(e.map_id AS BIGINT) BETWEEN 21 AND 30 THEN '5_21-30关(7-3~10-3)'
        END AS stage_band,
        e."#account_id" AS account_id,
        CAST(e.battle_uid AS VARCHAR) AS battle_uid,
        SUBSTR(TRIM(sk), 1, 4) AS hero_prefix,
        SUBSTR(TRIM(sk), 5, 1) AS skill_tier
    FROM ta.v_event_41 e
    INNER JOIN xf_clean_cohort c ON e."#account_id" = c.account_id
    CROSS JOIN UNNEST(e.skill_chosen) AS t(sk)
    WHERE e."$part_event" = 'rougue_skill'
      AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-16'
      AND TRY_CAST(e.battle_type AS BIGINT) = 1
      AND TRY_CAST(e.map_id AS BIGINT) BETWEEN 3 AND 30
      AND e.battle_uid IS NOT NULL
      AND e.skill_chosen IS NOT NULL
      AND LENGTH(TRIM(sk)) = 8
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
),
battle_hero_cnt AS (
    SELECT
        pay_grp, stage_band, account_id, battle_uid, hero_prefix,
        COUNT(*) AS hero_picks,
        MAX(CASE WHEN skill_tier = '3' THEN 1 ELSE 0 END) AS has_ult
    FROM xf_rogue_unnest
    GROUP BY 1, 2, 3, 4, 5
),
battle_summary AS (
    SELECT
        pay_grp, stage_band, account_id, battle_uid,
        SUM(hero_picks) AS total_picks,
        COUNT(DISTINCT hero_prefix) AS hero_cnt,
        MAX(hero_picks) * 1.0 / NULLIF(SUM(hero_picks), 0) AS top1_hero_conc,
        MAX(has_ult) AS has_ult_battle
    FROM battle_hero_cnt
    GROUP BY 1, 2, 3, 4
)
SELECT
    pay_grp AS "付费分层",
    stage_band AS "关卡段",
    COUNT(*) AS "真实有效局数",
    ROUND(AVG(total_picks), 2) AS "单局肉鸽次数均值",
    ROUND(APPROX_PERCENTILE(total_picks, 0.50), 1) AS "单局肉鸽P50",
    ROUND(APPROX_PERCENTILE(total_picks, 0.90), 1) AS "单局肉鸽P90",
    ROUND(AVG(hero_cnt), 2) AS "单局涉及英雄数均值",
    ROUND(AVG(top1_hero_conc), 4) AS "单局Top1英雄集中度",
    ROUND(AVG(has_ult_battle), 4) AS "6级大招解锁局占比"
FROM battle_summary
GROUP BY 1, 2
ORDER BY "付费分层" ASC, "关卡段" ASC
