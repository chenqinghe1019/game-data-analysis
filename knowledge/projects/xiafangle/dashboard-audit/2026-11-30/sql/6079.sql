
WITH
-- 1. 活动自然日范围
activity_period AS (
    SELECT
        MIN(CAST("$part_date" AS DATE)) AS start_date,
        MAX(CAST("$part_date" AS DATE)) AS end_date
    FROM ta.v_event_41
    WHERE ${Selector:selector2}
),

-- 2. 活动商品
product_cfg AS (
    SELECT DISTINCT
        TRY_CAST(product_id AS BIGINT) AS product_id,
        CAST(product_name AS VARCHAR) AS product_name
    FROM ta_ext.product_id_name_41
    WHERE product_id IS NOT NULL
      AND product_name IS NOT NULL
      AND REGEXP_LIKE(
          COALESCE(CAST(product_type_two AS VARCHAR), ''),
          '${Selector:selector1}'
      )
),

-- 3. 全量角色基础信息
user_base AS (
    SELECT
        CAST("#account_id" AS VARCHAR) AS account_id,
        MIN(TRY_CAST(create_role_time AS TIMESTAMP)) AS create_time,
        MIN(DATE(server_open_time)) AS server_open_date,
        MIN_BY(
            CAST(region_id AS VARCHAR),
            TRY_CAST(create_role_time AS TIMESTAMP)
        ) AS region_id
    FROM ta.v_user_41
    WHERE domain = 'release'
      AND "#account_id" IS NOT NULL
      AND region_id IS NOT NULL
      AND create_role_time IS NOT NULL
      AND server_open_time IS NOT NULL
    GROUP BY 1
),

-- 4. 区服开服时间
server_base AS (
    SELECT
        region_id,
        MIN(server_open_date) AS server_open_date
    FROM user_base
    GROUP BY 1
),

-- 5. 活动对应区服
-- 活动结束前达到开服第8天
eligible_servers AS (
    SELECT
        s.region_id,
        s.server_open_date
    FROM server_base s
    CROSS JOIN activity_period a
    WHERE DATE_ADD('day', 7, s.server_open_date)
          <= a.end_date
),

-- 6. 活动开始前VIP
-- 按时间取最后一次有效VIP变更
vip_before AS (
    SELECT
        CAST(v."#account_id" AS VARCHAR) AS account_id,
        MAX_BY(
            TRY_CAST(v."after" AS BIGINT),
            v."#event_time"
        ) FILTER (
            WHERE TRY_CAST(v."after" AS BIGINT) IS NOT NULL
        ) AS vip_level
    FROM ta.v_event_41 v
    CROSS JOIN activity_period a
    WHERE v."domain" = 'release'
      AND v."$part_event" = 'vip_change_log'
      AND v."#account_id" IS NOT NULL
      AND v."$part_date" >= CAST(
          (
              SELECT MIN(server_open_date)
              FROM eligible_servers
          ) AS VARCHAR
      )
      AND v."$part_date" < CAST(a.start_date AS VARCHAR)
      AND v."#event_time" <
          CAST(a.start_date AS TIMESTAMP)
    GROUP BY 1
),

-- 7. VIP分层基础表
-- 包含对应区服全部历史角色
all_user_layer AS (
    SELECT
        u.account_id,
        u.region_id,
        u.create_time,
        s.server_open_date,

        CASE
            WHEN COALESCE(v.vip_level, 0) BETWEEN 0 AND 3
                THEN 'a.V0-V3'
            WHEN COALESCE(v.vip_level, 0) BETWEEN 4 AND 6
                THEN 'b.V4-V6'
            WHEN COALESCE(v.vip_level, 0) BETWEEN 7 AND 9
                THEN 'c.V7-V9'
            ELSE 'd.V10+'
        END AS vip_layer,

        CASE
            WHEN COALESCE(v.vip_level, 0) BETWEEN 0 AND 3 THEN 1
            WHEN COALESCE(v.vip_level, 0) BETWEEN 4 AND 6 THEN 2
            WHEN COALESCE(v.vip_level, 0) BETWEEN 7 AND 9 THEN 3
            ELSE 4
        END AS layer_sort

    FROM user_base u
    INNER JOIN eligible_servers s
        ON u.region_id = s.region_id
    LEFT JOIN vip_before v
        ON u.account_id = v.account_id
),

-- 8. 对应区服历史登录角色
-- 不限制活动日期
-- 不限制开服第8天
-- 统计开服至今至少登录过一次的角色
history_login AS (
    SELECT DISTINCT
        u.account_id
    FROM all_user_layer u
    INNER JOIN ta.v_event_41 e
        ON CAST(e."#account_id" AS VARCHAR)
            = u.account_id
       AND e."#event_time" >=
           GREATEST(
               CAST(u.server_open_date AS TIMESTAMP),
               u.create_time
           )
       AND e."#event_time" <
           CAST(
               DATE_ADD('day', 1, CURRENT_DATE)
               AS TIMESTAMP
           )
    WHERE e."domain" = 'release'
      AND e."$part_event" = 'in_out_log'
      AND e."#account_id" IS NOT NULL
      AND e."$part_date" >= CAST(
          (
              SELECT MIN(server_open_date)
              FROM eligible_servers
          ) AS VARCHAR
      )
      AND e."$part_date" <= CAST(CURRENT_DATE AS VARCHAR)
),

-- 9. 历史登录角色VIP汇总
history_stats AS (
    SELECT
        CASE
            WHEN GROUPING(u.vip_layer) = 1 THEN '汇总'
            ELSE u.vip_layer
        END AS vip_layer,

        COUNT(DISTINCT u.account_id) AS history_login_users

    FROM all_user_layer u
    INNER JOIN history_login h
        ON u.account_id = h.account_id

    GROUP BY GROUPING SETS (
        (u.vip_layer),
        ()
    )
),

-- 10. 活动期间真实活跃角色
-- 必须在活动自然日内登录
-- 登录当天开服天数大于7
activity_active AS (
    SELECT DISTINCT
        u.account_id
    FROM ta.v_event_41 e
    INNER JOIN all_user_layer u
        ON CAST(e."#account_id" AS VARCHAR)
            = u.account_id
    CROSS JOIN activity_period a
    WHERE ${Selector:selector2}
      AND e."domain" = 'release'
      AND e."$part_event" = 'in_out_log'
      AND e."#account_id" IS NOT NULL
      AND e."#event_time" >= u.create_time
      AND DATE(e."#event_time") >=
          DATE_ADD(
              'day',
              7,
              u.server_open_date
          )
      AND DATE(e."#event_time")
          BETWEEN a.start_date AND a.end_date
),

-- 11. 活动付费流水
-- 不强制活动活跃
-- 但要求支付时开服天数大于7
activity_pay_events AS (
    SELECT
        u.account_id,

        (
            COALESCE(
                TRY_CAST(e."payment" AS DOUBLE),
                0
            )
            +
            COALESCE(
                TRY_CAST(e."token_payment" AS DOUBLE),
                0
            )
        ) / 100.0000 AS payment_amount

    FROM ta.v_event_41 e

    INNER JOIN product_cfg cfg
        ON TRY_CAST(e."product_id" AS BIGINT)
            = cfg.product_id
       AND CAST(e."product_name" AS VARCHAR)
            = cfg.product_name

    INNER JOIN all_user_layer u
        ON CAST(e."#account_id" AS VARCHAR)
            = u.account_id

    CROSS JOIN activity_period a

    WHERE ${Selector:selector2}
      AND e."domain" = 'release'
      AND e."$part_event" = 'pay_log'
      AND e."#account_id" IS NOT NULL
      AND e."#event_time" >= u.create_time
      AND DATE(e."#event_time") >=
          DATE_ADD(
              'day',
              7,
              u.server_open_date
          )
      AND DATE(e."#event_time")
          BETWEEN a.start_date AND a.end_date
      AND (
          COALESCE(
              TRY_CAST(e."payment" AS DOUBLE), 0
          ) > 0
          OR
          COALESCE(
              TRY_CAST(e."token_payment" AS DOUBLE), 0
          ) > 0
      )
),

-- 12. 活动角色付费汇总
activity_payment AS (
    SELECT
        account_id,
        SUM(payment_amount) AS payment_amount
    FROM activity_pay_events
    GROUP BY 1
),

-- 13. 活动统计角色
-- 活动结束前已创角的角色
activity_users AS (
    SELECT
        u.account_id,
        u.vip_layer,
        u.layer_sort,

        CASE
            WHEN act.account_id IS NOT NULL THEN 1
            ELSE 0
        END AS is_active,

        COALESCE(
            p.payment_amount,
            0
        ) AS payment_amount

    FROM all_user_layer u
    CROSS JOIN activity_period a

    LEFT JOIN activity_active act
        ON u.account_id = act.account_id

    LEFT JOIN activity_payment p
        ON u.account_id = p.account_id

    WHERE u.create_time <
        CAST(
            DATE_ADD('day', 1, a.end_date)
            AS TIMESTAMP
        )
),

-- 14. 活动VIP汇总
activity_stats AS (
    SELECT
        CASE
            WHEN GROUPING(vip_layer) = 1 THEN '汇总'
            ELSE vip_layer
        END AS vip_layer,

        CASE
            WHEN GROUPING(vip_layer) = 1 THEN 0
            ELSE layer_sort
        END AS layer_sort,

        COUNT(*) AS total_users,

        SUM(is_active) AS active_users,

        SUM(
            CASE
                WHEN payment_amount > 0 THEN 1
                ELSE 0
            END
        ) AS pay_users,

        COALESCE(
            SUM(payment_amount),
            0
        ) AS pay_amount

    FROM activity_users

    GROUP BY GROUPING SETS (
        (vip_layer, layer_sort),
        ()
    )
)

-- 15. 最终输出
SELECT
    ROW_NUMBER() OVER (
        ORDER BY a.layer_sort
    ) AS "序号",

    a.vip_layer AS "VIP层级（活动开始前）",

    d.start_date AS "活动开始日期",
    d.end_date AS "活动结束日期",

    a.total_users AS "符合条件角色数",

    a.active_users AS "活动活跃角色数",

    COALESCE(
        h.history_login_users,
        0
    ) AS "对应区服历史登录角色数",


    ROUND(
        a.pay_amount * 1.0000
        / NULLIF(h.history_login_users, 0),
        4
    ) AS "活动LTV贡献",

    a.pay_users AS "活动付费人数",

    ROUND(
        a.pay_users * 1.0000
        / NULLIF(a.active_users, 0),
        4
    ) AS "活动付费率",

    ROUND(
        a.pay_amount,
        2
    ) AS "活动付费金额",

    ROUND(
        a.pay_amount * 1.0000
        / NULLIF(a.active_users, 0),
        2
    ) AS "活动ARPU",

    ROUND(
        a.pay_amount * 1.0000
        / NULLIF(a.pay_users, 0),
        2
    ) AS "活动ARPPU"

FROM activity_stats a
CROSS JOIN activity_period d

LEFT JOIN history_stats h
    ON a.vip_layer = h.vip_layer

ORDER BY a.layer_sort
