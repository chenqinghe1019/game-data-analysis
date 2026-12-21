-- 定位 3（17只核心生态位英雄 1对1对比 × 分D7累充4档 × 分天D1/D3/D7/D14）
-- 下方了（8只）：判官钟馗(2010)、妖狐妲己(2021)、火刃剑圣(2020)、天使神加百列(4022)、月神嫦娥(4023)、光明神米莎(4021)、巫神瑶姬(5023)、法老王荷露(5022)
-- 一步两步（9只）：托尔索(5)、雪女斯卡蒂(14)、神盾阿克(16)、百鸟神佩吉(24)、月神露西亚(34)、万伏小蓝星(35)、太阳神夏夏(36)、时空主温温(44)、小甜心爱洛(42)

WITH
nodes AS (SELECT d AS day_n FROM UNNEST(ARRAY[1, 3, 7, 14]) AS t(d)),
xf_core_dim(heroid, hero_label, role_tag) AS (
    VALUES
        (2010, '判官钟馗', '1_前期主核'),
        (2021, '妖狐妲己', '2_首充核心(火系)'),
        (2020, '火刃剑圣', '3_核心副C/辅助'),
        (4022, '天使神加百列', '4_光系第一只光暗'),
        (4023, '月神嫦娥', '4_光核心输出'),
        (4021, '光明神米莎', '4_光辅助'),
        (5023, '巫神瑶姬', '5_暗核心输出'),
        (5022, '法老王荷露', '5_暗辅助')
),
bb_core_dim(hero_id, hero_label, role_tag) AS (
    VALUES
        (5,  '托尔索', '1_前期主核'),
        (14, '雪女斯卡蒂', '2_首充核心(水系)'),
        (16, '神盾阿克', '3_核心副C/辅助'),
        (24, '百鸟神佩吉', '3_核心副C/辅助'),
        (34, '月神露西亚', '4_光核心输出'),
        (35, '万伏小蓝星', '4_光系强卡'),
        (36, '太阳神夏夏', '4_光辅助'),
        (44, '时空主温温', '5_暗核心输出'),
        (42, '小甜心爱洛', '5_功能性卡')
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
           d.role_tag, d.hero_label,
           CASE WHEN e."$part_event" = 'role_upstar_log' THEN COALESCE(TRY_CAST(e.nstar AS DOUBLE), 0.0)
                ELSE COALESCE(TRY_CAST(e.init_star AS DOUBLE), 0.0) END AS star_val
    FROM ta.v_event_41 e INNER JOIN xf_clean_cohort c ON e."#account_id" = c.account_id
    LEFT JOIN xf_hero_dim h1 ON TRY_CAST(e.role_id AS BIGINT) = h1.heroid
    LEFT JOIN xf_hero_dim h2 ON TRIM(CAST(e.role_id AS VARCHAR)) = h2.heroname
    INNER JOIN xf_core_dim d ON COALESCE(h1.heroid, h2.heroid) = d.heroid
    WHERE e."$part_event" IN ('role_obtain_log', 'role_upstar_log') AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-16'
      AND e.role_id IS NOT NULL
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
),
xf_node_u AS (
    SELECT n.day_n, e.r_tier, e.role_tag, e.hero_label, e.account_id, MAX(e.star_val) AS max_star
    FROM nodes n INNER JOIN xf_hero_evt e ON e.evt_day <= n.day_n
    GROUP BY 1, 2, 3, 4, 5
),
xf_agg AS (
    SELECT '1_下方了_核心火系与光暗' AS grp_name, u.r_tier, u.role_tag, u.hero_label, u.day_n, b.tier_base_roles,
           COUNT(DISTINCT u.account_id) AS cover_roles,
           ROUND(AVG(u.max_star), 2) AS avg_star,
           ROUND(APPROX_PERCENTILE(u.max_star, 0.50), 1) AS p50_star,
           ROUND(APPROX_PERCENTILE(u.max_star, 0.75), 1) AS p75_star,
           ROUND(APPROX_PERCENTILE(u.max_star, 0.90), 1) AS p90_star
    FROM xf_node_u u INNER JOIN xf_tier_base b ON u.r_tier = b.r_tier
    GROUP BY 1, 2, 3, 4, 5, 6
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
           d.role_tag, d.hero_label,
           COALESCE(TRY_CAST(e.hero_star AS DOUBLE), 0.0) AS star_val
    FROM ta.v_event_22 e INNER JOIN bb_clean_cohort c ON e."#account_id" = c.account_id
    INNER JOIN bb_core_dim d ON CAST(TRY_CAST(e.hero_id AS DOUBLE) AS BIGINT) = d.hero_id
    WHERE e."$part_event" = 'battle_log' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-13'
      AND CAST(e.battle_type AS VARCHAR) IN ('1', 'BattleSection')
      AND e.hero_id IS NOT NULL
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
),
bb_node_u AS (
    SELECT n.day_n, e.r_tier, e.role_tag, e.hero_label, e.account_id, MAX(e.star_val) AS max_star
    FROM nodes n INNER JOIN bb_hero_evt e ON e.evt_day <= n.day_n
    GROUP BY 1, 2, 3, 4, 5
),
bb_agg AS (
    SELECT '2_一步两步_核心水系与光暗' AS grp_name, u.r_tier, u.role_tag, u.hero_label, u.day_n, b.tier_base_roles,
           COUNT(DISTINCT u.account_id) AS cover_roles,
           ROUND(AVG(u.max_star), 2) AS avg_star,
           ROUND(APPROX_PERCENTILE(u.max_star, 0.50), 1) AS p50_star,
           ROUND(APPROX_PERCENTILE(u.max_star, 0.75), 1) AS p75_star,
           ROUND(APPROX_PERCENTILE(u.max_star, 0.90), 1) AS p90_star
    FROM bb_node_u u INNER JOIN bb_tier_base b ON u.r_tier = b.r_tier
    GROUP BY 1, 2, 3, 4, 5, 6
)

SELECT grp_name AS "对比组", r_tier AS "D7累充R档", role_tag AS "生态位", hero_label AS "英雄名称",
       day_n AS "生命周期日", tier_base_roles AS "该档总人数", cover_roles AS "拥有或上阵人数",
       ROUND(cover_roles * 1.0000 / NULLIF(tier_base_roles, 0), 4) AS "覆盖率",
       avg_star AS "平均星级", p50_star AS "P50星级", p75_star AS "P75星级", p90_star AS "P90星级"
FROM (SELECT * FROM xf_agg UNION ALL SELECT * FROM bb_agg) t
ORDER BY "对比组" ASC, "D7累充R档" ASC, "生态位" ASC, "英雄名称" ASC, "生命周期日" ASC
