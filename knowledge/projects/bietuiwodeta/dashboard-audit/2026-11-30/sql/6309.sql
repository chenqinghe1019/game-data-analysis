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
        ) AS ad_platform,

        MIN_BY(
            CAST("channel_id" AS VARCHAR),
            "create_role_time"
        ) AS active_channel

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

-- 3. 别推我的塔：tencent新增
cohort_51 AS (
    SELECT
        '别推我的塔' AS game_name,
        nb_open_id,
        first_create_time,
        DATE(first_create_time) AS reg_day,
        ad_platform,
        active_channel

    FROM (
        SELECT
            *,
            CAST(DATE(first_create_time) AS VARCHAR) AS "$part_date"
        FROM first_role_51
    ) t

    WHERE ${PartDate:date1}
      AND ad_platform = 'tencent'
      AND first_create_time <= DATE_ADD(
          'hour',
          -24,
          CAST(CURRENT_TIMESTAMP AS TIMESTAMP)
      )
),

-- 4. 下方了：微小tencent新增
cohort_41 AS (
    SELECT
        '下方了' AS game_name,
        nb_open_id,
        first_create_time,
        DATE(first_create_time) AS reg_day,
        ad_platform,
        active_channel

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
          'hour',
          -24,
          CAST(CURRENT_TIMESTAMP AS TIMESTAMP)
      )
),

-- 5. 合并两个项目新增玩家
cohort_all AS (
    SELECT * FROM cohort_51
    UNION ALL
    SELECT * FROM cohort_41
),

-- 6. 别推我的塔：24h现金订单
-- payment单位为元，不除以100
pay_51 AS (
    SELECT
        '别推我的塔' AS game_name,
        c.nb_open_id,
        e."#event_time" AS pay_time,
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
               DATE_ADD('day', 1, c.reg_day)
               AS VARCHAR
           )

    WHERE e."$part_event" = 'pay_log'
      AND e."domain" = 'release'
      AND e."payment_method" = '现金购买'
      AND TRY_CAST(e."payment" AS DOUBLE) > 0
),

-- 7. 下方了：24h现金订单
-- payment单位为分，除以100转元
pay_41 AS (
    SELECT
        '下方了' AS game_name,
        c.nb_open_id,
        e."#event_time" AS pay_time,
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
               DATE_ADD('day', 1, c.reg_day)
               AS VARCHAR
           )

    WHERE e."$part_event" = 'pay_log'
      AND e."domain" = 'release'
      AND TRY_CAST(e."payment" AS DOUBLE) > 0
),

-- 8. 合并两个项目的现金订单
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

        MIN(pay_time) AS first_pay_time,

        MAX(pay_time) AS last_pay_time,

        MAX(payment_yuan) AS max_single_payment,

        COUNT_IF(
            payment_yuan >= 648
        ) AS pay_648_times,

        SUM(
            CASE
                WHEN payment_yuan >= 648
                THEN payment_yuan
                ELSE 0
            END
        ) AS pay_648_amount

    FROM pay_all
    GROUP BY 1, 2
)

-- 10. 双项目玩家明细
SELECT
    c.game_name AS "游戏",

    CAST(c.reg_day AS VARCHAR) AS "新增日期",

    c.nb_open_id AS "nb_open_id",

    c.first_create_time AS "首次创角时间",

    c.active_channel AS "激活渠道",

    c.ad_platform AS "媒体平台",

    CASE
        WHEN COALESCE(p.pay_amount_24h, 0) > 0
        THEN '是'
        ELSE '否'
    END AS "24h是否付费",

    ROUND(
        COALESCE(p.pay_amount_24h, 0),
        2
    ) AS "24h累计付费金额",

    COALESCE(
        p.pay_times_24h, 0
    ) AS "24h付费次数",

    p.first_pay_time AS "24h首次付费时间",

    p.last_pay_time AS "24h末次付费时间",

    ROUND(
        COALESCE(p.max_single_payment, 0),
        2
    ) AS "24h最大单笔付费",

    COALESCE(
        p.pay_648_times, 0
    ) AS "648档位及以上购买次数",

    ROUND(
        COALESCE(p.pay_648_amount, 0),
        2
    ) AS "648档位及以上购买金额",

    CASE
        WHEN COALESCE(p.pay_648_times, 0) > 0
        THEN '是'
        ELSE '否'
    END AS "是否购买648档位及以上",

    CASE
        WHEN COALESCE(p.pay_amount_24h, 0) >= 648
        THEN '是'
        ELSE '否'
    END AS "24h累计付费是否达到648"

FROM cohort_all c

LEFT JOIN pay_24h p
    ON c.game_name = p.game_name
   AND c.nb_open_id = p.nb_open_id

ORDER BY
    c.reg_day,
    c.game_name,
    COALESCE(p.pay_amount_24h, 0) DESC,
    c.nb_open_id