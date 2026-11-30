
WITH
-- 1. 两期战令配置
activity_cfg AS (
    SELECT
        1 AS activity_sort,
        '天使双战令' AS activity_name,
        '天使神加百列' AS hero_name,
        4022 AS hero_id,
        DATE '2026-10-11' AS start_date,
        DATE '2026-10-16' AS end_date

    UNION ALL

    SELECT
        2,
        '末日战令',
        '火刃剑圣',
        2020,
        DATE '2026-10-24',
        DATE '2026-10-29'
),

-- 2. 内充用户v2
internal_users AS (
    SELECT DISTINCT
        "#user_id"
    FROM ta.user_result_cluster_41
    WHERE cluster_name = 'cohort_20260705_114557'
      AND "#user_id" IS NOT NULL
),

-- 3. 英雄初始星级配置
hero_cfg AS (
    SELECT
        CAST("heroname" AS VARCHAR) AS hero_name,
        MAX(TRY_CAST("star" AS DOUBLE)) AS init_star
    FROM ta_ext.heroid_41
    WHERE "heroname" IS NOT NULL
    GROUP BY 1
),

-- 4. 角色基础信息，排除内充
user_base AS (
    SELECT
        CAST(u."#account_id" AS VARCHAR) AS account_id,
        MIN(
            TRY_CAST(u.create_role_time AS TIMESTAMP)
        ) AS create_time,
        MIN(DATE(u.server_open_time)) AS server_open_date

    FROM ta.v_user_41 u

    LEFT JOIN internal_users i
        ON u."#user_id" = i."#user_id"

    WHERE u.domain = 'release'
      AND u."#account_id" IS NOT NULL
      AND u."#user_id" IS NOT NULL
      AND u.create_role_time IS NOT NULL
      AND u.server_open_time IS NOT NULL
      AND i."#user_id" IS NULL

    GROUP BY 1
),

-- 5. 两期活动活跃角色
-- 区间内存在in_out_log
-- 登录当天开服天数>7
active_user AS (
    SELECT DISTINCT
        a.activity_sort,
        a.activity_name,
        a.hero_name,
        a.hero_id,
        a.start_date,
        a.end_date,
        u.account_id,
        u.create_time,
        u.server_open_date

    FROM ta.v_event_41 e

    INNER JOIN user_base u
        ON CAST(e."#account_id" AS VARCHAR)
            = u.account_id

    INNER JOIN activity_cfg a
        ON e."$part_date" BETWEEN
            CAST(a.start_date AS VARCHAR)
            AND CAST(a.end_date AS VARCHAR)

    WHERE e."$part_date"
          BETWEEN '2026-10-11' AND '2026-10-29'

      AND e."domain" = 'release'
      AND e."$part_event" = 'in_out_log'
      AND e."#account_id" IS NOT NULL

      AND e."#event_time" >= u.create_time

      AND DATE(e."#event_time")
          BETWEEN a.start_date AND a.end_date

      AND DATE(e."#event_time") >=
          DATE_ADD('day', 7, u.server_open_date)
),

-- 6. 对应英雄的历史获得、升星、回退、消耗日志
-- 从开服至活动结束
-- 用于还原活动开始前持有的星级
hero_logs AS (
    SELECT
        a.activity_sort,
        a.account_id,
        a.start_date,

        COALESCE(
            NULLIF(
                TRIM(CAST(e."ins_id" AS VARCHAR)),
                ''
            ),
            '__missing_instance__'
        ) AS ins_id,

        e."#event_time" AS event_time,
        e."$part_event" AS event_type,

        CASE
            WHEN e."$part_event" = 'role_obtain_log'
                THEN COALESCE(
                    TRY_CAST(e."init_star" AS DOUBLE),
                    h.init_star
                )

            WHEN e."$part_event" IN (
                'role_upstar_log',
                'role_back_star_log'
            )
                THEN TRY_CAST(e."nstar" AS DOUBLE)

            ELSE NULL
        END AS star_value

    FROM active_user a

    INNER JOIN ta.v_event_41 e
        ON CAST(e."#account_id" AS VARCHAR)
            = a.account_id

       AND e."$part_date" BETWEEN
           CAST(a.server_open_date AS VARCHAR)
           AND CAST(a.end_date AS VARCHAR)

       AND e."#event_time" >= a.create_time

       AND e."#event_time" <
           CAST(
               DATE_ADD('day', 1, a.end_date)
               AS TIMESTAMP
           )

    LEFT JOIN hero_cfg h
        ON TRIM(CAST(e."role_id" AS VARCHAR))
            = h.hero_name

    WHERE e."$part_date" <= '2026-10-29'
      AND e."domain" = 'release'

      AND e."$part_event" IN (
          'role_obtain_log',
          'role_upstar_log',
          'role_back_star_log',
          'role_lost_log'
      )

      AND e."#account_id" IS NOT NULL

      -- 下方了role_id可能上报英雄名称
      AND (
          TRIM(CAST(e."role_id" AS VARCHAR))
              = a.hero_name

          OR

          TRY_CAST(e."role_id" AS BIGINT)
              = a.hero_id
      )
),

-- 7. 按英雄实例还原星级状态
hero_instance AS (
    SELECT
        activity_sort,
        account_id,
        ins_id,

        -- 活动开始前最后一次英雄状态
        MAX_BY(
            CASE
                WHEN event_type = 'role_lost_log'
                    THEN 0
                ELSE 1
            END,
            event_time
        ) FILTER (
            WHERE event_time <
                CAST(start_date AS TIMESTAMP)
        ) AS owned_before,

        -- 活动开始前最近一次有效星级
        MAX_BY(
            star_value,
            event_time
        ) FILTER (
            WHERE event_time <
                CAST(start_date AS TIMESTAMP)
              AND star_value IS NOT NULL
        ) AS star_before,

        -- 活动期间出现过的最高星级
        MAX(
            CASE
                WHEN event_time >=
                    CAST(start_date AS TIMESTAMP)
                THEN star_value
            END
        ) AS period_max_star,

        -- 活动期间是否有获得、升星、回退记录
        MAX(
            CASE
                WHEN event_time >=
                    CAST(start_date AS TIMESTAMP)
                 AND event_type IN (
                     'role_obtain_log',
                     'role_upstar_log',
                     'role_back_star_log'
                 )
                    THEN 1
                ELSE 0
            END
        ) AS has_hero_event,

        -- 活动期间是否获得过英雄
        MAX(
            CASE
                WHEN event_time >=
                    CAST(start_date AS TIMESTAMP)
                 AND event_type = 'role_obtain_log'
                    THEN 1
                ELSE 0
            END
        ) AS has_obtain,

        -- 活动期间是否发生升星
        MAX(
            CASE
                WHEN event_time >=
                    CAST(start_date AS TIMESTAMP)
                 AND event_type = 'role_upstar_log'
                    THEN 1
                ELSE 0
            END
        ) AS has_upstar

    FROM hero_logs
    GROUP BY 1, 2, 3
),

-- 8. 每个玩家对应英雄的最高星级
-- 多个同名英雄实例取最高
-- 活动开始前已经持有的英雄也纳入
hero_player AS (
    SELECT
        a.activity_sort,
        a.account_id,

        MAX(
            CASE
                WHEN COALESCE(h.owned_before, 0) = 1
                  OR COALESCE(h.has_hero_event, 0) = 1
                    THEN 1
                ELSE 0
            END
        ) AS has_hero,

        MAX(
            CASE
                WHEN COALESCE(h.owned_before, 0) = 1
                    THEN NULLIF(
                        GREATEST(
                            COALESCE(h.star_before, -1.0),
                            COALESCE(h.period_max_star, -1.0)
                        ),
                        -1.0
                    )
                ELSE h.period_max_star
            END
        ) AS max_star,

        MAX(COALESCE(h.has_obtain, 0)) AS has_obtain,
        MAX(COALESCE(h.has_upstar, 0)) AS has_upstar

    FROM active_user a

    LEFT JOIN hero_instance h
        ON a.activity_sort = h.activity_sort
       AND a.account_id = h.account_id

    GROUP BY 1, 2
),

-- 9. 活动期间全部付费
-- 包含现金和代币
-- 不限制商品类型
-- 仅统计活动对应活跃玩家
pay_stats AS (
    SELECT
        a.activity_sort,
        a.account_id,

        SUM(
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
            ) / 100.0000
        ) AS payment_amount

    FROM ta.v_event_41 e

    INNER JOIN active_user a
        ON CAST(e."#account_id" AS VARCHAR)
            = a.account_id

       AND e."$part_date" BETWEEN
           CAST(a.start_date AS VARCHAR)
           AND CAST(a.end_date AS VARCHAR)

    WHERE e."$part_date"
          BETWEEN '2026-10-11' AND '2026-10-29'

      AND e."domain" = 'release'
      AND e."$part_event" = 'pay_log'
      AND e."#account_id" IS NOT NULL

      AND e."#event_time" >= a.create_time

      AND DATE(e."#event_time")
          BETWEEN a.start_date AND a.end_date

      AND DATE(e."#event_time") >=
          DATE_ADD('day', 7, a.server_open_date)

      AND (
          COALESCE(
              TRY_CAST(e."payment" AS DOUBLE), 0
          ) > 0

          OR

          COALESCE(
              TRY_CAST(e."token_payment" AS DOUBLE), 0
          ) > 0
      )

    GROUP BY 1, 2
),

-- 10. 玩家维度合并英雄星级与付费
user_detail AS (
    SELECT
        a.activity_sort,
        a.activity_name,
        a.hero_name,
        a.start_date,
        a.end_date,
        a.account_id,

        CASE
            WHEN COALESCE(h.has_hero, 0) = 0
                THEN -1
            WHEN h.max_star IS NULL
                THEN 0
            ELSE CAST(h.max_star AS BIGINT)
        END AS star_sort,

        CASE
            WHEN COALESCE(h.has_hero, 0) = 0
                THEN '未获取'
            WHEN h.max_star IS NULL
                THEN '星级未知'
            ELSE CONCAT(
                CAST(CAST(h.max_star AS BIGINT) AS VARCHAR),
                '星'
            )
        END AS star_group,

        COALESCE(h.has_hero, 0) AS has_hero,
        COALESCE(h.has_obtain, 0) AS has_obtain,
        COALESCE(h.has_upstar, 0) AS has_upstar,

        COALESCE(p.payment_amount, 0) AS payment_amount

    FROM active_user a

    LEFT JOIN hero_player h
        ON a.activity_sort = h.activity_sort
       AND a.account_id = h.account_id

    LEFT JOIN pay_stats p
        ON a.activity_sort = p.activity_sort
       AND a.account_id = p.account_id
),

-- 11. 最高星级维度汇总
stats AS (
    SELECT
        activity_sort,
        activity_name,
        hero_name,
        start_date,
        end_date,

        CASE
            WHEN GROUPING(star_group) = 1
                THEN -2
            ELSE star_sort
        END AS star_sort,

        CASE
            WHEN GROUPING(star_group) = 1
                THEN '汇总'
            ELSE star_group
        END AS star_group,

        COUNT(*) AS active_users,

        SUM(has_hero) AS hero_users,
        SUM(has_obtain) AS obtain_users,
        SUM(has_upstar) AS upstar_users,

        SUM(
            CASE
                WHEN payment_amount > 0
                    THEN 1
                ELSE 0
            END
        ) AS pay_users,

        COALESCE(
            SUM(payment_amount),
            0
        ) AS pay_amount

    FROM user_detail

    GROUP BY GROUPING SETS (
        (
            activity_sort,
            activity_name,
            hero_name,
            start_date,
            end_date,
            star_sort,
            star_group
        ),
        (
            activity_sort,
            activity_name,
            hero_name,
            start_date,
            end_date
        )
    )
)

-- 12. 最终结果
SELECT
    s.activity_name AS "活动名称",
    s.hero_name AS "对应英雄",
    s.start_date AS "活动开始日期",
    s.end_date AS "活动结束日期",

    s.star_group AS "区间最高星级",

    s.active_users AS "分组活跃人数",

    MAX(
        CASE
            WHEN s.star_sort = -2
                THEN s.active_users
        END
    ) OVER (
        PARTITION BY s.activity_sort
    ) AS "活动总活跃人数",

    ROUND(
        s.active_users * 1.0000
        /
        NULLIF(
            MAX(
                CASE
                    WHEN s.star_sort = -2
                        THEN s.active_users
                END
            ) OVER (
                PARTITION BY s.activity_sort
            ),
            0
        ),
        4
    ) AS "星级人数占比",

    s.hero_users AS "英雄持有或曾持有人数",

    s.obtain_users AS "区间获得英雄人数",

    s.upstar_users AS "区间升星人数",

    s.pay_users AS "付费人数",

    ROUND(
        s.pay_users * 1.0000
        / NULLIF(s.active_users, 0),
        4
    ) AS "付费率",

    ROUND(
        s.pay_amount,
        2
    ) AS "付费金额",

    ROUND(
        s.pay_amount * 1.0000
        / NULLIF(s.active_users, 0),
        2
    ) AS "人均付费金额",

    ROUND(
        s.pay_amount * 1.0000
        / NULLIF(s.pay_users, 0),
        2
    ) AS "ARPPU"

FROM stats s

ORDER BY
    s.activity_sort,
    s.star_sort
