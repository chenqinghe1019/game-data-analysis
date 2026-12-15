-- 下方了（项目 41）目标英雄「D15 至 进 S2 前一天」各 VIP 原值星级分位（P25~P95）与满星饱和度
-- 口径说明：
--   1. 分析主体：角色维度（#user_id），排除内充用户分群 cohort_20260705_114557。
--   2. 窗口界定：以各开服日首次在 pay_log 出现 season=2 的前一天（s2_date - 1）作为 S1 末段截止日，观测 D15 ~ s1_end_date 活跃角色。
--   3. 星级还原：按实例 ins_id 联合 role_obtain_log / role_upstar_log / role_back_star_log / role_lost_log 还原窗口前保有状态及窗口内最高星级；
--      关联 ta_ext.heroid_41 时同时兼容 role_id 存中文名或数字 heroid。
--   4. 复用时按需替换目标英雄列表（hero_dim）与开服日期区间；配套 Excel 建表工具：scripts/xlsx_diagnosis_kit.py（hero-compare 子命令）。

SELECT
    hero_label AS "英雄名称",
    CASE WHEN GROUPING(vip_level) = 1 THEN '汇总' ELSE CONCAT('V', CAST(vip_level AS VARCHAR)) END AS "VIP等级(进S2前)",
    COUNT(DISTINCT user_id) AS "D15至进S2前活跃总人数",
    SUM(has_hero) AS "已拥有人数",
    ROUND(SUM(has_hero) * 1.0000 / NULLIF(COUNT(DISTINCT user_id), 0), 4) AS "拥有率",
    SUM(CASE WHEN owned_star >= 14.0 THEN 1 ELSE 0 END) AS "满星(14星)人数",
    ROUND(SUM(CASE WHEN owned_star >= 14.0 THEN 1 ELSE 0 END) * 1.0000 / NULLIF(COUNT(DISTINCT user_id), 0), 4) AS "满星占活跃%",
    ROUND(AVG(owned_star), 2) AS "已拥有平均星级",
    ROUND(APPROX_PERCENTILE(owned_star, 0.25), 1) AS "已拥有_P25",
    ROUND(APPROX_PERCENTILE(owned_star, 0.50), 1) AS "已拥有_P50",
    ROUND(APPROX_PERCENTILE(owned_star, 0.75), 1) AS "已拥有_P75",
    ROUND(APPROX_PERCENTILE(owned_star, 0.90), 1) AS "已拥有_P90",
    ROUND(APPROX_PERCENTILE(owned_star, 0.95), 1) AS "已拥有_P95",
    ROUND(APPROX_PERCENTILE(all_star, 0.25), 1) AS "全活跃_P25",
    ROUND(APPROX_PERCENTILE(all_star, 0.50), 1) AS "全活跃_P50",
    ROUND(APPROX_PERCENTILE(all_star, 0.75), 1) AS "全活跃_P75",
    ROUND(APPROX_PERCENTILE(all_star, 0.90), 1) AS "全活跃_P90",
    ROUND(APPROX_PERCENTILE(all_star, 0.95), 1) AS "全活跃_P95"
FROM (
    SELECT
        h.hero_label,
        a.vip_level,
        a.user_id,
        COALESCE(u.has_hero, 0) AS has_hero,
        CASE WHEN COALESCE(u.has_hero, 0) = 1 THEN u.max_star END AS owned_star,
        CASE WHEN COALESCE(u.has_hero, 0) = 1 THEN COALESCE(u.max_star, 0.0) ELSE 0.0 END AS all_star
    FROM (
        SELECT
            act.user_id,
            act.open_date,
            act.d15_date,
            act.s1_end_date,
            COALESCE(v.max_vip_s1, 0) AS vip_level
        FROM (
            SELECT DISTINCT
                c.user_id,
                c.open_date,
                c.d15_date,
                c.s1_end_date
            FROM ta.v_event_41 e
            INNER JOIN (
                SELECT
                    cr.user_id,
                    cr.open_date,
                    DATE_ADD('day', 14, cr.open_date) AS d15_date,
                    DATE_ADD('day', -1, sd.s2_date) AS s1_end_date
                FROM (
                    SELECT
                        u."#user_id" AS user_id,
                        DATE(u.server_open_time) AS open_date
                    FROM ta.v_user_41 u
                    LEFT JOIN (
                        SELECT DISTINCT "#user_id" AS user_id
                        FROM ta.user_result_cluster_41
                        WHERE cluster_name = 'cohort_20260705_114557'
                          AND "#user_id" IS NOT NULL
                    ) i
                        ON u."#user_id" = i.user_id
                    WHERE u.domain = 'release'
                      AND u."#user_id" IS NOT NULL
                      AND u.create_role_time IS NOT NULL
                      AND u.server_open_time IS NOT NULL
                      AND i.user_id IS NULL
                      AND DATE(u.server_open_time) BETWEEN DATE '2026-10-19' AND DATE '2026-11-14'
                ) cr
                INNER JOIN (
                    SELECT
                        DATE(u2.server_open_time) AS open_date,
                        MIN(DATE(e2."#event_time")) AS s2_date
                    FROM ta.v_event_41 e2
                    INNER JOIN ta.v_user_41 u2
                        ON e2."#user_id" = u2."#user_id"
                    WHERE e2.domain = 'release'
                      AND u2.domain = 'release'
                      AND e2."$part_event" = 'pay_log'
                      AND e2."$part_date" >= '2026-11-01'
                      AND e2."$part_date" < CAST(CURRENT_DATE AS VARCHAR)
                      AND TRY_CAST(e2.season AS DOUBLE) = 2.0
                      AND u2.server_open_time IS NOT NULL
                      AND DATE(u2.server_open_time) BETWEEN DATE '2026-10-19' AND DATE '2026-11-14'
                    GROUP BY DATE(u2.server_open_time)
                ) sd
                    ON cr.open_date = sd.open_date
                WHERE sd.s2_date IS NOT NULL
                  AND DATE_ADD('day', -1, sd.s2_date) >= DATE_ADD('day', 14, cr.open_date)
            ) c
                ON e."#user_id" = c.user_id
            WHERE e.domain = 'release'
              AND e."$part_event" IN ('in_out_log', 'pay_log')
              AND e."$part_date" >= '2026-11-02'
              AND e."$part_date" < CAST(CURRENT_DATE AS VARCHAR)
              AND DATE(e."#event_time") BETWEEN c.d15_date AND c.s1_end_date
        ) act
        LEFT JOIN (
            SELECT
                ev.user_id,
                MAX(ev.vip_val) AS max_vip_s1
            FROM (
                SELECT
                    e."#user_id" AS user_id,
                    DATE(e."#event_time") AS event_day,
                    GREATEST(COALESCE(TRY_CAST(e.before AS BIGINT), 0), COALESCE(TRY_CAST(e.after AS BIGINT), 0)) AS vip_val
                FROM ta.v_event_41 e
                WHERE e.domain = 'release'
                  AND e."$part_event" = 'vip_change_log'
                  AND e."$part_date" >= '2026-10-19'
                  AND e."$part_date" < CAST(CURRENT_DATE AS VARCHAR)
            ) ev
            INNER JOIN (
                SELECT
                    u."#user_id" AS user_id,
                    DATE_ADD('day', -1, sd.s2_date) AS s1_end_date
                FROM ta.v_user_41 u
                INNER JOIN (
                    SELECT
                        DATE(u2.server_open_time) AS open_date,
                        MIN(DATE(e2."#event_time")) AS s2_date
                    FROM ta.v_event_41 e2
                    INNER JOIN ta.v_user_41 u2
                        ON e2."#user_id" = u2."#user_id"
                    WHERE e2.domain = 'release'
                      AND u2.domain = 'release'
                      AND e2."$part_event" = 'pay_log'
                      AND e2."$part_date" >= '2026-11-01'
                      AND e2."$part_date" < CAST(CURRENT_DATE AS VARCHAR)
                      AND TRY_CAST(e2.season AS DOUBLE) = 2.0
                      AND u2.server_open_time IS NOT NULL
                      AND DATE(u2.server_open_time) BETWEEN DATE '2026-10-19' AND DATE '2026-11-14'
                    GROUP BY DATE(u2.server_open_time)
                ) sd
                    ON DATE(u.server_open_time) = sd.open_date
                WHERE u.domain = 'release'
                  AND u."#user_id" IS NOT NULL
                  AND u.server_open_time IS NOT NULL
                  AND DATE(u.server_open_time) BETWEEN DATE '2026-10-19' AND DATE '2026-11-14'
            ) cu
                ON ev.user_id = cu.user_id
               AND ev.event_day <= cu.s1_end_date
            GROUP BY ev.user_id
        ) v
            ON act.user_id = v.user_id
    ) a
    CROSS JOIN (
        SELECT '月神嫦娥' AS hero_label
        UNION ALL
        SELECT '巫神瑶姬' AS hero_label
    ) h
    LEFT JOIN (
        SELECT
            user_id,
            hero_label,
            MAX(CASE WHEN COALESCE(owned_before_d15, 0) = 1 OR COALESCE(has_period_event, 0) = 1 THEN 1 ELSE 0 END) AS has_hero,
            MAX(
                CASE
                    WHEN COALESCE(owned_before_d15, 0) = 1
                        THEN NULLIF(GREATEST(COALESCE(star_before_d15, -1.0), COALESCE(period_max_star, -1.0)), -1.0)
                    ELSE period_max_star
                END
            ) AS max_star
        FROM (
            SELECT
                user_id,
                hero_label,
                ins_id,
                MAX_BY(
                    CASE WHEN event_type = 'role_lost_log' THEN 0 ELSE 1 END,
                    event_time
                ) FILTER (WHERE event_time < CAST(d15_date AS TIMESTAMP)) AS owned_before_d15,
                MAX_BY(
                    star_value,
                    event_time
                ) FILTER (WHERE event_time < CAST(d15_date AS TIMESTAMP) AND star_value IS NOT NULL) AS star_before_d15,
                MAX(CASE WHEN event_time >= CAST(d15_date AS TIMESTAMP) THEN star_value END) AS period_max_star,
                MAX(
                    CASE
                        WHEN event_time >= CAST(d15_date AS TIMESTAMP)
                         AND event_type IN ('role_obtain_log', 'role_upstar_log', 'role_back_star_log')
                        THEN 1 ELSE 0
                    END
                ) AS has_period_event
            FROM (
                SELECT
                    cu.user_id,
                    th.hero_label,
                    cu.d15_date,
                    COALESCE(NULLIF(TRIM(CAST(e."ins_id" AS VARCHAR)), ''), '__missing_ins__') AS ins_id,
                    e."#event_time" AS event_time,
                    e."$part_event" AS event_type,
                    CASE
                        WHEN e."$part_event" = 'role_obtain_log'
                            THEN COALESCE(TRY_CAST(e."init_star" AS DOUBLE), th.init_star)
                        WHEN e."$part_event" IN ('role_upstar_log', 'role_back_star_log')
                            THEN TRY_CAST(e."nstar" AS DOUBLE)
                        ELSE NULL
                    END AS star_value
                FROM ta.v_event_41 e
                INNER JOIN (
                    SELECT
                        u."#user_id" AS user_id,
                        DATE(u.server_open_time) AS open_date,
                        DATE_ADD('day', 14, DATE(u.server_open_time)) AS d15_date,
                        DATE_ADD('day', -1, sd.s2_date) AS s1_end_date
                    FROM ta.v_user_41 u
                    INNER JOIN (
                        SELECT
                            DATE(u2.server_open_time) AS open_date,
                            MIN(DATE(e2."#event_time")) AS s2_date
                        FROM ta.v_event_41 e2
                        INNER JOIN ta.v_user_41 u2
                            ON e2."#user_id" = u2."#user_id"
                        WHERE e2.domain = 'release'
                          AND u2.domain = 'release'
                          AND e2."$part_event" = 'pay_log'
                          AND e2."$part_date" >= '2026-11-01'
                          AND e2."$part_date" < CAST(CURRENT_DATE AS VARCHAR)
                          AND TRY_CAST(e2.season AS DOUBLE) = 2.0
                          AND u2.server_open_time IS NOT NULL
                          AND DATE(u2.server_open_time) BETWEEN DATE '2026-10-19' AND DATE '2026-11-14'
                        GROUP BY DATE(u2.server_open_time)
                    ) sd
                        ON DATE(u.server_open_time) = sd.open_date
                    WHERE u.domain = 'release'
                      AND u."#user_id" IS NOT NULL
                      AND u.server_open_time IS NOT NULL
                      AND DATE(u.server_open_time) BETWEEN DATE '2026-10-19' AND DATE '2026-11-14'
                ) cu
                    ON e."#user_id" = cu.user_id
                INNER JOIN (
                    SELECT
                        d.hero_label,
                        d.name_pattern,
                        TRY_CAST(h."heroid" AS BIGINT) AS hero_id,
                        TRIM(CAST(h."heroname" AS VARCHAR)) AS hero_name,
                        MAX(TRY_CAST(h."star" AS DOUBLE)) AS init_star
                    FROM (
                        SELECT '月神嫦娥' AS hero_label, '%嫦娥%' AS name_pattern
                        UNION ALL
                        SELECT '巫神瑶姬' AS hero_label, '%瑶姬%' AS name_pattern
                    ) d
                    LEFT JOIN ta_ext.heroid_41 h
                        ON CAST(h."heroname" AS VARCHAR) LIKE d.name_pattern
                    GROUP BY
                        d.hero_label,
                        d.name_pattern,
                        TRY_CAST(h."heroid" AS BIGINT),
                        TRIM(CAST(h."heroname" AS VARCHAR))
                ) th
                    ON (th.hero_name IS NOT NULL AND TRIM(CAST(e."role_id" AS VARCHAR)) = th.hero_name)
                    OR (th.hero_id IS NOT NULL AND TRY_CAST(e."role_id" AS BIGINT) = th.hero_id)
                    OR CAST(e."role_id" AS VARCHAR) LIKE th.name_pattern
                WHERE e.domain = 'release'
                  AND e."$part_event" IN ('role_obtain_log', 'role_upstar_log', 'role_back_star_log', 'role_lost_log')
                  AND e."$part_date" >= '2026-10-19'
                  AND e."$part_date" < CAST(CURRENT_DATE AS VARCHAR)
                  AND DATE(e."#event_time") BETWEEN cu.open_date AND cu.s1_end_date
            ) hero_logs
            GROUP BY user_id, hero_label, ins_id
        ) hero_instance
        GROUP BY user_id, hero_label
    ) u
        ON a.user_id = u.user_id
       AND h.hero_label = u.hero_label
) user_hero_full
GROUP BY GROUPING SETS (
    (hero_label),
    (hero_label, vip_level)
)
ORDER BY
    hero_label ASC,
    CASE WHEN GROUPING(vip_level) = 1 THEN -1 ELSE vip_level END ASC
