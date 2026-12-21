-- 定位 1（分R档主线关卡深度体验）：下方了（26.11.23-12.03）vs 一步两步（24.10.01-10.31）
-- 口径：清洗后有效角色（首日过1-3 + 剔除初始号），按 D7 累计纯现金充值分 4 档：
--   0_免费(0) / 1_微小R(0-100] / 2_中R(100-500] / 3_大超R(>500)
-- 按主线 3-30 关（为方便聚焦对比，同时按 6 个关键关卡段聚合 + 保留核心单关，先输出 3-30 关 × 4 档全量，确保不丢任何卡点）
-- 核心指标：进入人数、通关率、跳关率、人均结算次数、人均失败次数、重复挑战率(>=2次)、正常通关平均时长(秒)、本关停留流失率、通关次日留存率

WITH
-- ==================== 1. 下方了（v41） ====================
xf_internal_users AS (
    SELECT DISTINCT "#user_id" AS user_id
    FROM ta.user_result_cluster_41
    WHERE cluster_name = 'cohort_20260705_114557'
      AND "#user_id" IS NOT NULL
),
xf_raw_cohort AS (
    SELECT u."#account_id" AS account_id, MIN(DATE(u.create_role_time)) AS create_date
    FROM ta.v_user_41 u
    LEFT JOIN xf_internal_users i ON u."#user_id" = i.user_id
    WHERE u.domain = 'release'
      AND u."#account_id" IS NOT NULL
      AND u.create_role_time IS NOT NULL
      AND i.user_id IS NULL
    GROUP BY u."#account_id"
    HAVING MIN(DATE(u.create_role_time)) BETWEEN DATE '2026-11-23' AND DATE '2026-12-03'
),
xf_act_raw AS (
    SELECT e."#account_id" AS account_id, DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS day_n
    FROM ta.v_event_41 e INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'in_out_log' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-16'
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
    GROUP BY 1, 2
),
xf_pay_d7 AS (
    SELECT e."#account_id" AS account_id, SUM(COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0) AS d7_pay
    FROM ta.v_event_41 e INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'pay_log' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-09'
      AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
    GROUP BY 1
),
xf_battle_raw AS (
    SELECT e."#account_id" AS account_id,
           DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS day_n,
           TRY_CAST(e.map_id AS BIGINT) AS stage_seq,
           TRY_CAST(e.battle_result AS DOUBLE) AS res,
           TRY_CAST(e.duration AS DOUBLE) AS dur
    FROM ta.v_event_41 e INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'battle_result' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-16'
      AND TRY_CAST(e.battle_type AS BIGINT) = 1
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
),
xf_clean_cohort AS (
    SELECT b.account_id,
           CASE
               WHEN COALESCE(p.d7_pay, 0.0) = 0.0 THEN '0_免费(0)'
               WHEN p.d7_pay <= 100.0 THEN '1_微小R(0-100]'
               WHEN p.d7_pay <= 500.0 THEN '2_中R(100-500]'
               ELSE '3_大超R(>500)'
           END AS r_tier
    FROM (
        SELECT account_id,
               MAX(CASE WHEN day_n = 1 AND stage_seq = 3 AND res IN (1.0, 2.0) THEN 1 ELSE 0 END) AS pass_1_3_d1,
               COUNT(DISTINCT CASE WHEN day_n BETWEEN 2 AND 7 AND res IN (1.0, 2.0) THEN stage_seq END) AS d2_d7_pass
        FROM xf_battle_raw WHERE day_n BETWEEN 1 AND 7 GROUP BY 1
    ) b
    LEFT JOIN (
        SELECT account_id,
               MAX(CASE WHEN day_n = 2 THEN 1 ELSE 0 END) AS d2_l,
               MAX(CASE WHEN day_n = 7 THEN 1 ELSE 0 END) AS d7_l
        FROM xf_act_raw WHERE day_n IN (2, 7) GROUP BY 1
    ) a ON b.account_id = a.account_id
    LEFT JOIN xf_pay_d7 p ON b.account_id = p.account_id
    WHERE b.pass_1_3_d1 = 1
      AND NOT (COALESCE(a.d2_l, 0) = 1 AND COALESCE(a.d7_l, 0) = 1 AND b.d2_d7_pass <= 3 AND COALESCE(p.d7_pay, 0.0) = 0.0)
),
xf_stage_u AS (
    SELECT c.r_tier, r.account_id, r.stage_seq,
           COUNT(*) AS total_cnt,
           SUM(CASE WHEN r.res = 0.0 THEN 1 ELSE 0 END) AS fail_cnt,
           MAX(CASE WHEN r.res IN (1.0, 2.0) THEN 1 ELSE 0 END) AS is_pass,
           MAX(CASE WHEN r.res = 2.0 OR (r.res = 1.0 AND COALESCE(r.dur, -1.0) = 0.0) THEN 1 ELSE 0 END) AS is_skip,
           AVG(CASE WHEN r.res = 1.0 AND r.dur > 0.0 AND r.dur <= 1800.0 THEN r.dur END) AS avg_win_dur,
           MIN(CASE WHEN r.res IN (1.0, 2.0) THEN r.day_n END) AS first_pass_day
    FROM xf_battle_raw r INNER JOIN xf_clean_cohort c ON r.account_id = c.account_id
    WHERE r.stage_seq BETWEEN 3 AND 30
    GROUP BY 1, 2, 3
),
xf_max_st AS (
    SELECT account_id, MAX(stage_seq) AS max_stage FROM xf_stage_u GROUP BY 1
),
xf_agg AS (
    SELECT '1_下方了_清洗后' AS grp_name, u.r_tier, u.stage_seq,
           COUNT(DISTINCT u.account_id) AS enter_roles,
           SUM(u.is_pass) AS pass_roles,
           SUM(u.is_skip) AS skip_roles,
           SUM(u.total_cnt) AS sum_battles,
           SUM(u.fail_cnt) AS sum_fails,
           SUM(CASE WHEN u.total_cnt >= 2 THEN 1 ELSE 0 END) AS retry_roles,
           AVG(u.avg_win_dur) AS avg_win_dur,
           SUM(CASE WHEN m.max_stage = u.stage_seq THEN 1 ELSE 0 END) AS stay_roles,
           COUNT(DISTINCT CASE WHEN u.first_pass_day BETWEEN 1 AND 13 THEN u.account_id END) AS next_base,
           COUNT(DISTINCT CASE WHEN u.first_pass_day BETWEEN 1 AND 13 AND a.account_id IS NOT NULL THEN u.account_id END) AS next_ret
    FROM xf_stage_u u
    INNER JOIN xf_max_st m ON u.account_id = m.account_id
    LEFT JOIN xf_act_raw a ON u.account_id = a.account_id AND a.day_n = u.first_pass_day + 1
    GROUP BY 1, 2, 3
),

-- ==================== 2. 一步两步（v22） ====================
bb_raw_cohort AS (
    SELECT "#account_id" AS account_id, MIN(DATE(FROM_UNIXTIME(create_role_time))) AS create_date
    FROM ta.v_user_22
    WHERE domain = 'release' AND "#account_id" IS NOT NULL AND create_role_time IS NOT NULL
    GROUP BY "#account_id"
    HAVING MIN(DATE(FROM_UNIXTIME(create_role_time))) BETWEEN DATE '2024-10-01' AND DATE '2024-10-31'
),
bb_act_raw AS (
    SELECT e."#account_id" AS account_id, DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS day_n
    FROM ta.v_event_22 e INNER JOIN bb_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'log_in_out' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-13'
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
    GROUP BY 1, 2
),
bb_pay_d7 AS (
    SELECT e."#account_id" AS account_id, SUM(COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0) AS d7_pay
    FROM ta.v_event_22 e INNER JOIN bb_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'pay_log' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-06'
      AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
    GROUP BY 1
),
bb_battle_raw AS (
    SELECT e."#account_id" AS account_id,
           DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS day_n,
           CAST((FLOOR(TRY_CAST(e.map_id AS BIGINT) / 100) - 1) * 3 + MOD(TRY_CAST(e.map_id AS BIGINT), 100) AS BIGINT) AS stage_seq,
           TRY_CAST(e.battle_result AS DOUBLE) AS res,
           TRY_CAST(e.battle_time AS DOUBLE) AS dur
    FROM ta.v_event_22 e INNER JOIN bb_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'battle_result' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-13'
      AND CAST(e.battle_type AS VARCHAR) IN ('1', 'BattleSection')
      AND TRY_CAST(e.map_id AS BIGINT) >= 101
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
),
bb_clean_cohort AS (
    SELECT b.account_id,
           CASE
               WHEN COALESCE(p.d7_pay, 0.0) = 0.0 THEN '0_免费(0)'
               WHEN p.d7_pay <= 100.0 THEN '1_微小R(0-100]'
               WHEN p.d7_pay <= 500.0 THEN '2_中R(100-500]'
               ELSE '3_大超R(>500)'
           END AS r_tier
    FROM (
        SELECT account_id,
               MAX(CASE WHEN day_n = 1 AND stage_seq = 3 AND res IN (1.0, 2.0) THEN 1 ELSE 0 END) AS pass_1_3_d1,
               COUNT(DISTINCT CASE WHEN day_n BETWEEN 2 AND 7 AND res IN (1.0, 2.0) THEN stage_seq END) AS d2_d7_pass
        FROM bb_battle_raw WHERE day_n BETWEEN 1 AND 7 GROUP BY 1
    ) b
    LEFT JOIN (
        SELECT account_id,
               MAX(CASE WHEN day_n = 2 THEN 1 ELSE 0 END) AS d2_l,
               MAX(CASE WHEN day_n = 7 THEN 1 ELSE 0 END) AS d7_l
        FROM bb_act_raw WHERE day_n IN (2, 7) GROUP BY 1
    ) a ON b.account_id = a.account_id
    LEFT JOIN bb_pay_d7 p ON b.account_id = p.account_id
    WHERE b.pass_1_3_d1 = 1
      AND NOT (COALESCE(a.d2_l, 0) = 1 AND COALESCE(a.d7_l, 0) = 1 AND b.d2_d7_pass <= 3 AND COALESCE(p.d7_pay, 0.0) = 0.0)
),
bb_stage_u AS (
    SELECT c.r_tier, r.account_id, r.stage_seq,
           COUNT(*) AS total_cnt,
           SUM(CASE WHEN r.res = 0.0 THEN 1 ELSE 0 END) AS fail_cnt,
           MAX(CASE WHEN r.res IN (1.0, 2.0) THEN 1 ELSE 0 END) AS is_pass,
           MAX(CASE WHEN r.res = 2.0 THEN 1 ELSE 0 END) AS is_skip,
           AVG(CASE WHEN r.res = 1.0 AND r.dur > 0.0 AND r.dur <= 1800.0 THEN r.dur END) AS avg_win_dur,
           MIN(CASE WHEN r.res IN (1.0, 2.0) THEN r.day_n END) AS first_pass_day
    FROM bb_battle_raw r INNER JOIN bb_clean_cohort c ON r.account_id = c.account_id
    WHERE r.stage_seq BETWEEN 3 AND 30
    GROUP BY 1, 2, 3
),
bb_max_st AS (
    SELECT account_id, MAX(stage_seq) AS max_stage FROM bb_stage_u GROUP BY 1
),
bb_agg AS (
    SELECT '2_一步两步_清洗后' AS grp_name, u.r_tier, u.stage_seq,
           COUNT(DISTINCT u.account_id) AS enter_roles,
           SUM(u.is_pass) AS pass_roles,
           SUM(u.is_skip) AS skip_roles,
           SUM(u.total_cnt) AS sum_battles,
           SUM(u.fail_cnt) AS sum_fails,
           SUM(CASE WHEN u.total_cnt >= 2 THEN 1 ELSE 0 END) AS retry_roles,
           AVG(u.avg_win_dur) AS avg_win_dur,
           SUM(CASE WHEN m.max_stage = u.stage_seq THEN 1 ELSE 0 END) AS stay_roles,
           COUNT(DISTINCT CASE WHEN u.first_pass_day BETWEEN 1 AND 13 THEN u.account_id END) AS next_base,
           COUNT(DISTINCT CASE WHEN u.first_pass_day BETWEEN 1 AND 13 AND a.account_id IS NOT NULL THEN u.account_id END) AS next_ret
    FROM bb_stage_u u
    INNER JOIN bb_max_st m ON u.account_id = m.account_id
    LEFT JOIN bb_act_raw a ON u.account_id = a.account_id AND a.day_n = u.first_pass_day + 1
    GROUP BY 1, 2, 3
),

all_agg AS (SELECT * FROM xf_agg UNION ALL SELECT * FROM bb_agg)
SELECT
    grp_name AS "对比组",
    r_tier AS "D7累充R档",
    stage_seq AS "对齐关卡号",
    CONCAT(CAST(FLOOR((stage_seq - 1) / 3) + 1 AS VARCHAR), '-', CAST(MOD(stage_seq - 1, 3) + 1 AS VARCHAR)) AS "章节关",
    enter_roles AS "进入人数",
    ROUND(pass_roles * 1.0000 / NULLIF(enter_roles, 0), 4) AS "人数通关率",
    ROUND(skip_roles * 1.0000 / NULLIF(enter_roles, 0), 4) AS "跳关率",
    ROUND(sum_battles * 1.00 / NULLIF(enter_roles, 0), 2) AS "人均结算次数",
    ROUND(sum_fails * 1.00 / NULLIF(enter_roles, 0), 2) AS "人均失败次数",
    ROUND(retry_roles * 1.0000 / NULLIF(enter_roles, 0), 4) AS "重复挑战率",
    ROUND(avg_win_dur, 1) AS "正常通关均时长(秒)",
    ROUND(stay_roles * 1.0000 / NULLIF(enter_roles, 0), 4) AS "本关停留流失率",
    ROUND(next_ret * 1.0000 / NULLIF(next_base, 0), 4) AS "通关次日留存率"
FROM all_agg
ORDER BY "对比组" ASC, "D7累充R档" ASC, "对齐关卡号" ASC
