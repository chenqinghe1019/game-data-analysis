WITH
-- 1. 别推我的塔：全历史首次创角
first_role_51 AS (
    SELECT
        CAST("nb_open_id" AS VARCHAR) AS nb_open_id,
        MIN("create_role_time") AS first_create_time,
        MIN_BY(
            COALESCE(
                NULLIF(TRIM(CAST("ad_platform" AS VARCHAR)), ''),
                '自然量'
            ),
            "create_role_time"
        ) AS ad_platform
    FROM ta.v_user_51
    WHERE "nb_open_id" IS NOT NULL
      AND "create_role_time" IS NOT NULL
    GROUP BY 1
),

-- 2. 下方了：全历史首次创角
first_role_41 AS (
    SELECT
        CAST("nb_open_id" AS VARCHAR) AS nb_open_id,
        MIN("create_role_time") AS first_create_time,
        MIN_BY(
            COALESCE(
                NULLIF(TRIM(CAST("ad_platform" AS VARCHAR)), ''),
                '自然量'
            ),
            "create_role_time"
        ) AS ad_platform,
        MIN_BY(
            CAST("channel_id" AS VARCHAR),
            "create_role_time"
        ) AS active_channel
    FROM ta.v_user_41
    WHERE "nb_open_id" IS NOT NULL
      AND "create_role_time" IS NOT NULL
    GROUP BY 1
),

-- 3. 别推我的塔新增：仅tencent
cohort_51 AS (
    SELECT
        '别推我的塔' AS game_name,
        nb_open_id,
        first_create_time,
        DATE(first_create_time) AS reg_day,
        ad_platform
    FROM (
        SELECT
            *,
            CAST(DATE(first_create_time) AS VARCHAR) AS "$part_date"
        FROM first_role_51
    ) t
    WHERE ${PartDate:date1}
      AND ad_platform = 'tencent'
      AND first_create_time <= DATE_ADD(
          'hour', -24,
          CAST(CURRENT_TIMESTAMP AS TIMESTAMP)
      )
),

-- 4. 下方了新增：仅微信小游戏tencent
cohort_41 AS (
    SELECT
        '下方了' AS game_name,
        nb_open_id,
        first_create_time,
        DATE(first_create_time) AS reg_day,
        ad_platform
    FROM (
        SELECT
            *,
            CAST(DATE(first_create_time) AS VARCHAR) AS "$part_date"
        FROM first_role_41
    ) t
    WHERE ${PartDate:date1}
      AND active_channel = '3056211'
      AND ad_platform = 'tencent'
      AND first_create_time <= DATE_ADD(
          'hour', -24,
          CAST(CURRENT_TIMESTAMP AS TIMESTAMP)
      )
),

-- 5. 合并两个项目新增
cohort_all AS (
    SELECT * FROM cohort_51
    UNION ALL
    SELECT * FROM cohort_41
),

-- 6. 别推我的塔24h现金订单（元）
pay_51 AS (
    SELECT
        '别推我的塔' AS game_name,
        c.nb_open_id,
        TRY_CAST(e."payment" AS DOUBLE) AS payment_yuan
    FROM cohort_51 c
    INNER JOIN ta.v_event_51 e
        ON CAST(e."nb_open_id" AS VARCHAR) = c.nb_open_id
       AND e."#event_time" >= c.first_create_time
       AND e."#event_time" < DATE_ADD(
           'hour', 24, c.first_create_time
       )
       AND e."$part_date" BETWEEN
           CAST(c.reg_day AS VARCHAR)
           AND CAST(
               DATE_ADD('day', 1, c.reg_day) AS VARCHAR
           )
    WHERE e."$part_event" = 'pay_log'
      AND e."domain" = 'release'
      AND e."payment_method" = '现金购买'
      AND TRY_CAST(e."payment" AS DOUBLE) > 0
),

-- 7. 下方了24h订单（分转元）
pay_41 AS (
    SELECT
        '下方了' AS game_name,
        c.nb_open_id,
        TRY_CAST(e."payment" AS DOUBLE) / 100.0 AS payment_yuan
    FROM cohort_41 c
    INNER JOIN ta.v_event_41 e
        ON CAST(e."nb_open_id" AS VARCHAR) = c.nb_open_id
       AND e."#event_time" >= c.first_create_time
       AND e."#event_time" < DATE_ADD(
           'hour', 24, c.first_create_time
       )
       AND e."$part_date" BETWEEN
           CAST(c.reg_day AS VARCHAR)
           AND CAST(
               DATE_ADD('day', 1, c.reg_day) AS VARCHAR
           )
    WHERE e."$part_event" = 'pay_log'
      AND e."domain" = 'release'
      AND TRY_CAST(e."payment" AS DOUBLE) > 0
),

-- 8. 合并现金订单
pay_all AS (
    SELECT * FROM pay_51
    UNION ALL
    SELECT * FROM pay_41
),

-- 9. 账号24h付费汇总
pay_24h AS (
    SELECT
        game_name,
        nb_open_id,
        SUM(payment_yuan) AS pay_amount_24h,
        COUNT(*) AS pay_times_24h,
        MAX(
            CASE
                WHEN payment_yuan >= 648 THEN 1
                ELSE 0
            END
        ) AS has_648_order
    FROM pay_all
    GROUP BY 1, 2
),

-- 10. 玩家付费结果
user_result AS (
    SELECT
        c.game_name,
        c.reg_day,
        c.ad_platform,
        c.nb_open_id,
        COALESCE(p.pay_amount_24h, 0) AS pay_amount_24h,
        COALESCE(p.pay_times_24h, 0) AS pay_times_24h,
        COALESCE(p.has_648_order, 0) AS has_648_order
    FROM cohort_all c
    LEFT JOIN pay_24h p
        ON c.game_name = p.game_name
       AND c.nb_open_id = p.nb_open_id
)

-- 11. 双项目对比
SELECT
    game_name AS "游戏",
    CAST(reg_day AS VARCHAR) AS "新增日期",
    ad_platform AS "媒体平台",

    COUNT(*) AS "新增人数",

    COUNT_IF(
        pay_amount_24h > 0
    ) AS "24h付费人数",

    ROUND(
        SUM(pay_amount_24h), 2
    ) AS "24h现金流水",

    ROUND(
        SUM(pay_amount_24h)
        / NULLIF(COUNT_IF(pay_amount_24h > 0), 0),
        2
    ) AS "24hARPPU",

    SUM(pay_times_24h) AS "24h付费次数",

    ROUND(
        SUM(pay_times_24h) * 1.0
        / NULLIF(COUNT_IF(pay_amount_24h > 0), 0),
        2
    ) AS "24h人均付费频次",

    COUNT_IF(
        has_648_order = 1
    ) AS "648档位及以上购买人数",

    COUNT_IF(
        pay_amount_24h >= 648
    ) AS "24h累计付费≥648人数",

    CAST(
        COUNT_IF(has_648_order = 1) * 1.0000
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(18,4)
    ) AS "648档位及以上购买率",

    CAST(
        COUNT_IF(pay_amount_24h >= 648) * 1.0000
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(18,4)
    ) AS "24h累计付费≥648占比",

    CAST(
        COUNT_IF(pay_amount_24h > 0) * 1.0000
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(18,4)
    ) AS "24h付费率"

FROM user_result
GROUP BY 1, 2, 3
ORDER BY 2, 1, 3