-- 验证 2（疑问2）：按同期累充档及核心光暗 C 获取状态观察后续留存和付费
--   D3 窗口仅输出一步两步：以 D3 活跃的清洗后角色为样本，按截至 D3 的累充和获取状态分组，输出 D14 留存、D4-D14 付费率与人均付费（元）。
--   D7 窗口输出下方了和一步两步：以 D7 活跃的清洗后角色为样本，按截至 D7 的累充和获取状态分组，输出 D14 留存、D8-D14 付费率与人均付费（元）。
--   兼容列名「后续窗口复购率」实际为组内后续有正向现金付费的角色占比，分母包括截至窗口日未付费的活跃角色。
-- 核心光暗C位定义：
--   一步两步（v22）：月神露西亚(34) / 万伏小蓝星(35) / 时空主温温(44)
--   下方了（v41）：月神嫦娥(4023) / 巫神瑶姬(5023)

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
xf_act AS (
    SELECT e."#account_id" AS account_id,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 2 THEN 1 ELSE 0 END) AS d2_l,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 3 THEN 1 ELSE 0 END) AS d3_l,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 7 THEN 1 ELSE 0 END) AS d7_l,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 14 THEN 1 ELSE 0 END) AS d14_l
    FROM ta.v_event_41 e INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'in_out_log' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-16'
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 IN (2, 3, 7, 14)
    GROUP BY 1
),
xf_pay AS (
    SELECT e."#account_id" AS account_id,
           SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 3 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS p_d1_3,
           SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 7 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS p_d1_7,
           SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 4 AND 14 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS p_d4_14,
           SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 8 AND 14 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS p_d8_14
    FROM ta.v_event_41 e INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'pay_log' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-16'
      AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
    GROUP BY 1
),
xf_clean AS (
    SELECT c.account_id, c.create_date,
           COALESCE(a.d3_l, 0) AS d3_l, COALESCE(a.d7_l, 0) AS d7_l, COALESCE(a.d14_l, 0) AS d14_l,
           COALESCE(p.p_d1_3, 0.0) AS p_d1_3, COALESCE(p.p_d1_7, 0.0) AS p_d1_7,
           COALESCE(p.p_d4_14, 0.0) AS p_d4_14, COALESCE(p.p_d8_14, 0.0) AS p_d8_14
    FROM xf_raw_cohort c
    INNER JOIN (
        SELECT e."#account_id" AS account_id,
               MAX(CASE WHEN DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 = 1 AND TRY_CAST(e.map_id AS BIGINT) = 3 THEN 1 ELSE 0 END) AS pass_1_3_d1,
               COUNT(DISTINCT CASE WHEN DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 BETWEEN 2 AND 7 THEN TRY_CAST(e.map_id AS BIGINT) END) AS d2_d7_pass
        FROM ta.v_event_41 e INNER JOIN xf_raw_cohort r ON e."#account_id" = r.account_id
        WHERE e."$part_event" = 'battle_result' AND e.domain = 'release'
          AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-09'
          AND TRY_CAST(e.battle_type AS BIGINT) = 1 AND TRY_CAST(e.battle_result AS DOUBLE) IN (1.0, 2.0)
          AND DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
        GROUP BY 1
    ) b ON c.account_id = b.account_id AND b.pass_1_3_d1 = 1
    LEFT JOIN xf_act a ON c.account_id = a.account_id
    LEFT JOIN xf_pay p ON c.account_id = p.account_id
    WHERE NOT (COALESCE(a.d2_l, 0) = 1 AND COALESCE(a.d7_l, 0) = 1 AND b.d2_d7_pass <= 3 AND COALESCE(p.p_d1_7, 0.0) = 0.0)
),
xf_hero_dim AS (
    SELECT TRY_CAST(heroid AS BIGINT) AS heroid, MAX(TRIM(CAST(heroname AS VARCHAR))) AS heroname
    FROM ta_ext.heroid_41 GROUP BY 1
),
xf_ld_flag AS (
    SELECT e."#account_id" AS account_id,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 3 THEN 1 ELSE 0 END) AS has_ld_d3,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 7 THEN 1 ELSE 0 END) AS has_ld_d7
    FROM ta.v_event_41 e INNER JOIN xf_clean c ON e."#account_id" = c.account_id
    LEFT JOIN xf_hero_dim h1 ON TRY_CAST(e.role_id AS BIGINT) = h1.heroid
    LEFT JOIN xf_hero_dim h2 ON TRIM(CAST(e.role_id AS VARCHAR)) = h2.heroname
    WHERE e."$part_event" IN ('role_obtain_log', 'role_upstar_log') AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-09'
      AND COALESCE(h1.heroid, h2.heroid) IN (4023, 5023)
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
    GROUP BY 1
),
xf_win_b AS (
    SELECT '1_下方了_D7活跃对照' AS grp_name,
           CASE WHEN c.p_d1_7 = 0.0 THEN '0_免费(0)' WHEN c.p_d1_7 <= 100.0 THEN '1_微小R(0-100]'
                WHEN c.p_d1_7 <= 500.0 THEN '2_中R(100-500]' ELSE '3_大超R(>500)' END AS r_tier,
           CASE WHEN COALESCE(l.has_ld_d7, 0) = 1 THEN '1_已拿核心光暗C' ELSE '0_未拿核心光暗C' END AS ld_grp,
           COUNT(*) AS base_roles,
           ROUND(AVG(c.d14_l), 4) AS d14_ret,
           ROUND(AVG(CASE WHEN c.p_d8_14 > 0.0 THEN 1.0 ELSE 0.0 END), 4) AS post_pay_rate,
           ROUND(AVG(c.p_d8_14), 2) AS post_arpu
    FROM xf_clean c LEFT JOIN xf_ld_flag l ON c.account_id = l.account_id
    WHERE c.d7_l = 1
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
bb_act AS (
    SELECT e."#account_id" AS account_id,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 2 THEN 1 ELSE 0 END) AS d2_l,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 3 THEN 1 ELSE 0 END) AS d3_l,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 7 THEN 1 ELSE 0 END) AS d7_l,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 14 THEN 1 ELSE 0 END) AS d14_l
    FROM ta.v_event_22 e INNER JOIN bb_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'log_in_out' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-13'
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 IN (2, 3, 7, 14)
    GROUP BY 1
),
bb_pay AS (
    SELECT e."#account_id" AS account_id,
           SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 3 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS p_d1_3,
           SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 7 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS p_d1_7,
           SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 4 AND 14 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS p_d4_14,
           SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 8 AND 14 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS p_d8_14
    FROM ta.v_event_22 e INNER JOIN bb_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'pay_log' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-13'
      AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
    GROUP BY 1
),
bb_clean AS (
    SELECT c.account_id, c.create_date,
           COALESCE(a.d3_l, 0) AS d3_l, COALESCE(a.d7_l, 0) AS d7_l, COALESCE(a.d14_l, 0) AS d14_l,
           COALESCE(p.p_d1_3, 0.0) AS p_d1_3, COALESCE(p.p_d1_7, 0.0) AS p_d1_7,
           COALESCE(p.p_d4_14, 0.0) AS p_d4_14, COALESCE(p.p_d8_14, 0.0) AS p_d8_14
    FROM bb_raw_cohort c
    INNER JOIN (
        SELECT e."#account_id" AS account_id,
               MAX(CASE WHEN DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 = 1 AND TRY_CAST(e.map_id AS BIGINT) = 103 THEN 1 ELSE 0 END) AS pass_1_3_d1,
               COUNT(DISTINCT CASE WHEN DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 BETWEEN 2 AND 7 THEN TRY_CAST(e.map_id AS BIGINT) END) AS d2_d7_pass
        FROM ta.v_event_22 e INNER JOIN bb_raw_cohort r ON e."#account_id" = r.account_id
        WHERE e."$part_event" = 'battle_result' AND e.domain = 'release'
          AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-06'
          AND CAST(e.battle_type AS VARCHAR) IN ('1', 'BattleSection') AND TRY_CAST(e.battle_result AS DOUBLE) IN (1.0, 2.0)
          AND DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
        GROUP BY 1
    ) b ON c.account_id = b.account_id AND b.pass_1_3_d1 = 1
    LEFT JOIN bb_act a ON c.account_id = a.account_id
    LEFT JOIN bb_pay p ON c.account_id = p.account_id
    WHERE NOT (COALESCE(a.d2_l, 0) = 1 AND COALESCE(a.d7_l, 0) = 1 AND b.d2_d7_pass <= 3 AND COALESCE(p.p_d1_7, 0.0) = 0.0)
),
bb_ld_flag AS (
    SELECT e."#account_id" AS account_id,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 3 THEN 1 ELSE 0 END) AS has_ld_d3,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 <= 7 THEN 1 ELSE 0 END) AS has_ld_d7
    FROM ta.v_event_22 e INNER JOIN bb_clean c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'battle_log' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-06'
      AND CAST(e.battle_type AS VARCHAR) IN ('1', 'BattleSection')
      AND CAST(TRY_CAST(e.hero_id AS DOUBLE) AS BIGINT) IN (34, 35, 44)
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
    GROUP BY 1
),
bb_win_a AS (
    SELECT '2_一步两步_D3活跃对照' AS grp_name,
           CASE WHEN c.p_d1_3 = 0.0 THEN '0_免费(0)' WHEN c.p_d1_3 <= 100.0 THEN '1_微小R(0-100]'
                WHEN c.p_d1_3 <= 500.0 THEN '2_中R(100-500]' ELSE '3_大超R(>500)' END AS r_tier,
           CASE WHEN COALESCE(l.has_ld_d3, 0) = 1 THEN '1_已拿核心光暗C' ELSE '0_未拿核心光暗C' END AS ld_grp,
           COUNT(*) AS base_roles,
           ROUND(AVG(c.d14_l), 4) AS d14_ret,
           ROUND(AVG(CASE WHEN c.p_d4_14 > 0.0 THEN 1.0 ELSE 0.0 END), 4) AS post_pay_rate,
           ROUND(AVG(c.p_d4_14), 2) AS post_arpu
    FROM bb_clean c LEFT JOIN bb_ld_flag l ON c.account_id = l.account_id
    WHERE c.d3_l = 1
    GROUP BY 1, 2, 3
),
bb_win_b AS (
    SELECT '3_一步两步_D7活跃对照' AS grp_name,
           CASE WHEN c.p_d1_7 = 0.0 THEN '0_免费(0)' WHEN c.p_d1_7 <= 100.0 THEN '1_微小R(0-100]'
                WHEN c.p_d1_7 <= 500.0 THEN '2_中R(100-500]' ELSE '3_大超R(>500)' END AS r_tier,
           CASE WHEN COALESCE(l.has_ld_d7, 0) = 1 THEN '1_已拿核心光暗C' ELSE '0_未拿核心光暗C' END AS ld_grp,
           COUNT(*) AS base_roles,
           ROUND(AVG(c.d14_l), 4) AS d14_ret,
           ROUND(AVG(CASE WHEN c.p_d8_14 > 0.0 THEN 1.0 ELSE 0.0 END), 4) AS post_pay_rate,
           ROUND(AVG(c.p_d8_14), 2) AS post_arpu
    FROM bb_clean c LEFT JOIN bb_ld_flag l ON c.account_id = l.account_id
    WHERE c.d7_l = 1
    GROUP BY 1, 2, 3
)

SELECT grp_name AS "对照窗口", r_tier AS "同期累充R档", ld_grp AS "光暗核心C获取状态",
       base_roles AS "窗口活跃人数", d14_ret AS "D14留存率(相对窗口)",
       post_pay_rate AS "后续窗口复购率", post_arpu AS "后续窗口人均付费(元)"
FROM (SELECT * FROM xf_win_b UNION ALL SELECT * FROM bb_win_a UNION ALL SELECT * FROM bb_win_b) t
ORDER BY "对照窗口" ASC, "同期累充R档" ASC, "光暗核心C获取状态" ASC
