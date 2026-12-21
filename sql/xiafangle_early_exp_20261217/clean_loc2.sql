-- 定位 2（官方5层卡分类 + 主核钟馗vs托尔索 × 分D7累充R档 × 分天D1/D3/D7/D14）
-- 口径：清洗后有效角色（首日过1-3 + 剔除初始号），双边对齐官方5层卡分类（狗粮卡/三系传说/光暗传说/三系传说+/光暗传说+）并单列同生态位主核（判官钟馗 vs 托尔索）

WITH
nodes AS (SELECT d AS day_n FROM UNNEST(ARRAY[1, 3, 7, 14]) AS t(d)),
bb_hero_map(hero_id, card_tier) AS (
    VALUES
        (1, '1_狗粮卡'),
        (2, '2_三系传说'),
        (3, '4_三系传说+'),
        (4, '4_三系传说+'),
        (5, '2_三系传说'),
        (6, '2_三系传说'),
        (7, '1_狗粮卡'),
        (8, '1_狗粮卡'),
        (9, '2_三系传说'),
        (10, '2_三系传说'),
        (11, '1_狗粮卡'),
        (12, '2_三系传说'),
        (13, '2_三系传说'),
        (14, '4_三系传说+'),
        (15, '2_三系传说'),
        (16, '4_三系传说+'),
        (17, '1_狗粮卡'),
        (18, '1_狗粮卡'),
        (19, '2_三系传说'),
        (20, '2_三系传说'),
        (21, '1_狗粮卡'),
        (22, '4_三系传说+'),
        (23, '2_三系传说'),
        (24, '4_三系传说+'),
        (25, '2_三系传说'),
        (26, '2_三系传说'),
        (27, '1_狗粮卡'),
        (28, '1_狗粮卡'),
        (29, '2_三系传说'),
        (30, '2_三系传说'),
        (31, '1_狗粮卡'),
        (32, '3_光暗传说'),
        (33, '3_光暗传说'),
        (34, '5_光暗传说+'),
        (35, '5_光暗传说+'),
        (36, '5_光暗传说+'),
        (37, '1_狗粮卡'),
        (38, '3_光暗传说'),
        (39, '3_光暗传说'),
        (40, '1_狗粮卡'),
        (41, '1_狗粮卡'),
        (42, '5_光暗传说+'),
        (43, '5_光暗传说+'),
        (44, '5_光暗传说+'),
        (45, '3_光暗传说'),
        (46, '3_光暗传说'),
        (47, '1_狗粮卡'),
        (48, '3_光暗传说'),
        (49, '3_光暗传说'),
        (50, '1_狗粮卡'),
        (51, '4_三系传说+'),
        (52, '4_三系传说+'),
        (54, '4_三系传说+'),
        (55, '1_狗粮卡'),
        (57, '4_三系传说+'),
        (59, '5_光暗传说+'),
        (60, '1_狗粮卡'),
        (61, '4_三系传说+'),
        (71, '2_三系传说'),
        (72, '2_三系传说'),
        (73, '2_三系传说'),
        (74, '2_三系传说'),
        (75, '2_三系传说'),
        (76, '2_三系传说'),
        (77, '2_三系传说'),
        (81, '5_光暗传说+'),
        (82, '5_光暗传说+'),
        (83, '5_光暗传说+'),
        (84, '5_光暗传说+'),
        (91, '5_光暗传说+'),
        (92, '5_光暗传说+'),
        (93, '5_光暗传说+'),
        (94, '5_光暗传说+'),
        (95, '5_光暗传说+'),
        (96, '5_光暗传说+'),
        (102, '1_狗粮卡'),
        (112, '1_狗粮卡'),
        (122, '1_狗粮卡'),
        (132, '1_狗粮卡'),
        (133, '1_狗粮卡'),
        (134, '1_狗粮卡'),
        (10001, '1_狗粮卡'),
        (10002, '1_狗粮卡'),
        (10003, '1_狗粮卡'),
        (10004, '1_狗粮卡')
),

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
xf_pay_d7 AS (
    SELECT e."#account_id" AS account_id, SUM(COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0) AS d7_pay
    FROM ta.v_event_41 e INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'pay_log' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-09'
      AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
    GROUP BY 1
),
xf_clean_cohort AS (
    SELECT c.account_id, c.create_date,
           CASE WHEN COALESCE(p.d7_pay, 0.0) = 0.0 THEN '0_免费(0)' WHEN p.d7_pay <= 100.0 THEN '1_微小R(0-100]'
                WHEN p.d7_pay <= 500.0 THEN '2_中R(100-500]' ELSE '3_大超R(>500)' END AS r_tier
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
    LEFT JOIN (
        SELECT e."#account_id" AS account_id,
               MAX(CASE WHEN DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 = 2 THEN 1 ELSE 0 END) AS d2_l,
               MAX(CASE WHEN DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 = 7 THEN 1 ELSE 0 END) AS d7_l
        FROM ta.v_event_41 e INNER JOIN xf_raw_cohort r ON e."#account_id" = r.account_id
        WHERE e."$part_event" = 'in_out_log' AND e.domain = 'release'
          AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-09'
          AND DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 IN (2, 7)
        GROUP BY 1
    ) a ON c.account_id = a.account_id
    LEFT JOIN xf_pay_d7 p ON c.account_id = p.account_id
    WHERE NOT (COALESCE(a.d2_l, 0) = 1 AND COALESCE(a.d7_l, 0) = 1 AND b.d2_d7_pass <= 3 AND COALESCE(p.d7_pay, 0.0) = 0.0)
),
xf_tier_base AS (SELECT r_tier, COUNT(*) AS tier_base_roles FROM xf_clean_cohort GROUP BY 1),
xf_hero_dim AS (
    SELECT TRY_CAST(heroid AS BIGINT) AS heroid, MAX(TRIM(CAST(heroname AS VARCHAR))) AS heroname
    FROM ta_ext.heroid_41 GROUP BY 1
),
xf_hero_evt AS (
    SELECT c.r_tier, e."#account_id" AS account_id,
           DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS evt_day,
           COALESCE(h1.heroid, h2.heroid) AS heroid,
           CASE WHEN e."$part_event" = 'role_upstar_log' THEN COALESCE(TRY_CAST(e.nstar AS DOUBLE), 0.0)
                ELSE COALESCE(TRY_CAST(e.init_star AS DOUBLE), 0.0) END AS star_val
    FROM ta.v_event_41 e INNER JOIN xf_clean_cohort c ON e."#account_id" = c.account_id
    LEFT JOIN xf_hero_dim h1 ON TRY_CAST(e.role_id AS BIGINT) = h1.heroid
    LEFT JOIN xf_hero_dim h2 ON TRIM(CAST(e.role_id AS VARCHAR)) = h2.heroname
    WHERE e."$part_event" IN ('role_obtain_log', 'role_upstar_log') AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-16'
      AND e.role_id IS NOT NULL
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
),
xf_tagged AS (
    SELECT r_tier, account_id, evt_day, star_val,
           CASE
               WHEN MOD(CAST(FLOOR(heroid / 10) AS BIGINT), 10) = 0 THEN '1_狗粮卡'
               WHEN CAST(FLOOR(heroid / 1000) AS BIGINT) IN (4, 5) AND MOD(CAST(FLOOR(heroid / 10) AS BIGINT), 10) >= 2 THEN '5_光暗传说+'
               WHEN CAST(FLOOR(heroid / 1000) AS BIGINT) IN (4, 5) THEN '3_光暗传说'
               WHEN MOD(CAST(FLOOR(heroid / 10) AS BIGINT), 10) >= 2 THEN '4_三系传说+'
               ELSE '2_三系传说'
           END AS card_tier
    FROM xf_hero_evt WHERE heroid IS NOT NULL
    UNION ALL
    SELECT r_tier, account_id, evt_day, star_val, '0_主核(钟馗vs托尔索)' AS card_tier
    FROM xf_hero_evt WHERE heroid = 2010
),
xf_node_u AS (
    SELECT n.day_n, e.r_tier, e.card_tier, e.account_id, MAX(e.star_val) AS max_star
    FROM nodes n INNER JOIN xf_tagged e ON e.evt_day <= n.day_n
    GROUP BY 1, 2, 3, 4
),
xf_agg AS (
    SELECT '1_下方了_清洗后' AS grp_name, u.r_tier, u.day_n, u.card_tier, b.tier_base_roles,
           COUNT(DISTINCT u.account_id) AS cover_roles,
           ROUND(AVG(u.max_star), 2) AS avg_star,
           ROUND(APPROX_PERCENTILE(u.max_star, 0.50), 1) AS p50_star,
           ROUND(APPROX_PERCENTILE(u.max_star, 0.75), 1) AS p75_star,
           ROUND(APPROX_PERCENTILE(u.max_star, 0.90), 1) AS p90_star
    FROM xf_node_u u INNER JOIN xf_tier_base b ON u.r_tier = b.r_tier
    GROUP BY 1, 2, 3, 4, 5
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
bb_clean_cohort AS (
    SELECT c.account_id, c.create_date,
           CASE WHEN COALESCE(p.d7_pay, 0.0) = 0.0 THEN '0_免费(0)' WHEN p.d7_pay <= 100.0 THEN '1_微小R(0-100]'
                WHEN p.d7_pay <= 500.0 THEN '2_中R(100-500]' ELSE '3_大超R(>500)' END AS r_tier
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
    LEFT JOIN (
        SELECT e."#account_id" AS account_id,
               MAX(CASE WHEN DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 = 2 THEN 1 ELSE 0 END) AS d2_l,
               MAX(CASE WHEN DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 = 7 THEN 1 ELSE 0 END) AS d7_l
        FROM ta.v_event_22 e INNER JOIN bb_raw_cohort r ON e."#account_id" = r.account_id
        WHERE e."$part_event" = 'log_in_out' AND e.domain = 'release'
          AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-06'
          AND DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 IN (2, 7)
        GROUP BY 1
    ) a ON c.account_id = a.account_id
    LEFT JOIN bb_pay_d7 p ON c.account_id = p.account_id
    WHERE NOT (COALESCE(a.d2_l, 0) = 1 AND COALESCE(a.d7_l, 0) = 1 AND b.d2_d7_pass <= 3 AND COALESCE(p.d7_pay, 0.0) = 0.0)
),
bb_tier_base AS (SELECT r_tier, COUNT(*) AS tier_base_roles FROM bb_clean_cohort GROUP BY 1),
bb_hero_evt AS (
    SELECT c.r_tier, e."#account_id" AS account_id,
           DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS evt_day,
           CAST(TRY_CAST(e.hero_id AS DOUBLE) AS BIGINT) AS hero_id,
           COALESCE(TRY_CAST(e.hero_star AS DOUBLE), 0.0) AS star_val
    FROM ta.v_event_22 e INNER JOIN bb_clean_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'battle_log' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-13'
      AND CAST(e.battle_type AS VARCHAR) IN ('1', 'BattleSection')
      AND e.hero_id IS NOT NULL
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
),
bb_tagged AS (
    SELECT e.r_tier, e.account_id, e.evt_day, e.star_val, m.card_tier
    FROM bb_hero_evt e INNER JOIN bb_hero_map m ON e.hero_id = m.hero_id
    UNION ALL
    SELECT r_tier, account_id, evt_day, star_val, '0_主核(钟馗vs托尔索)' AS card_tier
    FROM bb_hero_evt WHERE hero_id = 5
),
bb_node_u AS (
    SELECT n.day_n, e.r_tier, e.card_tier, e.account_id, MAX(e.star_val) AS max_star
    FROM nodes n INNER JOIN bb_tagged e ON e.evt_day <= n.day_n
    GROUP BY 1, 2, 3, 4
),
bb_agg AS (
    SELECT '2_一步两步_清洗后' AS grp_name, u.r_tier, u.day_n, u.card_tier, b.tier_base_roles,
           COUNT(DISTINCT u.account_id) AS cover_roles,
           ROUND(AVG(u.max_star), 2) AS avg_star,
           ROUND(APPROX_PERCENTILE(u.max_star, 0.50), 1) AS p50_star,
           ROUND(APPROX_PERCENTILE(u.max_star, 0.75), 1) AS p75_star,
           ROUND(APPROX_PERCENTILE(u.max_star, 0.90), 1) AS p90_star
    FROM bb_node_u u INNER JOIN bb_tier_base b ON u.r_tier = b.r_tier
    GROUP BY 1, 2, 3, 4, 5
)

SELECT grp_name AS "对比组", r_tier AS "D7累充R档", day_n AS "生命周期日", card_tier AS "官方卡分类",
       tier_base_roles AS "该档总人数", cover_roles AS "拥有或上阵人数",
       ROUND(cover_roles * 1.0000 / NULLIF(tier_base_roles, 0), 4) AS "覆盖率",
       avg_star AS "平均最高星级", p50_star AS "P50星级", p75_star AS "P75星级", p90_star AS "P90星级"
FROM (SELECT * FROM xf_agg UNION ALL SELECT * FROM bb_agg) t
ORDER BY "对比组" ASC, "D7累充R档" ASC, "官方卡分类" ASC, "生命周期日" ASC
