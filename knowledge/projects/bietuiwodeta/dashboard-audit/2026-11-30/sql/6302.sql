
WITH
-- 1. 账号首次创角信息
first_role AS (
    SELECT
        CAST("nb_open_id" AS VARCHAR) AS nb_open_id,
        DATE(MIN("create_role_time")) AS reg_day,
        MIN("create_role_time") AS first_role_time,

        MIN_BY(
            CAST("channel_id" AS VARCHAR),
            "create_role_time"
        ) AS active_channel,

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

-- 2. 新增日期筛选 + 进游流程版本
cohort AS (
    SELECT
        nb_open_id,
        reg_day,
        ad_platform,
        CASE
            when first_role_time >TIMESTAMP '2026-11-19 19:37:20' then '进游流程v3（回退v1）'
            WHEN first_role_time >
                 TIMESTAMP '2026-11-19 13:18:00'
            THEN '进游流程v2'
            ELSE '进游流程v1'
        END AS flow_version
    FROM (
        SELECT
            *,
            CAST(reg_day AS VARCHAR) AS "$part_date"
        FROM first_role
    ) t
    WHERE ${PartDate:date1}
      AND active_channel NOT IN ('0', '10000')
),

-- 3. 角色和账号映射
role_map AS (
    SELECT DISTINCT
        CAST("#account_id" AS VARCHAR) AS role_id,
        CAST("nb_open_id" AS VARCHAR) AS nb_open_id
    FROM ta.v_user_51
    WHERE "#account_id" IS NOT NULL
      AND "nb_open_id" IS NOT NULL
),

-- 4. 新增首日及次日事件
base_event AS (
    SELECT
        c.reg_day,
        c.ad_platform,
        c.flow_version,
        c.nb_open_id,

        DATE(e."$part_date") AS event_day,
        e."#event_time" AS event_time,
        e."$part_event" AS event_name,

        TRY_CAST(e."map_id" AS BIGINT) AS map_id,
        TRY_CAST(e."payment" AS DOUBLE) AS payment,
        CAST(e."payment_method" AS VARCHAR) AS payment_method,
        CAST(e."product_name" AS VARCHAR) AS product_name

    FROM ta.v_event_51 e

    INNER JOIN role_map r
        ON CAST(e."#account_id" AS VARCHAR) = r.role_id

    INNER JOIN cohort c
        ON r.nb_open_id = c.nb_open_id
       AND DATE(e."$part_date") BETWEEN
           c.reg_day AND DATE_ADD('day', 1, c.reg_day)

    WHERE e."$part_event" IN (
        'ta_app_start',
        'ta_app_end',
        'active_log',
        'create_role',
        'Login',
        'in_out_log',
        'battle_start',
        'battle_result',
        'pay_log'
    )

    AND (
        e."$part_event" NOT IN (
            'battle_start',
            'battle_result'
        )
        OR TRY_CAST(e."map_id" AS BIGINT)
           BETWEEN 10001 AND 10009
    )
),

-- 5. 各节点人数，包含次留
daily_count AS (
    SELECT
        reg_day,
        flow_version,
        ad_platform,

        -- 新增
        COUNT(DISTINCT IF(
            event_day = reg_day
            AND event_name IN (
                'ta_app_start',
                'ta_app_end',
                'active_log',
                'create_role',
                'Login',
                'in_out_log'
            ),
            nb_open_id, NULL
        )) AS "新增",

        -- 1-1
        COUNT(DISTINCT IF(
            event_day = reg_day
            AND event_name = 'battle_start'
            AND map_id = 10001,
            nb_open_id, NULL
        )) AS "1-1战斗开始",

        COUNT(DISTINCT IF(
            event_day = reg_day
            AND event_name = 'battle_result'
            AND map_id = 10001,
            nb_open_id, NULL
        )) AS "1-1战斗结算",

        -- 1-2
        COUNT(DISTINCT IF(
            event_day = reg_day
            AND event_name = 'battle_start'
            AND map_id = 10002,
            nb_open_id, NULL
        )) AS "1-2战斗开始",

        COUNT(DISTINCT IF(
            event_day = reg_day
            AND event_name = 'battle_result'
            AND map_id = 10002,
            nb_open_id, NULL
        )) AS "1-2战斗结算",

        -- 1-3
        COUNT(DISTINCT IF(
            event_day = reg_day
            AND event_name = 'battle_start'
            AND map_id = 10003,
            nb_open_id, NULL
        )) AS "1-3战斗开始",

        COUNT(DISTINCT IF(
            event_day = reg_day
            AND event_name = 'battle_result'
            AND map_id = 10003,
            nb_open_id, NULL
        )) AS "1-3战斗结算",

        -- 首日付费
        COUNT(DISTINCT IF(
            event_day = reg_day
            AND event_name = 'pay_log'
            AND payment_method = '现金购买'
            AND payment > 0,
            nb_open_id, NULL
        )) AS "首日付费",

        -- 次留：新增次日登录
        COUNT(DISTINCT IF(
            event_day = DATE_ADD('day', 1, reg_day)
            AND event_name = 'in_out_log',
            nb_open_id, NULL
        )) AS "次留"

    FROM base_event
    GROUP BY 1, 2, 3
),

-- 6. 首日首次购买特惠6元时间
special_first_pay AS (
    SELECT
        nb_open_id,
        MIN(event_time) AS first_pay_time

    FROM base_event

    WHERE event_day = reg_day
      AND event_name = 'pay_log'
      AND product_name = '特惠6元'
      AND payment > 0

    GROUP BY 1
),

-- 7. 判断购买前的主线进度
special_before_pay AS (
    SELECT
        p.nb_open_id,

        -- 购买前最后一次1-3/2-1结算
        MAX_BY(
            e.map_id,
            e.event_time
        ) FILTER (
            WHERE e.event_name = 'battle_result'
        ) AS last_result_map,

        -- 购买前是否进入2-1
        MAX(
            CASE
                WHEN e.map_id = 10004
                 AND e.event_name IN (
                     'battle_start',
                     'battle_result'
                 )
                THEN 1
                ELSE 0
            END
        ) AS entered_2_1

    FROM special_first_pay p

    LEFT JOIN base_event e
        ON p.nb_open_id = e.nb_open_id
       AND e.event_day = e.reg_day
       AND e.event_time < p.first_pay_time
       AND e.event_name IN (
           'battle_start',
           'battle_result'
       )
       AND e.map_id IN (10003, 10004)

    GROUP BY 1
),

-- 8. 特惠6元符合条件的购买人数
special_count AS (
    SELECT
        c.reg_day,
        c.flow_version,
        c.ad_platform,

        COUNT(DISTINCT IF(
            s.last_result_map = 10003
            AND COALESCE(s.entered_2_1, 0) = 0,
            c.nb_open_id,
            NULL
        )) AS special_pay_users

    FROM cohort c

    LEFT JOIN special_before_pay s
        ON c.nb_open_id = s.nb_open_id

    GROUP BY 1, 2, 3
)

-- 9. 最终指标
SELECT
    d.reg_day AS "新增时间",
    d.flow_version AS "进游流程版本",
    d.ad_platform AS "媒体平台",

    -- 人数
    d."新增",
    d."1-1战斗开始",
    d."1-1战斗结算",
    d."1-2战斗开始",
    d."1-2战斗结算",
    d."1-3战斗开始",
    d."1-3战斗结算",
    d."首日付费",
    d."次留",

    -- 关卡漏斗
    COALESCE(ROUND(
        d."1-1战斗开始" * 1.0000
        / NULLIF(d."新增", 0), 4
    ), 0) AS "1-1开始漏斗%",

    COALESCE(ROUND(
        d."1-1战斗结算" * 1.0000
        / NULLIF(d."新增", 0), 4
    ), 0) AS "1-1结算漏斗%",

    COALESCE(ROUND(
        d."1-2战斗开始" * 1.0000
        / NULLIF(d."新增", 0), 4
    ), 0) AS "1-2开始漏斗%",

    COALESCE(ROUND(
        d."1-2战斗结算" * 1.0000
        / NULLIF(d."新增", 0), 4
    ), 0) AS "1-2结算漏斗%",

    COALESCE(ROUND(
        d."1-3战斗开始" * 1.0000
        / NULLIF(d."新增", 0), 4
    ), 0) AS "1-3开始漏斗%",

    COALESCE(ROUND(
        d."1-3战斗结算" * 1.0000
        / NULLIF(d."新增", 0), 4
    ), 0) AS "1-3结算漏斗%",

    -- 首日付费率
    COALESCE(ROUND(
        d."首日付费" * 1.0000
        / NULLIF(d."新增", 0), 4
    ), 0) AS "付费率%",

    -- 次日留存率
    COALESCE(ROUND(
        d."次留" * 1.0000
        / NULLIF(d."新增", 0), 4
    ), 0) AS "次留%",

    -- 1-3特惠6元付费率
    COALESCE(ROUND(
        s.special_pay_users * 1.0000
        / NULLIF(d."1-3战斗结算", 0), 4
    ), 0) AS "1-3付费率"

FROM daily_count d

LEFT JOIN special_count s
    ON d.reg_day = s.reg_day
   AND d.flow_version = s.flow_version
   AND d.ad_platform = s.ad_platform

ORDER BY
    "新增时间" DESC,
    "进游流程版本",
    "媒体平台"
