-- 下方了（项目 41）排期活动分阶段阶梯倍率贡献拆解（S2前置后 vs 前置前）
-- 口径说明：
--   1. 分析主体：角色维度（#user_id）。
--   2. 金额口径：消费口径（现金直购 + 代金券实际消费，剔除 product_type_two = '代金券'），按 ta_ext.product_id_name_41 归属全量付费小类。
--   3. 节点阶梯贡献定义：本段活动金额 / 上一节点累计总盘子（例如 D22_30阶梯贡献 = amt_d22_30 / D21累计总盘子），同节点所有小类相加 = 本段总阶梯增量。
--   4. 单次 pay_log 扫描 + 窗口汇总分母（无 CTE），过滤小额前先计算完整节点总盘子以保证分母严格准确。
--   5. 配套 Excel 建表工具：scripts/xlsx_diagnosis_kit.py（node-contrib 子命令）。

SELECT
    rhythm_group AS "对比组",
    product_type_two AS "付费小类",
    ROUND(amt_d1_30 * 1.0000 / NULLIF(m30_users, 0), 3) AS "D1_30_LTV",
    ROUND(amt_d1_30 * 1.0000 / NULLIF(d1_amt_m30, 0), 4) AS "D30总倍率贡献",
    ROUND(amt_d1_30 * 1.0000 / NULLIF(d30_amt_m30, 0), 4) AS "占D30总流水比例",
    ROUND(amt_d6_14 * 1.0000 / NULLIF(d5_amt_m30, 0), 4) AS "D6_14阶梯贡献",
    ROUND(amt_d15_21 * 1.0000 / NULLIF(d14_amt_m30, 0), 4) AS "D15_21阶梯贡献",
    ROUND(amt_d22_30 * 1.0000 / NULLIF(d21_amt_m30, 0), 4) AS "D22_30阶梯贡献",
    ROUND(amt_d31_60 * 1.0000 / NULLIF(d30_amt_m60, 0), 4) AS "D31_60阶梯贡献",
    ROUND(amt_d1_60 * 1.0000 / NULLIF(d1_amt_m60, 0), 4) AS "D60总倍率贡献",
    ROUND(amt_d6_14, 0) AS "D6_14金额",
    ROUND(amt_d15_21, 0) AS "D15_21金额",
    ROUND(amt_d22_30, 0) AS "D22_30金额",
    ROUND(amt_d31_60, 0) AS "D31_60金额(满60)"
FROM (
    SELECT
        i.rhythm_group,
        i.product_type_two,
        u.m30_users,
        i.amt_d6_14,
        i.amt_d15_21,
        i.amt_d22_30,
        i.amt_d1_30,
        i.amt_d31_60,
        i.amt_d1_60,
        SUM(i.amt_d1_m30) OVER (PARTITION BY i.rhythm_group) AS d1_amt_m30,
        SUM(i.amt_d1_5) OVER (PARTITION BY i.rhythm_group) AS d5_amt_m30,
        SUM(i.amt_d1_5 + i.amt_d6_14) OVER (PARTITION BY i.rhythm_group) AS d14_amt_m30,
        SUM(i.amt_d1_5 + i.amt_d6_14 + i.amt_d15_21) OVER (PARTITION BY i.rhythm_group) AS d21_amt_m30,
        SUM(i.amt_d1_30) OVER (PARTITION BY i.rhythm_group) AS d30_amt_m30,
        SUM(i.amt_d1_m60) OVER (PARTITION BY i.rhythm_group) AS d1_amt_m60,
        SUM(i.amt_d1_30_m60) OVER (PARTITION BY i.rhythm_group) AS d30_amt_m60
    FROM (
        SELECT
            c.rhythm_group,
            COALESCE(cfg.product_type_two, '未分类') AS product_type_two,
            SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 1
                THEN CASE WHEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0
                          WHEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) / 100.0
                          ELSE 0.0 END
                ELSE 0.0 END) AS amt_d1_m30,
            SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 5
                THEN CASE WHEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0
                          WHEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) / 100.0
                          ELSE 0.0 END
                ELSE 0.0 END) AS amt_d1_5,
            SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 6 AND 14
                THEN CASE WHEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0
                          WHEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) / 100.0
                          ELSE 0.0 END
                ELSE 0.0 END) AS amt_d6_14,
            SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 15 AND 21
                THEN CASE WHEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0
                          WHEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) / 100.0
                          ELSE 0.0 END
                ELSE 0.0 END) AS amt_d15_21,
            SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 22 AND 30
                THEN CASE WHEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0
                          WHEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) / 100.0
                          ELSE 0.0 END
                ELSE 0.0 END) AS amt_d22_30,
            SUM(CASE WHEN DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 30
                THEN CASE WHEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0
                          WHEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) / 100.0
                          ELSE 0.0 END
                ELSE 0.0 END) AS amt_d1_30,
            SUM(CASE WHEN c.is_m60 = 1 AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 = 1
                THEN CASE WHEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0
                          WHEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) / 100.0
                          ELSE 0.0 END
                ELSE 0.0 END) AS amt_d1_m60,
            SUM(CASE WHEN c.is_m60 = 1 AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 30
                THEN CASE WHEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0
                          WHEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) / 100.0
                          ELSE 0.0 END
                ELSE 0.0 END) AS amt_d1_30_m60,
            SUM(CASE WHEN c.is_m60 = 1 AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 31 AND 60
                THEN CASE WHEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0
                          WHEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) / 100.0
                          ELSE 0.0 END
                ELSE 0.0 END) AS amt_d31_60,
            SUM(CASE WHEN c.is_m60 = 1 AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 60
                THEN CASE WHEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.payment AS DOUBLE), 0.0) / 100.0
                          WHEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) > 0.0 THEN COALESCE(TRY_CAST(e.token_payment AS DOUBLE), 0.0) / 100.0
                          ELSE 0.0 END
                ELSE 0.0 END) AS amt_d1_60
        FROM ta.v_event_41 e
        INNER JOIN (
            SELECT
                "#user_id" AS user_id,
                DATE(create_role_time) AS create_date,
                CASE
                    WHEN DATE(server_open_time) BETWEEN DATE '2026-09-01' AND DATE '2026-09-18'
                        THEN '前置前(6天轮/32-42天进S2)'
                    ELSE 'S2前置后(5天轮/25-31天进S2)'
                END AS rhythm_group,
                CASE WHEN DATE_ADD('day', 59, DATE(create_role_time)) < CURRENT_DATE THEN 1 ELSE 0 END AS is_m60
            FROM ta.v_user_41
            WHERE domain = 'release'
              AND "#user_id" IS NOT NULL
              AND create_role_time IS NOT NULL
              AND server_open_time IS NOT NULL
              AND DATE(server_open_time) BETWEEN DATE '2026-09-01' AND DATE '2026-11-14'
              AND DATE_ADD('day', 29, DATE(create_role_time)) < CURRENT_DATE
        ) c
            ON e."#user_id" = c.user_id
        LEFT JOIN (
            SELECT
                TRY_CAST(product_id AS BIGINT) AS product_id,
                CAST(product_name AS VARCHAR) AS product_name,
                MAX(CAST(product_type_two AS VARCHAR)) AS product_type_two
            FROM ta_ext.product_id_name_41
            WHERE product_id IS NOT NULL
              AND product_name IS NOT NULL
            GROUP BY TRY_CAST(product_id AS BIGINT), CAST(product_name AS VARCHAR)
        ) cfg
            ON TRY_CAST(e.product_id AS BIGINT) = cfg.product_id
           AND CAST(e.product_name AS VARCHAR) = cfg.product_name
        WHERE e."$part_event" = 'pay_log'
          AND e.domain = 'release'
          AND e."$part_date" >= '2026-09-01'
          AND e."$part_date" < CAST(CURRENT_DATE AS VARCHAR)
          AND COALESCE(cfg.product_type_two, '未分类') <> '代金券'
          AND DATE_DIFF('day', c.create_date, DATE(e."#event_time")) + 1 BETWEEN 1 AND 60
        GROUP BY
            c.rhythm_group,
            COALESCE(cfg.product_type_two, '未分类')
    ) i
    INNER JOIN (
        SELECT
            CASE
                WHEN DATE(server_open_time) BETWEEN DATE '2026-09-01' AND DATE '2026-09-18'
                    THEN '前置前(6天轮/32-42天进S2)'
                ELSE 'S2前置后(5天轮/25-31天进S2)'
            END AS rhythm_group,
            COUNT(DISTINCT "#user_id") AS m30_users
        FROM ta.v_user_41
        WHERE domain = 'release'
          AND "#user_id" IS NOT NULL
          AND create_role_time IS NOT NULL
          AND server_open_time IS NOT NULL
          AND DATE(server_open_time) BETWEEN DATE '2026-09-01' AND DATE '2026-11-14'
          AND DATE_ADD('day', 29, DATE(create_role_time)) < CURRENT_DATE
        GROUP BY
            CASE
                WHEN DATE(server_open_time) BETWEEN DATE '2026-09-01' AND DATE '2026-09-18'
                    THEN '前置前(6天轮/32-42天进S2)'
                ELSE 'S2前置后(5天轮/25-31天进S2)'
            END
    ) u
        ON i.rhythm_group = u.rhythm_group
) t
WHERE amt_d1_30 > 10000 OR amt_d1_60 > 10000
ORDER BY
    "对比组" ASC,
    amt_d1_30 DESC
