-- =============================================================================
-- 弯月勇者（数数项目 44）：1测~5测 开服前 N 天（默认 D7 / D14）付费小类 × 付费项目表现
-- 口径更新：剔除代金券（product_type_two = '代金券'），纳入现金 + 代币实际消费（payment > 0 取 payment/100，否则 token_payment > 0 取 token_payment/100）
-- -----------------------------------------------------------------------------
-- 1. 测试期次定义（正式服 domain = 'release'，开服当日创角 create_date = server_open_date）：
--    - 1测：2026-06-01 ~ 2026-06-03 | 微信小游戏 | ad_platform = 'bytedance', channel_id = '3057310'
--    - 2测：2026-08-29 ~ 2026-09-02 | 微信小游戏 | ad_platform = 'bytedance', channel_id = '3057310'
--    - 3测：2026-10-26 ~ 2026-10-28 | 微信小游戏 | ad_platform = 'bytedance', channel_id = '3057310'
--    - 4测：2026-11-21 ~ 2026-11-26 | 微信小游戏 | ad_platform = 'bytedance', channel_id = '3057310'
--    - 5测：2026-12-01 ~ 2026-12-04 | 抖音小游戏 | ad_platform = 'bytedance', channel_id = '3057315'
-- 2. 核心指标：
--    - 付费人数：开服前 N 天内购买过该付费项目（现金或代币）的去重成熟角色数
--    - 付费人数占比：该项目付费人数 / 该测试期次开服前 N 天大盘总付费人数（同口径剔除代金券）
--    - 新增渗透率：该项目付费人数 / 该测试期次开服前 N 天成熟角色数
--    - 项目累计LTV贡献：该项目累计消费（元） / 成熟角色数
--    - 付费玩家ARPPU：该项目累计消费（元） / 该项目付费人数
-- =============================================================================

SELECT
    item_agg.test_batch AS "测试期次",
    item_agg.platform_name AS "平台",
    item_agg.open_days AS "开服天数",
    item_agg.product_type_one AS "付费大类",
    item_agg.product_type_two AS "付费小类",
    item_agg.product_id AS "付费项目ID",
    item_agg.product_name AS "付费项目",
    cohort_base.mature_role_cnt AS "成熟角色数",
    cohort_pay.total_pay_role_cnt AS "大盘付费人数",
    item_agg.item_pay_role_cnt AS "付费人数",
    CAST(ROUND(item_agg.item_pay_role_cnt * 1.0000 / NULLIF(cohort_pay.total_pay_role_cnt, 0), 4) AS DECIMAL(18, 4)) AS "付费人数占比",
    CAST(ROUND(item_agg.item_pay_role_cnt * 1.0000 / NULLIF(cohort_base.mature_role_cnt, 0), 4) AS DECIMAL(18, 4)) AS "新增渗透率",
    CAST(ROUND(item_agg.item_pay_amt, 2) AS DECIMAL(18, 2)) AS "项目累计付费",
    CAST(ROUND(item_agg.item_pay_amt * 1.0000 / NULLIF(cohort_base.mature_role_cnt, 0), 4) AS DECIMAL(18, 4)) AS "项目累计LTV贡献",
    CAST(ROUND(item_agg.item_pay_amt * 1.0000 / NULLIF(item_agg.item_pay_role_cnt, 0), 2) AS DECIMAL(18, 2)) AS "付费玩家ARPPU"
FROM (
    -- 1. 按测试期次 × 开服天数 × 付费项目聚合（已剔除代金券，含现金+代币实际消费）
    SELECT
        c.test_batch,
        c.batch_sort,
        c.platform_name,
        d.open_days,
        COALESCE(cfg.product_type_one, '未配置') AS product_type_one,
        COALESCE(cfg.product_type_two, '未配置') AS product_type_two,
        p.product_id,
        COALESCE(cfg.cfg_name, CONCAT('未配置礼包_', p.product_id)) AS product_name,
        COUNT(DISTINCT c.account_id) AS item_pay_role_cnt,
        SUM(p.day_pay) AS item_pay_amt
    FROM (
        SELECT
            u.account_id,
            u.server_open_date,
            CASE
                WHEN u.server_open_date BETWEEN DATE '2026-06-01' AND DATE '2026-06-03' AND u.channel_id = '3057310' THEN '1测'
                WHEN u.server_open_date BETWEEN DATE '2026-08-29' AND DATE '2026-09-02' AND u.channel_id = '3057310' THEN '2测'
                WHEN u.server_open_date BETWEEN DATE '2026-10-26' AND DATE '2026-10-28' AND u.channel_id = '3057310' THEN '3测'
                WHEN u.server_open_date BETWEEN DATE '2026-11-21' AND DATE '2026-11-26' AND u.channel_id = '3057310' THEN '4测'
                WHEN u.server_open_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-04' AND u.channel_id = '3057315' THEN '5测'
            END AS test_batch,
            CASE
                WHEN u.server_open_date BETWEEN DATE '2026-06-01' AND DATE '2026-06-03' AND u.channel_id = '3057310' THEN 1
                WHEN u.server_open_date BETWEEN DATE '2026-08-29' AND DATE '2026-09-02' AND u.channel_id = '3057310' THEN 2
                WHEN u.server_open_date BETWEEN DATE '2026-10-26' AND DATE '2026-10-28' AND u.channel_id = '3057310' THEN 3
                WHEN u.server_open_date BETWEEN DATE '2026-11-21' AND DATE '2026-11-26' AND u.channel_id = '3057310' THEN 4
                WHEN u.server_open_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-04' AND u.channel_id = '3057315' THEN 5
            END AS batch_sort,
            CASE WHEN u.channel_id = '3057315' THEN '抖音小游戏' ELSE '微信小游戏' END AS platform_name
        FROM (
            SELECT
                CAST(v."#account_id" AS VARCHAR) AS account_id,
                CAST(v."channel_id" AS VARCHAR) AS channel_id,
                COALESCE(
                    DATE(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP)),
                    DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE)))
                ) AS create_date,
                COALESCE(
                    DATE(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS TIMESTAMP)),
                    DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS DOUBLE)))
                ) AS server_open_date
            FROM ta.v_user_44 v
            WHERE v."domain" = 'release'
              AND v."#account_id" IS NOT NULL
              AND v."create_role_time" IS NOT NULL
              AND v."server_open_time" IS NOT NULL
              AND v."ad_platform" = 'bytedance'
              AND CAST(v."channel_id" AS VARCHAR) IN ('3057310', '3057315')
        ) u
        WHERE u.create_date = u.server_open_date
          AND (
              (u.server_open_date BETWEEN DATE '2026-06-01' AND DATE '2026-06-03' AND u.channel_id = '3057310')
              OR (u.server_open_date BETWEEN DATE '2026-08-29' AND DATE '2026-09-02' AND u.channel_id = '3057310')
              OR (u.server_open_date BETWEEN DATE '2026-10-26' AND DATE '2026-10-28' AND u.channel_id = '3057310')
              OR (u.server_open_date BETWEEN DATE '2026-11-21' AND DATE '2026-11-26' AND u.channel_id = '3057310')
              OR (u.server_open_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-04' AND u.channel_id = '3057315')
          )
    ) c
    INNER JOIN (
        SELECT open_days
        FROM UNNEST(ARRAY[7, 14]) AS t(open_days)
    ) d
        ON DATE_ADD('day', d.open_days - 1, c.server_open_date) <= DATE_ADD('day', -1, CURRENT_DATE)
    INNER JOIN (
        SELECT
            CAST(p."#account_id" AS VARCHAR) AS account_id,
            DATE(p."#event_time") AS pay_date,
            COALESCE(
                CAST(TRY_CAST(p."product_id" AS BIGINT) AS VARCHAR),
                NULLIF(TRIM(CAST(p."product_id" AS VARCHAR)), ''),
                '未获取'
            ) AS product_id,
            SUM(
                CASE
                    WHEN COALESCE(TRY_CAST(p."payment" AS DOUBLE), 0) > 0
                        THEN COALESCE(TRY_CAST(p."payment" AS DOUBLE), 0) / 100.0000
                    WHEN COALESCE(TRY_CAST(p."token_payment" AS DOUBLE), 0) > 0
                        THEN COALESCE(TRY_CAST(p."token_payment" AS DOUBLE), 0) / 100.0000
                    ELSE 0.0
                END
            ) AS day_pay
        FROM ta.v_event_44 p
        WHERE p."$part_event" = 'pay_log'
          AND p."#account_id" IS NOT NULL
          AND (
              COALESCE(TRY_CAST(p."payment" AS DOUBLE), 0) > 0
              OR COALESCE(TRY_CAST(p."token_payment" AS DOUBLE), 0) > 0
          )
          AND (
              p."$part_date" BETWEEN '2026-06-01' AND '2026-06-16'
              OR p."$part_date" BETWEEN '2026-08-29' AND '2026-09-15'
              OR p."$part_date" BETWEEN '2026-10-26' AND '2026-11-10'
              OR p."$part_date" BETWEEN '2026-11-21' AND '2026-12-17'
          )
        GROUP BY
            CAST(p."#account_id" AS VARCHAR),
            DATE(p."#event_time"),
            COALESCE(
                CAST(TRY_CAST(p."product_id" AS BIGINT) AS VARCHAR),
                NULLIF(TRIM(CAST(p."product_id" AS VARCHAR)), ''),
                '未获取'
            )
    ) p
        ON p.account_id = c.account_id
       AND p.pay_date >= c.server_open_date
       AND p.pay_date <= DATE_ADD('day', d.open_days - 1, c.server_open_date)
    LEFT JOIN (
        SELECT
            COALESCE(
                CAST(TRY_CAST("product_id" AS BIGINT) AS VARCHAR),
                TRIM(CAST("product_id" AS VARCHAR))
            ) AS product_id,
            MAX(NULLIF(TRIM(CAST("product_type_one" AS VARCHAR)), '')) AS product_type_one,
            MAX(NULLIF(TRIM(CAST("product_type_two" AS VARCHAR)), '')) AS product_type_two,
            MAX(NULLIF(TRIM(CAST("product_name" AS VARCHAR)), '')) AS cfg_name
        FROM ta_ext.product_id_44
        WHERE "product_id" IS NOT NULL
        GROUP BY 1
    ) cfg
        ON cfg.product_id = p.product_id
    WHERE COALESCE(cfg.product_type_two, '') <> '代金券'
    GROUP BY
        c.test_batch,
        c.batch_sort,
        c.platform_name,
        d.open_days,
        COALESCE(cfg.product_type_one, '未配置'),
        COALESCE(cfg.product_type_two, '未配置'),
        p.product_id,
        COALESCE(cfg.cfg_name, CONCAT('未配置礼包_', p.product_id))
) item_agg

-- 2. 各测试期次 × 开服天数 成熟角色数（LTV 贡献分母）
INNER JOIN (
    SELECT
        c.test_batch,
        d.open_days,
        COUNT(DISTINCT c.account_id) AS mature_role_cnt
    FROM (
        SELECT
            u.account_id,
            u.server_open_date,
            CASE
                WHEN u.server_open_date BETWEEN DATE '2026-06-01' AND DATE '2026-06-03' AND u.channel_id = '3057310' THEN '1测'
                WHEN u.server_open_date BETWEEN DATE '2026-08-29' AND DATE '2026-09-02' AND u.channel_id = '3057310' THEN '2测'
                WHEN u.server_open_date BETWEEN DATE '2026-10-26' AND DATE '2026-10-28' AND u.channel_id = '3057310' THEN '3测'
                WHEN u.server_open_date BETWEEN DATE '2026-11-21' AND DATE '2026-11-26' AND u.channel_id = '3057310' THEN '4测'
                WHEN u.server_open_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-04' AND u.channel_id = '3057315' THEN '5测'
            END AS test_batch
        FROM (
            SELECT
                CAST(v."#account_id" AS VARCHAR) AS account_id,
                CAST(v."channel_id" AS VARCHAR) AS channel_id,
                COALESCE(
                    DATE(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP)),
                    DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE)))
                ) AS create_date,
                COALESCE(
                    DATE(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS TIMESTAMP)),
                    DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS DOUBLE)))
                ) AS server_open_date
            FROM ta.v_user_44 v
            WHERE v."domain" = 'release'
              AND v."#account_id" IS NOT NULL
              AND v."create_role_time" IS NOT NULL
              AND v."server_open_time" IS NOT NULL
              AND v."ad_platform" = 'bytedance'
              AND CAST(v."channel_id" AS VARCHAR) IN ('3057310', '3057315')
        ) u
        WHERE u.create_date = u.server_open_date
          AND (
              (u.server_open_date BETWEEN DATE '2026-06-01' AND DATE '2026-06-03' AND u.channel_id = '3057310')
              OR (u.server_open_date BETWEEN DATE '2026-08-29' AND DATE '2026-09-02' AND u.channel_id = '3057310')
              OR (u.server_open_date BETWEEN DATE '2026-10-26' AND DATE '2026-10-28' AND u.channel_id = '3057310')
              OR (u.server_open_date BETWEEN DATE '2026-11-21' AND DATE '2026-11-26' AND u.channel_id = '3057310')
              OR (u.server_open_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-04' AND u.channel_id = '3057315')
          )
    ) c
    INNER JOIN (
        SELECT open_days
        FROM UNNEST(ARRAY[7, 14]) AS t(open_days)
    ) d
        ON DATE_ADD('day', d.open_days - 1, c.server_open_date) <= DATE_ADD('day', -1, CURRENT_DATE)
    GROUP BY
        c.test_batch,
        d.open_days
) cohort_base
    ON cohort_base.test_batch = item_agg.test_batch
   AND cohort_base.open_days = item_agg.open_days

-- 3. 各测试期次 × 开服天数 大盘总付费人数（同口径：剔除代金券，含现金+代币）
INNER JOIN (
    SELECT
        c.test_batch,
        d.open_days,
        COUNT(DISTINCT c.account_id) AS total_pay_role_cnt
    FROM (
        SELECT
            u.account_id,
            u.server_open_date,
            CASE
                WHEN u.server_open_date BETWEEN DATE '2026-06-01' AND DATE '2026-06-03' AND u.channel_id = '3057310' THEN '1测'
                WHEN u.server_open_date BETWEEN DATE '2026-08-29' AND DATE '2026-09-02' AND u.channel_id = '3057310' THEN '2测'
                WHEN u.server_open_date BETWEEN DATE '2026-10-26' AND DATE '2026-10-28' AND u.channel_id = '3057310' THEN '3测'
                WHEN u.server_open_date BETWEEN DATE '2026-11-21' AND DATE '2026-11-26' AND u.channel_id = '3057310' THEN '4测'
                WHEN u.server_open_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-04' AND u.channel_id = '3057315' THEN '5测'
            END AS test_batch
        FROM (
            SELECT
                CAST(v."#account_id" AS VARCHAR) AS account_id,
                CAST(v."channel_id" AS VARCHAR) AS channel_id,
                COALESCE(
                    DATE(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS TIMESTAMP)),
                    DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."create_role_time" AS VARCHAR) AS DOUBLE)))
                ) AS create_date,
                COALESCE(
                    DATE(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS TIMESTAMP)),
                    DATE(FROM_UNIXTIME(TRY_CAST(CAST(v."server_open_time" AS VARCHAR) AS DOUBLE)))
                ) AS server_open_date
            FROM ta.v_user_44 v
            WHERE v."domain" = 'release'
              AND v."#account_id" IS NOT NULL
              AND v."create_role_time" IS NOT NULL
              AND v."server_open_time" IS NOT NULL
              AND v."ad_platform" = 'bytedance'
              AND CAST(v."channel_id" AS VARCHAR) IN ('3057310', '3057315')
        ) u
        WHERE u.create_date = u.server_open_date
          AND (
              (u.server_open_date BETWEEN DATE '2026-06-01' AND DATE '2026-06-03' AND u.channel_id = '3057310')
              OR (u.server_open_date BETWEEN DATE '2026-08-29' AND DATE '2026-09-02' AND u.channel_id = '3057310')
              OR (u.server_open_date BETWEEN DATE '2026-10-26' AND DATE '2026-10-28' AND u.channel_id = '3057310')
              OR (u.server_open_date BETWEEN DATE '2026-11-21' AND DATE '2026-11-26' AND u.channel_id = '3057310')
              OR (u.server_open_date BETWEEN DATE '2026-12-01' AND DATE '2026-12-04' AND u.channel_id = '3057315')
          )
    ) c
    INNER JOIN (
        SELECT open_days
        FROM UNNEST(ARRAY[7, 14]) AS t(open_days)
    ) d
        ON DATE_ADD('day', d.open_days - 1, c.server_open_date) <= DATE_ADD('day', -1, CURRENT_DATE)
    INNER JOIN (
        SELECT
            CAST(p."#account_id" AS VARCHAR) AS account_id,
            DATE(p."#event_time") AS pay_date,
            COALESCE(
                CAST(TRY_CAST(p."product_id" AS BIGINT) AS VARCHAR),
                NULLIF(TRIM(CAST(p."product_id" AS VARCHAR)), ''),
                '未获取'
            ) AS product_id
        FROM ta.v_event_44 p
        WHERE p."$part_event" = 'pay_log'
          AND p."#account_id" IS NOT NULL
          AND (
              COALESCE(TRY_CAST(p."payment" AS DOUBLE), 0) > 0
              OR COALESCE(TRY_CAST(p."token_payment" AS DOUBLE), 0) > 0
          )
          AND (
              p."$part_date" BETWEEN '2026-06-01' AND '2026-06-16'
              OR p."$part_date" BETWEEN '2026-08-29' AND '2026-09-15'
              OR p."$part_date" BETWEEN '2026-10-26' AND '2026-11-10'
              OR p."$part_date" BETWEEN '2026-11-21' AND '2026-12-17'
          )
        GROUP BY
            CAST(p."#account_id" AS VARCHAR),
            DATE(p."#event_time"),
            COALESCE(
                CAST(TRY_CAST(p."product_id" AS BIGINT) AS VARCHAR),
                NULLIF(TRIM(CAST(p."product_id" AS VARCHAR)), ''),
                '未获取'
            )
    ) p_act
        ON p_act.account_id = c.account_id
       AND p_act.pay_date >= c.server_open_date
       AND p_act.pay_date <= DATE_ADD('day', d.open_days - 1, c.server_open_date)
    LEFT JOIN (
        SELECT
            COALESCE(
                CAST(TRY_CAST("product_id" AS BIGINT) AS VARCHAR),
                TRIM(CAST("product_id" AS VARCHAR))
            ) AS product_id,
            MAX(NULLIF(TRIM(CAST("product_type_two" AS VARCHAR)), '')) AS product_type_two
        FROM ta_ext.product_id_44
        WHERE "product_id" IS NOT NULL
        GROUP BY 1
    ) cfg_act
        ON cfg_act.product_id = p_act.product_id
    WHERE COALESCE(cfg_act.product_type_two, '') <> '代金券'
    GROUP BY
        c.test_batch,
        d.open_days
) cohort_pay
    ON cohort_pay.test_batch = item_agg.test_batch
   AND cohort_pay.open_days = item_agg.open_days

ORDER BY
    item_agg.open_days,
    item_agg.batch_sort,
    "项目累计LTV贡献" DESC;
