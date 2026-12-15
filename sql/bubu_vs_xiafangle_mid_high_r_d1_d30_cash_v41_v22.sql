-- 跨项目中大 R（D1 > 100）纯现金 D1~D30 每日活跃 ARPU 与付费项拆解（下方了 v41 vs 一步两步 v22）
-- 口径说明：
--   1. 金额口径：两边均只统计 payment > 0 的纯现金充值（/100 转元，不含 token_payment，不剔除代金券/金券充值）。
--   2. 首日付费分层：0_汇总(>100) / 1_(100,300] / 2_(300,500] / 3_(500,1000] / 4_>1000。
--   3. 付费项映射：下方了按 ta_ext.product_id_name_41 的 product_type_two；一步两步按 pay_log.product_name。
--   4. 无 CTE、单次支付汇总 + 窗口函数求当日总盘子，避免额外扫描与关联。

SELECT
    '下方了' AS "项目",
    p.r_tier AS "首日付费分层",
    p.life_day AS "创角第几天",
    a.active_users AS "当日活跃人数",
    ROUND(p.day_total_amt, 2) AS "当日总付费",
    ROUND(p.day_total_amt * 1.0000 / NULLIF(a.active_users, 0), 2) AS "当日总ARPU",
    p.item_name AS "付费项",
    p.item_payers AS "项目付费人数",
    ROUND(p.item_pay_amt, 2) AS "项目付费金额",
    ROUND(p.item_payers * 1.0000 / NULLIF(a.active_users, 0), 4) AS "项目活跃付费率",
    ROUND(p.item_pay_amt * 1.0000 / NULLIF(a.active_users, 0), 2) AS "项目ARPU",
    ROUND(p.item_pay_amt * 1.0000 / NULLIF(p.day_total_amt, 0), 4) AS "占当日总付费比例"
FROM (
    SELECT
        life_day,
        r_tier,
        item_name,
        item_payers,
        item_pay_amt,
        SUM(item_pay_amt) OVER (PARTITION BY life_day, r_tier) AS day_total_amt
    FROM (
        SELECT
            life_day,
            CASE WHEN GROUPING(r_tier) = 1 THEN '0_汇总(>100)' ELSE r_tier END AS r_tier,
            item_name,
            COUNT(DISTINCT user_id) AS item_payers,
            SUM(pay_amt) AS item_pay_amt
        FROM (
            SELECT
                DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 AS life_day,
                r.r_tier,
                COALESCE(cfg.product_type_two, '未分类') AS item_name,
                e."#user_id" AS user_id,
                COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 AS pay_amt
            FROM ta.v_event_41 e
            INNER JOIN (
                SELECT
                    u.user_id,
                    u.create_date,
                    CASE
                        WHEN SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) <= 300.0 THEN '1_(100,300]'
                        WHEN SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) <= 500.0 THEN '2_(300,500]'
                        WHEN SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) <= 1000.0 THEN '3_(500,1000]'
                        ELSE '4_>1000'
                    END AS r_tier
                FROM (
                    SELECT "#user_id" AS user_id, DATE(create_role_time) AS create_date
                    FROM ta.v_user_41
                    WHERE domain = 'release'
                      AND "#user_id" IS NOT NULL
                      AND create_role_time IS NOT NULL
                      AND DATE(create_role_time) BETWEEN DATE '2026-09-01' AND DATE '2026-11-14'
                      AND DATE_ADD('day', 29, DATE(create_role_time)) < CURRENT_DATE
                ) u
                INNER JOIN ta.v_event_41 ep
                    ON u.user_id = ep."#user_id"
                   AND DATE(ep."#event_time") = u.create_date
                WHERE ep."$part_event" = 'pay_log'
                  AND ep.domain = 'release'
                  AND ep."$part_date" BETWEEN '2026-09-01' AND '2026-11-14'
                  AND COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) > 0.0
                GROUP BY u.user_id, u.create_date
                HAVING SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) > 100.0
            ) r
                ON e."#user_id" = r.user_id
            LEFT JOIN (
                SELECT
                    TRY_CAST(product_id AS BIGINT) AS product_id,
                    CAST(product_name AS VARCHAR) AS product_name,
                    MAX(CAST(product_type_two AS VARCHAR)) AS product_type_two
                FROM ta_ext.product_id_name_41
                WHERE product_id IS NOT NULL AND product_name IS NOT NULL
                GROUP BY TRY_CAST(product_id AS BIGINT), CAST(product_name AS VARCHAR)
            ) cfg
                ON TRY_CAST(e.product_id AS BIGINT) = cfg.product_id
               AND CAST(e.product_name AS VARCHAR) = cfg.product_name
            WHERE e."$part_event" = 'pay_log'
              AND e.domain = 'release'
              AND e."$part_date" >= '2026-09-01'
              AND e."$part_date" < CAST(CURRENT_DATE AS VARCHAR)
              AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
              AND DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 30
        ) t
        GROUP BY GROUPING SETS (
            (life_day, item_name),
            (life_day, r_tier, item_name)
        )
    ) g
) p
INNER JOIN (
    SELECT
        life_day,
        CASE WHEN GROUPING(r_tier) = 1 THEN '0_汇总(>100)' ELSE r_tier END AS r_tier,
        COUNT(DISTINCT user_id) AS active_users
    FROM (
        SELECT
            DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 AS life_day,
            r.r_tier,
            e."#user_id" AS user_id
        FROM ta.v_event_41 e
        INNER JOIN (
            SELECT
                u.user_id,
                u.create_date,
                CASE
                    WHEN SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) <= 300.0 THEN '1_(100,300]'
                    WHEN SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) <= 500.0 THEN '2_(300,500]'
                    WHEN SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) <= 1000.0 THEN '3_(500,1000]'
                    ELSE '4_>1000'
                END AS r_tier
            FROM (
                SELECT "#user_id" AS user_id, DATE(create_role_time) AS create_date
                FROM ta.v_user_41
                WHERE domain = 'release'
                  AND "#user_id" IS NOT NULL
                  AND create_role_time IS NOT NULL
                  AND DATE(create_role_time) BETWEEN DATE '2026-09-01' AND DATE '2026-11-14'
                  AND DATE_ADD('day', 29, DATE(create_role_time)) < CURRENT_DATE
            ) u
            INNER JOIN ta.v_event_41 ep
                ON u.user_id = ep."#user_id"
               AND DATE(ep."#event_time") = u.create_date
            WHERE ep."$part_event" = 'pay_log'
              AND ep.domain = 'release'
              AND ep."$part_date" BETWEEN '2026-09-01' AND '2026-11-14'
              AND COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) > 0.0
            GROUP BY u.user_id, u.create_date
            HAVING SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) > 100.0
        ) r
            ON e."#user_id" = r.user_id
        WHERE e.domain = 'release'
          AND e."$part_event" IN ('in_out_log', 'pay_log')
          AND e."$part_date" >= '2026-09-01'
          AND e."$part_date" < CAST(CURRENT_DATE AS VARCHAR)
          AND DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 30
    ) t
    GROUP BY GROUPING SETS (
        (life_day),
        (life_day, r_tier)
    )
) a
    ON p.life_day = a.life_day
   AND p.r_tier = a.r_tier

UNION ALL

SELECT
    '一步两步' AS "项目",
    p.r_tier AS "首日付费分层",
    p.life_day AS "创角第几天",
    a.active_users AS "当日活跃人数",
    ROUND(p.day_total_amt, 2) AS "当日总付费",
    ROUND(p.day_total_amt * 1.0000 / NULLIF(a.active_users, 0), 2) AS "当日总ARPU",
    p.item_name AS "付费项",
    p.item_payers AS "项目付费人数",
    ROUND(p.item_pay_amt, 2) AS "项目付费金额",
    ROUND(p.item_payers * 1.0000 / NULLIF(a.active_users, 0), 4) AS "项目活跃付费率",
    ROUND(p.item_pay_amt * 1.0000 / NULLIF(a.active_users, 0), 2) AS "项目ARPU",
    ROUND(p.item_pay_amt * 1.0000 / NULLIF(p.day_total_amt, 0), 4) AS "占当日总付费比例"
FROM (
    SELECT
        life_day,
        r_tier,
        item_name,
        item_payers,
        item_pay_amt,
        SUM(item_pay_amt) OVER (PARTITION BY life_day, r_tier) AS day_total_amt
    FROM (
        SELECT
            life_day,
            CASE WHEN GROUPING(r_tier) = 1 THEN '0_汇总(>100)' ELSE r_tier END AS r_tier,
            item_name,
            COUNT(DISTINCT account_id) AS item_payers,
            SUM(pay_amt) AS item_pay_amt
        FROM (
            SELECT
                DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 AS life_day,
                r.r_tier,
                COALESCE(CAST(e.product_name AS VARCHAR), '未分类') AS item_name,
                e."#account_id" AS account_id,
                COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0 AS pay_amt
            FROM ta.v_event_22 e
            INNER JOIN (
                SELECT
                    u.account_id,
                    u.create_date,
                    CASE
                        WHEN SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) <= 300.0 THEN '1_(100,300]'
                        WHEN SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) <= 500.0 THEN '2_(300,500]'
                        WHEN SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) <= 1000.0 THEN '3_(500,1000]'
                        ELSE '4_>1000'
                    END AS r_tier
                FROM (
                    SELECT "#account_id" AS account_id, DATE(FROM_UNIXTIME(create_role_time)) AS create_date
                    FROM ta.v_user_22
                    WHERE domain = 'release'
                      AND create_role_time IS NOT NULL
                      AND DATE(FROM_UNIXTIME(create_role_time)) BETWEEN DATE '2024-08-01' AND DATE '2024-12-31'
                ) u
                INNER JOIN ta.v_event_22 ep
                    ON u.account_id = ep."#account_id"
                   AND DATE(ep."#event_time") = u.create_date
                WHERE ep."$part_event" = 'pay_log'
                  AND ep.domain = 'release'
                  AND ep."$part_date" BETWEEN '2024-08-01' AND '2024-12-31'
                  AND COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) > 0.0
                GROUP BY u.account_id, u.create_date
                HAVING SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) > 100.0
            ) r
                ON e."#account_id" = r.account_id
            WHERE e."$part_event" = 'pay_log'
              AND e.domain = 'release'
              AND e."$part_date" BETWEEN '2024-08-01' AND '2025-01-30'
              AND COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0
              AND DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 30
        ) t
        GROUP BY GROUPING SETS (
            (life_day, item_name),
            (life_day, r_tier, item_name)
        )
    ) g
) p
INNER JOIN (
    SELECT
        life_day,
        CASE WHEN GROUPING(r_tier) = 1 THEN '0_汇总(>100)' ELSE r_tier END AS r_tier,
        COUNT(DISTINCT account_id) AS active_users
    FROM (
        SELECT
            DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 AS life_day,
            r.r_tier,
            e."#account_id" AS account_id
        FROM ta.v_event_22 e
        INNER JOIN (
            SELECT
                u.account_id,
                u.create_date,
                CASE
                    WHEN SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) <= 300.0 THEN '1_(100,300]'
                    WHEN SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) <= 500.0 THEN '2_(300,500]'
                    WHEN SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) <= 1000.0 THEN '3_(500,1000]'
                    ELSE '4_>1000'
                END AS r_tier
            FROM (
                SELECT "#account_id" AS account_id, DATE(FROM_UNIXTIME(create_role_time)) AS create_date
                FROM ta.v_user_22
                WHERE domain = 'release'
                  AND create_role_time IS NOT NULL
                  AND DATE(FROM_UNIXTIME(create_role_time)) BETWEEN DATE '2024-08-01' AND DATE '2024-12-31'
            ) u
            INNER JOIN ta.v_event_22 ep
                ON u.account_id = ep."#account_id"
               AND DATE(ep."#event_time") = u.create_date
            WHERE ep."$part_event" = 'pay_log'
              AND ep.domain = 'release'
              AND ep."$part_date" BETWEEN '2024-08-01' AND '2024-12-31'
              AND COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) > 0.0
            GROUP BY u.account_id, u.create_date
            HAVING SUM(COALESCE(TRY_CAST(ep.payment AS DOUBLE), 0.0) / 100.0) > 100.0
        ) r
            ON e."#account_id" = r.account_id
        WHERE e.domain = 'release'
          AND e."$part_event" IN ('log_in_out', 'pay_log')
          AND e."$part_date" BETWEEN '2024-08-01' AND '2025-01-30'
          AND DATE_DIFF('day', r.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 30
    ) t
    GROUP BY GROUPING SETS (
        (life_day),
        (life_day, r_tier)
    )
) a
    ON p.life_day = a.life_day
   AND p.r_tier = a.r_tier

ORDER BY
    "项目" ASC,
    "首日付费分层" ASC,
    "创角第几天" ASC,
    "项目付费金额" DESC
