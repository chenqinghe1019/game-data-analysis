
WITH
-- 1. 两期活动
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

-- 2. 内充用户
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

-- 4. 玩家基础信息
-- 剔除内充
user_base AS (
    SELECT
        CAST(u."#account_id" AS VARCHAR) AS account_id,
        MIN(
            TRY_CAST(u.create_role_time AS TIMESTAMP)
        ) AS create_time,
        MIN(
            DATE(u.server_open_time)
        ) AS server_open_date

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

-- 5. 活动活跃玩家
-- 开服第8天起
-- 活动期间至少有一次in_out_log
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

-- 6. 活动开始前VIP
vip_before AS (
    SELECT
        a.activity_sort,
        a.account_id,

        MAX_BY(
            TRY_CAST(e."after" AS BIGINT),
            e."#event_time"
        ) FILTER (
            WHERE TRY_CAST(e."after" AS BIGINT)
                  IS NOT NULL
        ) AS vip_level

    FROM active_user a

    LEFT JOIN ta.v_event_41 e
        ON CAST(e."#account_id" AS VARCHAR)
            = a.account_id

       AND e."domain" = 'release'
       AND e."$part_event" = 'vip_change_log'

       AND e."$part_date" >=
           CAST(a.server_open_date AS VARCHAR)

       AND e."$part_date" <
           CAST(a.start_date AS VARCHAR)

       AND e."#event_time" <
           CAST(a.start_date AS TIMESTAMP)

    GROUP BY 1, 2
),

-- 7. 英雄历史事件
-- 统计创角至活动结束
-- 不仅限于活动期间的事件
hero_events AS (
    SELECT
        a.activity_sort,
        a.account_id,
        a.start_date,

        COALESCE(
            NULLIF(
                TRIM(CAST(e."ins_id" AS VARCHAR)),
                ''
            ),
            '__missing_ins_id__'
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

       AND e."$part_date" >=
           CAST(DATE(a.create_time) AS VARCHAR)

       AND e."$part_date" <=
           CAST(a.end_date AS VARCHAR)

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

      AND (
          TRIM(CAST(e."role_id" AS VARCHAR))
              = a.hero_name

          OR

          TRY_CAST(e."role_id" AS BIGINT)
              = a.hero_id
      )
),

-- 8. 每个英雄实例的活动前状态
-- 以及活动期间最高星级
hero_instance AS (
    SELECT
        activity_sort,
        account_id,
        ins_id,

        -- 活动前是否仍然持有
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

        -- 活动前最后一次有效星级
        MAX_BY(
            star_value,
            event_time
        ) FILTER (
            WHERE event_time <
                CAST(start_date AS TIMESTAMP)
              AND star_value IS NOT NULL
        ) AS star_before,

        -- 活动期间达到的最高星级
        MAX(
            CASE
                WHEN event_time >=
                    CAST(start_date AS TIMESTAMP)
                THEN star_value
            END
        ) AS period_max_star,

        -- 活动期间获得英雄
        MAX(
            CASE
                WHEN event_time >=
                    CAST(start_date AS TIMESTAMP)
                 AND event_type = 'role_obtain_log'
                    THEN 1
                ELSE 0
            END
        ) AS period_obtain,

        -- 活动期间升星次数
        SUM(
            CASE
                WHEN event_time >=
                    CAST(start_date AS TIMESTAMP)
                 AND event_type = 'role_upstar_log'
                    THEN 1
                ELSE 0
            END
        ) AS period_upstar_times,

        -- 活动期间是否出现星级变化
        MAX(
            CASE
                WHEN event_time >=
                    CAST(start_date AS TIMESTAMP)
                 AND event_type IN (
                     'role_upstar_log',
                     'role_back_star_log'
                 )
                    THEN 1
                ELSE 0
            END
        ) AS period_star_change

    FROM hero_events
    GROUP BY 1, 2, 3
),

-- 9. 玩家维度的英雄星级
-- 多个英雄实例取最高星级
hero_player AS (
    SELECT
        a.activity_sort,
        a.account_id,

        -- 活动前仍然持有的实例数
        SUM(
            CASE
                WHEN h.owned_before = 1 THEN 1
                ELSE 0
            END
        ) AS owned_before_count,

        -- 活动前最高星级
        MAX(
            CASE
                WHEN h.owned_before = 1
                    THEN h.star_before
            END
        ) AS before_max_star,

        -- 活动期间最高星级
        -- 包含活动前已经持有的星级
        MAX(
            CASE
                WHEN h.owned_before = 1
                    THEN GREATEST(
                        COALESCE(h.star_before, -1.0),
                        COALESCE(h.period_max_star, -1.0)
                    )

                WHEN h.period_obtain = 1
                    THEN h.period_max_star

                ELSE NULL
            END
        ) AS period_peak_star,

        MAX(
            COALESCE(h.period_obtain, 0)
        ) AS has_obtain,

        SUM(
            COALESCE(h.period_upstar_times, 0)
        ) AS upstar_times,

        MAX(
            COALESCE(h.period_star_change, 0)
        ) AS has_star_change,

        MAX(
            CASE
                WHEN h.ins_id = '__missing_ins_id__'
                    THEN 1
                ELSE 0
            END
        ) AS missing_ins_id

    FROM active_user a

    LEFT JOIN hero_instance h
        ON a.activity_sort = h.activity_sort
       AND a.account_id = h.account_id

    GROUP BY 1, 2
),

-- 10. 活动期间付费
-- 全部付费 + 符合战令商品筛选的付费
pay_stats AS (
    SELECT
        a.activity_sort,
        a.account_id,

        SUM(
            (
                COALESCE(
                    TRY_CAST(e."payment" AS DOUBLE), 0
                )
                +
                COALESCE(
                    TRY_CAST(e."token_payment" AS DOUBLE), 0
                )
            ) / 100.0000
        ) AS total_payment,

        SUM(
            CASE
                WHEN cfg.product_id IS NOT NULL
                    THEN (
                        COALESCE(
                            TRY_CAST(e."payment" AS DOUBLE), 0
                        )
                        +
                        COALESCE(
                            TRY_CAST(e."token_payment" AS DOUBLE), 0
                        )
                    ) / 100.0000
                ELSE 0
            END
        ) AS pass_payment

    FROM active_user a

    INNER JOIN ta.v_event_41 e
        ON CAST(e."#account_id" AS VARCHAR)
            = a.account_id

       AND e."$part_date" BETWEEN
           CAST(a.start_date AS VARCHAR)
           AND CAST(a.end_date AS VARCHAR)

    LEFT JOIN (
        SELECT DISTINCT
            TRY_CAST(product_id AS BIGINT) AS product_id,
            CAST(product_name AS VARCHAR) AS product_name
        FROM ta_ext.product_id_name_41
        WHERE product_id IS NOT NULL
          AND product_name IS NOT NULL
          AND REGEXP_LIKE(
              COALESCE(
                  CAST(product_type_two AS VARCHAR),
                  ''
              ),
              '${Selector:selector1}'
          )
    ) cfg
        ON TRY_CAST(e."product_id" AS BIGINT)
            = cfg.product_id

       AND CAST(e."product_name" AS VARCHAR)
            = cfg.product_name

    WHERE e."$part_date"
          BETWEEN '2026-10-11' AND '2026-10-29'

      AND e."domain" = 'release'
      AND e."$part_event" = 'pay_log'
      AND e."#account_id" IS NOT NULL

      AND e."#event_time" >= a.create_time

      AND DATE(e."#event_time")
          BETWEEN a.start_date AND a.end_date

      AND DATE(e."#event_time") >=
          DATE_ADD(
              'day',
              7,
              a.server_open_date
          )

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

-- 11. 玩家统一打标签
user_detail AS (
    SELECT
        a.activity_sort,
        a.activity_name,
        a.hero_name,
        a.account_id,

        -- 活动前VIP
        CASE
            WHEN COALESCE(v.vip_level, 0)
                 BETWEEN 0 AND 3 THEN 'a.V0-V3'

            WHEN COALESCE(v.vip_level, 0)
                 BETWEEN 4 AND 6 THEN 'b.V4-V6'

            WHEN COALESCE(v.vip_level, 0)
                 BETWEEN 7 AND 9 THEN 'c.V7-V9'

            ELSE 'd.V10+'
        END AS vip_group,

        CASE
            WHEN COALESCE(v.vip_level, 0)
                 BETWEEN 0 AND 3 THEN 1
            WHEN COALESCE(v.vip_level, 0)
                 BETWEEN 4 AND 6 THEN 2
            WHEN COALESCE(v.vip_level, 0)
                 BETWEEN 7 AND 9 THEN 3
            ELSE 4
        END AS vip_sort,

        -- 活动前最高星级
        CASE
            WHEN COALESCE(h.owned_before_count, 0) = 0
                THEN '未持有'

            WHEN h.before_max_star IS NULL
                THEN '星级未知'

            ELSE CONCAT(
                CAST(
                    CAST(h.before_max_star AS BIGINT)
                    AS VARCHAR
                ),
                '星'
            )
        END AS before_star_group,

        CASE
            WHEN COALESCE(h.owned_before_count, 0) = 0
                THEN -1

            WHEN h.before_max_star IS NULL
                THEN 0

            ELSE CAST(h.before_max_star AS BIGINT)
        END AS before_star_sort,

        -- 最高星级提升
        CASE
            WHEN COALESCE(h.owned_before_count, 0) = 0
                 AND COALESCE(h.has_obtain, 0) = 1
                THEN '期间新获得'

            WHEN COALESCE(h.owned_before_count, 0) = 0
                 AND COALESCE(h.has_star_change, 0) = 1
                THEN '初始状态待核验'

            WHEN COALESCE(h.owned_before_count, 0) = 0
                THEN '期间未获得'

            WHEN h.before_max_star IS NULL
                THEN '星级未知'

            WHEN COALESCE(
                h.period_peak_star,
                h.before_max_star
            ) <= h.before_max_star
                THEN '未提升'

            WHEN COALESCE(
                h.period_peak_star,
                h.before_max_star
            ) - h.before_max_star < 2
                THEN '提升1星'

            WHEN COALESCE(
                h.period_peak_star,
                h.before_max_star
            ) - h.before_max_star < 3
                THEN '提升2星'

            WHEN COALESCE(
                h.period_peak_star,
                h.before_max_star
            ) - h.before_max_star < 5
                THEN '提升3-4星'

            ELSE '提升5星及以上'
        END AS growth_group,

        CASE
            WHEN COALESCE(h.owned_before_count, 0) = 0
                 AND COALESCE(h.has_obtain, 0) = 1
                THEN 9

            WHEN COALESCE(h.owned_before_count, 0) = 0
                 AND COALESCE(h.has_star_change, 0) = 1
                THEN 10

            WHEN COALESCE(h.owned_before_count, 0) = 0
                THEN 11

            WHEN h.before_max_star IS NULL
                THEN 12

            WHEN COALESCE(
                h.period_peak_star,
                h.before_max_star
            ) <= h.before_max_star
                THEN 0

            WHEN COALESCE(
                h.period_peak_star,
                h.before_max_star
            ) - h.before_max_star < 2
                THEN 1

            WHEN COALESCE(
                h.period_peak_star,
                h.before_max_star
            ) - h.before_max_star < 3
                THEN 2

            WHEN COALESCE(
                h.period_peak_star,
                h.before_max_star
            ) - h.before_max_star < 5
                THEN 3

            ELSE 4
        END AS growth_sort,

        CASE
            WHEN COALESCE(h.owned_before_count, 0) = 0
                 AND COALESCE(h.has_obtain, 0) = 1
                THEN 1
            ELSE 0
        END AS new_obtain_flag,

        CASE
            WHEN COALESCE(h.upstar_times, 0) > 0
                THEN 1
            ELSE 0
        END AS upstar_flag,

        COALESCE(h.upstar_times, 0) AS upstar_times,

        COALESCE(h.missing_ins_id, 0)
            AS missing_ins_id,

        COALESCE(p.total_payment, 0)
            AS total_payment,

        COALESCE(p.pass_payment, 0)
            AS pass_payment

    FROM active_user a

    LEFT JOIN vip_before v
        ON a.activity_sort = v.activity_sort
       AND a.account_id = v.account_id

    LEFT JOIN hero_player h
        ON a.activity_sort = h.activity_sort
       AND a.account_id = h.account_id

    LEFT JOIN pay_stats p
        ON a.activity_sort = p.activity_sort
       AND a.account_id = p.account_id
),

-- 12. 分组汇总
stats AS (
    SELECT
        activity_sort,
        activity_name,
        hero_name,

        CASE
            WHEN GROUPING(vip_group) = 1
                THEN '汇总'
            ELSE vip_group
        END AS vip_group,

        CASE
            WHEN GROUPING(vip_group) = 1
                THEN 0
            ELSE vip_sort
        END AS vip_sort,

        CASE
            WHEN GROUPING(before_star_group) = 1
                THEN '全部'
            ELSE before_star_group
        END AS before_star_group,

        CASE
            WHEN GROUPING(before_star_group) = 1
                THEN -2
            ELSE before_star_sort
        END AS before_star_sort,

        CASE
            WHEN GROUPING(growth_group) = 1
                THEN '全部'
            ELSE growth_group
        END AS growth_group,

        CASE
            WHEN GROUPING(growth_group) = 1
                THEN -1
            ELSE growth_sort
        END AS growth_sort,

        COUNT(*) AS active_users,

        SUM(new_obtain_flag) AS new_obtain_users,

        SUM(upstar_flag) AS upstar_users,

        SUM(upstar_times) AS upstar_times,

        SUM(missing_ins_id) AS missing_ins_id_users,

        SUM(
            CASE
                WHEN pass_payment > 0 THEN 1
                ELSE 0
            END
        ) AS pass_pay_users,

        COALESCE(
            SUM(pass_payment), 0
        ) AS pass_pay_amount,

        SUM(
            CASE
                WHEN total_payment > 0 THEN 1
                ELSE 0
            END
        ) AS total_pay_users,

        COALESCE(
            SUM(total_payment), 0
        ) AS total_pay_amount

    FROM user_detail

    GROUP BY GROUPING SETS (
        -- VIP + 活动前星级 + 提升幅度
        (
            activity_sort,
            activity_name,
            hero_name,
            vip_group,
            vip_sort,
            before_star_group,
            before_star_sort,
            growth_group,
            growth_sort
        ),

        -- 不拆VIP，汇总星级和提升幅度
        (
            activity_sort,
            activity_name,
            hero_name,
            before_star_group,
            before_star_sort,
            growth_group,
            growth_sort
        ),

        -- 每期活动总体汇总
        (
            activity_sort,
            activity_name,
            hero_name
        )
    )
)

-- 13. 最终结果
SELECT
    s.activity_name AS "活动名称",

    s.hero_name AS "对应英雄",

    s.vip_group AS "活动前VIP层级",

    s.before_star_group AS "活动前最高星级",

    s.growth_group AS "区间最高星级提升",

    s.active_users AS "活跃人数",

    s.new_obtain_users AS "区间首次获得人数",

    s.upstar_users AS "区间升星人数",

    s.upstar_times AS "区间升星次数",

    s.missing_ins_id_users AS "实例ID缺失角色数",

    s.pass_pay_users AS "战令购买人数",

    ROUND(
        s.pass_pay_users * 1.0000
        / NULLIF(s.active_users, 0),
        4
    ) AS "战令购买率",

    ROUND(
        s.pass_pay_amount, 2
    ) AS "战令付费金额",

    ROUND(
        s.pass_pay_amount * 1.0000
        / NULLIF(s.active_users, 0),
        2
    ) AS "战令ARPU",

    s.total_pay_users AS "区间全部付费人数",

    ROUND(
        s.total_pay_users * 1.0000
        / NULLIF(s.active_users, 0),
        4
    ) AS "区间全部付费率",

    ROUND(
        s.total_pay_amount, 2
    ) AS "区间全部付费金额",

    ROUND(
        s.total_pay_amount * 1.0000
        / NULLIF(s.active_users, 0),
        2
    ) AS "区间全部付费ARPU"

FROM stats s

ORDER BY
    s.activity_sort,
    s.before_star_sort,
    s.growth_sort,
    s.vip_sort
