-- 验证 1（疑问1）：同付费档位下，中大超R 是只玩跳关还是推得太平没卡点？同档位谁推图更深？
-- 口径：清洗后有效角色（首日过1-3 + 剔除初始号，下方了剔内充 cohort_20260705_114557），按 D7 累计纯现金充值分 4 档
-- 指标：D1/D3/D7/D14 最高通关对齐关卡号(均值/P50/P75/P90)、D1-D14 总通关关数、跳关占比、非跳关手打关人均失败次数、遭遇卡关(任一关失败>=2次)角色占比

WITH
xf_internal_users AS (
    SELECT DISTINCT "#user_id" AS user_id
    FROM ta.user_result_cluster_41
    WHERE cluster_name = 'cohort_20260705_114557' AND "#user_id" IS NOT NULL
),
xf_raw_cohort AS (
    SELECT u."#account_id" AS account_id, MIN(DATE(u.create_role_time)) AS create_date
    FROM ta.v_user_41 u
    LEFT JOIN xf_internal_users i ON u."#user_id" = i.user_id
    WHERE u.domain = 'release' AND u."#account_id" IS NOT NULL AND u.create_role_time IS NOT NULL AND i.user_id IS NULL
    GROUP BY u."#account_id"
    HAVING MIN(DATE(u.create_role_time)) BETWEEN DATE '2026-11-23' AND DATE '2026-12-03'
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
      AND TRY_CAST(e.map_id AS BIGINT) >= 1
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
),
xf_clean_cohort AS (
    SELECT b.account_id,
           CASE WHEN COALESCE(p.d7_pay, 0.0) = 0.0 THEN '0_免费(0)' WHEN p.d7_pay <= 100.0 THEN '1_微小R(0-100]'
                WHEN p.d7_pay <= 500.0 THEN '2_中R(100-500]' ELSE '3_大超R(>500)' END AS r_tier
    FROM (
        SELECT account_id,
               MAX(CASE WHEN day_n = 1 AND stage_seq = 3 AND res IN (1.0, 2.0) THEN 1 ELSE 0 END) AS pass_1_3_d1,
               COUNT(DISTINCT CASE WHEN day_n BETWEEN 2 AND 7 AND res IN (1.0, 2.0) THEN stage_seq END) AS d2_d7_pass
        FROM xf_battle_raw WHERE day_n BETWEEN 1 AND 7 GROUP BY 1
    ) b
    LEFT JOIN (
        SELECT e."#account_id" AS account_id,
               MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 2 THEN 1 ELSE 0 END) AS d2_l,
               MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 7 THEN 1 ELSE 0 END) AS d7_l
        FROM ta.v_event_41 e INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
        WHERE e."$part_event" = 'in_out_log' AND e.domain = 'release'
          AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-09'
          AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 IN (2, 7)
        GROUP BY 1
    ) a ON b.account_id = a.account_id
    LEFT JOIN xf_pay_d7 p ON b.account_id = p.account_id
    WHERE b.pass_1_3_d1 = 1
      AND NOT (COALESCE(a.d2_l, 0) = 1 AND COALESCE(a.d7_l, 0) = 1 AND b.d2_d7_pass <= 3 AND COALESCE(p.d7_pay, 0.0) = 0.0)
),
xf_user_stage_fail AS (
    SELECT account_id, stage_seq,
           SUM(CASE WHEN res = 0.0 THEN 1 ELSE 0 END) AS fail_cnt,
           MAX(CASE WHEN res = 2.0 OR (res = 1.0 AND COALESCE(dur, -1.0) = 0.0) THEN 1 ELSE 0 END) AS is_skip,
           MAX(CASE WHEN res IN (1.0, 2.0) THEN 1 ELSE 0 END) AS is_pass
    FROM xf_battle_raw
    GROUP BY 1, 2
),
xf_user_stat AS (
    SELECT c.r_tier, c.account_id,
           MAX(CASE WHEN r.day_n <= 1 AND r.res IN (1.0, 2.0) THEN r.stage_seq END) AS max_d1,
           MAX(CASE WHEN r.day_n <= 3 AND r.res IN (1.0, 2.0) THEN r.stage_seq END) AS max_d3,
           MAX(CASE WHEN r.day_n <= 7 AND r.res IN (1.0, 2.0) THEN r.stage_seq END) AS max_d7,
           MAX(CASE WHEN r.day_n <= 14 AND r.res IN (1.0, 2.0) THEN r.stage_seq END) AS max_d14
    FROM xf_clean_cohort c
    LEFT JOIN xf_battle_raw r ON c.account_id = r.account_id
    GROUP BY 1, 2
),
xf_user_friction AS (
    SELECT c.r_tier, c.account_id,
           SUM(f.is_pass) AS pass_stages,
           SUM(CASE WHEN f.is_skip = 1 THEN 1 ELSE 0 END) AS skip_stages,
           SUM(CASE WHEN f.is_skip = 0 AND f.is_pass = 1 THEN 1 ELSE 0 END) AS manual_pass_stages,
           SUM(CASE WHEN f.is_skip = 0 THEN f.fail_cnt ELSE 0 END) AS manual_fails,
           MAX(CASE WHEN f.fail_cnt >= 2 THEN 1 ELSE 0 END) AS ever_stuck_2,
           MAX(CASE WHEN f.fail_cnt >= 5 THEN 1 ELSE 0 END) AS ever_stuck_5
    FROM xf_clean_cohort c
    LEFT JOIN xf_user_stage_fail f ON c.account_id = f.account_id
    GROUP BY 1, 2
),
xf_agg AS (
    SELECT '1_下方了_剔内充' AS grp_name, u.r_tier,
           COUNT(*) AS roles,
           ROUND(AVG(u.max_d1), 1) AS avg_d1, ROUND(APPROX_PERCENTILE(u.max_d1, 0.50), 1) AS p50_d1,
           ROUND(AVG(u.max_d3), 1) AS avg_d3, ROUND(APPROX_PERCENTILE(u.max_d3, 0.50), 1) AS p50_d3,
           ROUND(AVG(u.max_d7), 1) AS avg_d7, ROUND(APPROX_PERCENTILE(u.max_d7, 0.50), 1) AS p50_d7, ROUND(APPROX_PERCENTILE(u.max_d7, 0.75), 1) AS p75_d7,
           ROUND(AVG(u.max_d14), 1) AS avg_d14, ROUND(APPROX_PERCENTILE(u.max_d14, 0.50), 1) AS p50_d14, ROUND(APPROX_PERCENTILE(u.max_d14, 0.75), 1) AS p75_d14,
           ROUND(SUM(f.skip_stages) * 1.0000 / NULLIF(SUM(f.pass_stages), 0), 4) AS skip_share,
           ROUND(SUM(f.manual_fails) * 1.00 / NULLIF(SUM(f.manual_pass_stages), 0), 2) AS fail_per_manual_stage,
           ROUND(AVG(f.ever_stuck_2), 4) AS stuck2_rate,
           ROUND(AVG(f.ever_stuck_5), 4) AS stuck5_rate
    FROM xf_user_stat u INNER JOIN xf_user_friction f ON u.account_id = f.account_id
    GROUP BY 1, 2
),

-- ==================== 2. 一步两步（v22） ====================
bb_raw_cohort AS (
    SELECT "#account_id" AS account_id, MIN(DATE(FROM_UNIXTIME(create_role_time))) AS create_date
    FROM ta.v_user_22
    WHERE domain = 'release' AND "#account_id" IS NOT NULL AND create_role_time IS NOT NULL
    GROUP BY "#account_id"
    HAVING MIN(DATE(FROM_UNIXTIME(create_role_time))) BETWEEN DATE '2024-10-01' AND DATE '2024-10-31'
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
           TRY_CAST(e.battle_result AS DOUBLE) AS res
    FROM ta.v_event_22 e INNER JOIN bb_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'battle_result' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-13'
      AND CAST(e.battle_type AS VARCHAR) IN ('1', 'BattleSection')
      AND TRY_CAST(e.map_id AS BIGINT) >= 101
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
),
bb_clean_cohort AS (
    SELECT b.account_id,
           CASE WHEN COALESCE(p.d7_pay, 0.0) = 0.0 THEN '0_免费(0)' WHEN p.d7_pay <= 100.0 THEN '1_微小R(0-100]'
                WHEN p.d7_pay <= 500.0 THEN '2_中R(100-500]' ELSE '3_大超R(>500)' END AS r_tier
    FROM (
        SELECT account_id,
               MAX(CASE WHEN day_n = 1 AND stage_seq = 3 AND res IN (1.0, 2.0) THEN 1 ELSE 0 END) AS pass_1_3_d1,
               COUNT(DISTINCT CASE WHEN day_n BETWEEN 2 AND 7 AND res IN (1.0, 2.0) THEN stage_seq END) AS d2_d7_pass
        FROM bb_battle_raw WHERE day_n BETWEEN 1 AND 7 GROUP BY 1
    ) b
    LEFT JOIN (
        SELECT e."#account_id" AS account_id,
               MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 2 THEN 1 ELSE 0 END) AS d2_l,
               MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 7 THEN 1 ELSE 0 END) AS d7_l
        FROM ta.v_event_22 e INNER JOIN bb_raw_cohort c ON e."#account_id" = c.account_id
        WHERE e."$part_event" = 'log_in_out' AND e.domain = 'release'
          AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-06'
          AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 IN (2, 7)
        GROUP BY 1
    ) a ON b.account_id = a.account_id
    LEFT JOIN bb_pay_d7 p ON b.account_id = p.account_id
    WHERE b.pass_1_3_d1 = 1
      AND NOT (COALESCE(a.d2_l, 0) = 1 AND COALESCE(a.d7_l, 0) = 1 AND b.d2_d7_pass <= 3 AND COALESCE(p.d7_pay, 0.0) = 0.0)
),
bb_user_stage_fail AS (
    SELECT account_id, stage_seq,
           SUM(CASE WHEN res = 0.0 THEN 1 ELSE 0 END) AS fail_cnt,
           MAX(CASE WHEN res = 2.0 THEN 1 ELSE 0 END) AS is_skip,
           MAX(CASE WHEN res IN (1.0, 2.0) THEN 1 ELSE 0 END) AS is_pass
    FROM bb_battle_raw
    GROUP BY 1, 2
),
bb_user_stat AS (
    SELECT c.r_tier, c.account_id,
           MAX(CASE WHEN r.day_n <= 1 AND r.res IN (1.0, 2.0) THEN r.stage_seq END) AS max_d1,
           MAX(CASE WHEN r.day_n <= 3 AND r.res IN (1.0, 2.0) THEN r.stage_seq END) AS max_d3,
           MAX(CASE WHEN r.day_n <= 7 AND r.res IN (1.0, 2.0) THEN r.stage_seq END) AS max_d7,
           MAX(CASE WHEN r.day_n <= 14 AND r.res IN (1.0, 2.0) THEN r.stage_seq END) AS max_d14
    FROM bb_clean_cohort c
    LEFT JOIN bb_battle_raw r ON c.account_id = r.account_id
    GROUP BY 1, 2
),
bb_user_friction AS (
    SELECT c.r_tier, c.account_id,
           SUM(f.is_pass) AS pass_stages,
           SUM(CASE WHEN f.is_skip = 1 THEN 1 ELSE 0 END) AS skip_stages,
           SUM(CASE WHEN f.is_skip = 0 AND f.is_pass = 1 THEN 1 ELSE 0 END) AS manual_pass_stages,
           SUM(CASE WHEN f.is_skip = 0 THEN f.fail_cnt ELSE 0 END) AS manual_fails,
           MAX(CASE WHEN f.fail_cnt >= 2 THEN 1 ELSE 0 END) AS ever_stuck_2,
           MAX(CASE WHEN f.fail_cnt >= 5 THEN 1 ELSE 0 END) AS ever_stuck_5
    FROM bb_clean_cohort c
    LEFT JOIN bb_user_stage_fail f ON c.account_id = f.account_id
    GROUP BY 1, 2
),
bb_agg AS (
    SELECT '2_一步两步_清洗后' AS grp_name, u.r_tier,
           COUNT(*) AS roles,
           ROUND(AVG(u.max_d1), 1) AS avg_d1, ROUND(APPROX_PERCENTILE(u.max_d1, 0.50), 1) AS p50_d1,
           ROUND(AVG(u.max_d3), 1) AS avg_d3, ROUND(APPROX_PERCENTILE(u.max_d3, 0.50), 1) AS p50_d3,
           ROUND(AVG(u.max_d7), 1) AS avg_d7, ROUND(APPROX_PERCENTILE(u.max_d7, 0.50), 1) AS p50_d7, ROUND(APPROX_PERCENTILE(u.max_d7, 0.75), 1) AS p75_d7,
           ROUND(AVG(u.max_d14), 1) AS avg_d14, ROUND(APPROX_PERCENTILE(u.max_d14, 0.50), 1) AS p50_d14, ROUND(APPROX_PERCENTILE(u.max_d14, 0.75), 1) AS p75_d14,
           ROUND(SUM(f.skip_stages) * 1.0000 / NULLIF(SUM(f.pass_stages), 0), 4) AS skip_share,
           ROUND(SUM(f.manual_fails) * 1.00 / NULLIF(SUM(f.manual_pass_stages), 0), 2) AS fail_per_manual_stage,
           ROUND(AVG(f.ever_stuck_2), 4) AS stuck2_rate,
           ROUND(AVG(f.ever_stuck_5), 4) AS stuck5_rate
    FROM bb_user_stat u INNER JOIN bb_user_friction f ON u.account_id = f.account_id
    GROUP BY 1, 2
)

SELECT grp_name AS "对比组", r_tier AS "D7累充R档", roles AS "角色数",
       avg_d1 AS "D1均最高关", p50_d1 AS "D1_P50关",
       avg_d3 AS "D3均最高关", p50_d3 AS "D3_P50关",
       avg_d7 AS "D7均最高关", p50_d7 AS "D7_P50关", p75_d7 AS "D7_P75关",
       avg_d14 AS "D14均最高关", p50_d14 AS "D14_P50关", p75_d14 AS "D14_P75关",
       skip_share AS "总通关跳关占比", fail_per_manual_stage AS "手打关均失败次数",
       stuck2_rate AS "曾卡关(>=2败)占比", stuck5_rate AS "深度卡关(>=5败)占比"
FROM (SELECT * FROM xf_agg UNION ALL SELECT * FROM bb_agg) t
ORDER BY "D7累充R档" ASC, "对比组" ASC
