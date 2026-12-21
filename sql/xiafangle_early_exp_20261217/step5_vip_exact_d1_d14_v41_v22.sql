-- Step 5（官方 t_s_vip 逐级动态 VIP 渗透，D1~D14 逐日全展开，下方了已剔内充）
-- VIP 映射规则（1元 = 10 VIP经验，严格按 t_s_vip 累加经验表）：
--   VIP0: <6元 | VIP1: [6,30) | VIP2: [30,90) | VIP3: [90,200) | VIP4: [200,500)
--   VIP5: [500,1000) | VIP6: [1000,2000) | VIP7: [2000,4000) | VIP8: [4000,6000)
--   VIP9: [6000,9000) | VIP10: [9000,12000) | VIP11: [12000,18000) | VIP12+: >=18000元

WITH
nodes AS (SELECT d AS day_n FROM UNNEST(SEQUENCE(1, 14)) AS t(d)),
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
xf_evt_daily AS (
    SELECT e."#account_id" AS account_id, DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS day_n,
           MAX(CASE WHEN e."$part_event" = 'in_out_log' THEN 1 ELSE 0 END) AS is_active,
           SUM(CASE WHEN e."$part_event" = 'pay_log' AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
                    THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS pay_amt
    FROM ta.v_event_41 e INNER JOIN xf_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" IN ('in_out_log', 'pay_log') AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2026-11-23' AND '2026-12-16'
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
    GROUP BY 1, 2
),
xf_clean_cohort AS (
    SELECT b.account_id
    FROM xf_battle_d1_d7 b
    LEFT JOIN (
        SELECT account_id,
               MAX(CASE WHEN day_n = 2 AND is_active = 1 THEN 1 ELSE 0 END) AS d2_l,
               MAX(CASE WHEN day_n = 7 AND is_active = 1 THEN 1 ELSE 0 END) AS d7_l,
               SUM(CASE WHEN day_n BETWEEN 1 AND 7 THEN pay_amt ELSE 0.0 END) AS d1_d7_pay
        FROM xf_evt_daily WHERE day_n BETWEEN 1 AND 7 GROUP BY 1
    ) a ON b.account_id = a.account_id
    WHERE b.pass_1_3_d1 = 1
      AND NOT (COALESCE(a.d2_l, 0) = 1 AND COALESCE(a.d7_l, 0) = 1 AND b.d2_d7_pass <= 3 AND COALESCE(a.d1_d7_pay, 0.0) = 0.0)
),
xf_node_user AS (
    SELECT '1_下方了_剔内充' AS grp_name, n.day_n, c.account_id,
           COALESCE(SUM(CASE WHEN e.day_n <= n.day_n THEN e.pay_amt END), 0.0) AS cum_pay,
           COALESCE(MAX(CASE WHEN e.day_n = n.day_n THEN e.is_active END), 0) AS is_active_day,
           COALESCE(SUM(CASE WHEN e.day_n = n.day_n THEN e.pay_amt END), 0.0) AS pay_day
    FROM xf_clean_cohort c CROSS JOIN nodes n
    LEFT JOIN xf_evt_daily e ON c.account_id = e.account_id AND e.day_n <= n.day_n
    GROUP BY 1, 2, 3
),

bb_raw_cohort AS (
    SELECT "#account_id" AS account_id, MIN(DATE(FROM_UNIXTIME(create_role_time))) AS create_date
    FROM ta.v_user_22
    WHERE domain = 'release' AND "#account_id" IS NOT NULL AND create_role_time IS NOT NULL
    GROUP BY "#account_id"
    HAVING MIN(DATE(FROM_UNIXTIME(create_role_time))) BETWEEN DATE '2024-10-01' AND DATE '2024-10-31'
),
bb_battle_d1_d7 AS (
    SELECT e."#account_id" AS account_id,
           MAX(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 1 AND TRY_CAST(e.map_id AS BIGINT) = 103 THEN 1 ELSE 0 END) AS pass_1_3_d1,
           COUNT(DISTINCT CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 2 AND 7 THEN TRY_CAST(e.map_id AS BIGINT) END) AS d2_d7_pass
    FROM ta.v_event_22 e INNER JOIN bb_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" = 'battle_result' AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-06'
      AND CAST(e.battle_type AS VARCHAR) IN ('1', 'BattleSection') AND TRY_CAST(e.battle_result AS DOUBLE) IN (1.0, 2.0)
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 7
    GROUP BY 1
),
bb_evt_daily AS (
    SELECT e."#account_id" AS account_id, DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 AS day_n,
           MAX(CASE WHEN e."$part_event" = 'log_in_out' THEN 1 ELSE 0 END) AS is_active,
           SUM(CASE WHEN e."$part_event" = 'pay_log' AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
                    THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 ELSE 0.0 END) AS pay_amt
    FROM ta.v_event_22 e INNER JOIN bb_raw_cohort c ON e."#account_id" = c.account_id
    WHERE e."$part_event" IN ('log_in_out', 'pay_log') AND e.domain = 'release'
      AND e."$part_date" BETWEEN '2024-10-01' AND '2024-11-13'
      AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 14
    GROUP BY 1, 2
),
bb_clean_cohort AS (
    SELECT b.account_id
    FROM bb_battle_d1_d7 b
    LEFT JOIN (
        SELECT account_id,
               MAX(CASE WHEN day_n = 2 AND is_active = 1 THEN 1 ELSE 0 END) AS d2_l,
               MAX(CASE WHEN day_n = 7 AND is_active = 1 THEN 1 ELSE 0 END) AS d7_l,
               SUM(CASE WHEN day_n BETWEEN 1 AND 7 THEN pay_amt ELSE 0.0 END) AS d1_d7_pay
        FROM bb_evt_daily WHERE day_n BETWEEN 1 AND 7 GROUP BY 1
    ) a ON b.account_id = a.account_id
    WHERE b.pass_1_3_d1 = 1
      AND NOT (COALESCE(a.d2_l, 0) = 1 AND COALESCE(a.d7_l, 0) = 1 AND b.d2_d7_pass <= 3 AND COALESCE(a.d1_d7_pay, 0.0) = 0.0)
),
bb_node_user AS (
    SELECT '2_一步两步_清洗后' AS grp_name, n.day_n, c.account_id,
           COALESCE(SUM(CASE WHEN e.day_n <= n.day_n THEN e.pay_amt END), 0.0) AS cum_pay,
           COALESCE(MAX(CASE WHEN e.day_n = n.day_n THEN e.is_active END), 0) AS is_active_day,
           COALESCE(SUM(CASE WHEN e.day_n = n.day_n THEN e.pay_amt END), 0.0) AS pay_day
    FROM bb_clean_cohort c CROSS JOIN nodes n
    LEFT JOIN bb_evt_daily e ON c.account_id = e.account_id AND e.day_n <= n.day_n
    GROUP BY 1, 2, 3
),

all_node AS (SELECT * FROM xf_node_user UNION ALL SELECT * FROM bb_node_user),
vip_grouped AS (
    SELECT grp_name, day_n,
           CASE
               WHEN cum_pay * 10 < 60 THEN '00_VIP0(<6元)'
               WHEN cum_pay * 10 < 300 THEN '01_VIP1(6-30)'
               WHEN cum_pay * 10 < 900 THEN '02_VIP2(30-90)'
               WHEN cum_pay * 10 < 2000 THEN '03_VIP3(90-200)'
               WHEN cum_pay * 10 < 5000 THEN '04_VIP4(200-500)'
               WHEN cum_pay * 10 < 10000 THEN '05_VIP5(500-1k)'
               WHEN cum_pay * 10 < 20000 THEN '06_VIP6(1k-2k)'
               WHEN cum_pay * 10 < 40000 THEN '07_VIP7(2k-4k)'
               WHEN cum_pay * 10 < 60000 THEN '08_VIP8(4k-6k)'
               WHEN cum_pay * 10 < 90000 THEN '09_VIP9(6k-9k)'
               WHEN cum_pay * 10 < 120000 THEN '10_VIP10(9k-12k)'
               WHEN cum_pay * 10 < 180000 THEN '11_VIP11(12k-18k)'
               ELSE '12_VIP12+(>=18k)'
           END AS vip_lvl,
           COUNT(*) AS tier_roles, SUM(is_active_day) AS active_roles, SUM(pay_day) AS pay_amt
    FROM all_node GROUP BY 1, 2, 3
),
final_agg AS (
    SELECT *,
           SUM(tier_roles) OVER (PARTITION BY grp_name, day_n) AS total_roles,
           SUM(active_roles) OVER (PARTITION BY grp_name, day_n) AS total_active,
           SUM(pay_amt) OVER (PARTITION BY grp_name, day_n) AS total_pay
    FROM vip_grouped
)
SELECT grp_name AS "对比组", day_n AS "生命周期日", vip_lvl AS "动态VIP等级",
       tier_roles AS "该级角色数",
       ROUND(tier_roles * 1.0000 / NULLIF(total_roles, 0), 4) AS "占新增占比",
       active_roles AS "当日活跃人数",
       ROUND(active_roles * 1.0000 / NULLIF(total_active, 0), 4) AS "占当日活跃占比",
       ROUND(active_roles * 1.0000 / NULLIF(tier_roles, 0), 4) AS "该级当日留存",
       ROUND(pay_amt, 2) AS "当日流水",
       ROUND(pay_amt / NULLIF(active_roles, 0), 2) AS "该级活跃ARPU",
       ROUND(pay_amt / NULLIF(total_pay, 0), 4) AS "流水占比"
FROM final_agg ORDER BY "对比组" ASC, "生命周期日" ASC, "动态VIP等级" ASC
