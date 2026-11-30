
WITH config AS (
    SELECT
        DATE '2026-11-16' AS start_day,
        CAST(
            current_timestamp AT TIME ZONE 'Asia/Shanghai'
            AS date
        ) AS today
),

-- 1. 角色媒体映射
account_media AS (
    SELECT
        CAST("#account_id" AS varchar) AS account_id,
        max(nullif(trim(ad_platform), '')) AS ad_platform
    FROM ta.v_user_51
    WHERE "#account_id" IS NOT NULL
    GROUP BY 1
),

-- 2. 切割后首次有效行为对应的角色
first_media_event AS (
    SELECT
        trim(e.nb_open_id) AS player_id,
        min_by(
            CAST(e."#account_id" AS varchar),
            e."#event_time"
        ) FILTER (
            WHERE e."#account_id" IS NOT NULL
        ) AS first_account_id
    FROM ta.v_event_51 e
    CROSS JOIN config c
    WHERE e."$part_date" BETWEEN
          CAST(c.start_day AS varchar)
          AND CAST(c.today AS varchar)
      AND date(e."#event_time")
          BETWEEN c.start_day AND c.today
      AND e.domain = 'release'
      AND nullif(trim(e.nb_open_id), '') IS NOT NULL
      AND e."$part_event" IN (
          'create_role',
          'Register',
          'active_log',
          'Login',
          'in_out_log',
          'pay_log'
      )
    GROUP BY 1
),

-- 3. nb_open_id固定媒体归属
user_media AS (
    SELECT
        f.player_id,
        coalesce(a.ad_platform, '自然量') AS media_name
    FROM first_media_event f
    LEFT JOIN account_media a
        ON f.first_account_id = a.account_id
),

-- 4. 2026-11-16起首次创角与首次Register
-- 优先create_role，Register作为补充
new_player_dates AS (
    SELECT
        trim(e.nb_open_id) AS player_id,

        min(
            IF(
                e."$part_event" = 'create_role',
                date(e."#event_time"),
                NULL
            )
        ) AS create_role_day,

        min(
            IF(
                e."$part_event" = 'Register',
                date(e."#event_time"),
                NULL
            )
        ) AS register_day

    FROM ta.v_event_51 e
    CROSS JOIN config c

    WHERE e."$part_event" IN (
        'create_role',
        'Register'
    )
      AND e.domain = 'release'
      AND nullif(trim(e.nb_open_id), '') IS NOT NULL
      AND e."$part_date" BETWEEN
          CAST(c.start_day AS varchar)
          AND CAST(c.today AS varchar)
      AND date(e."#event_time")
          BETWEEN c.start_day AND c.today

    GROUP BY 1
),

-- 5. 最终新增日期
-- 有create_role取首次create_role
-- 没有create_role才取首次Register
first_new AS (
    SELECT
        player_id,
        coalesce(
            create_role_day,
            register_day
        ) AS reg_day
    FROM new_player_dates
),

-- 6. 每日注册、活跃、付费事件
events AS (
    SELECT
        reg_day AS day,
        player_id,
        true AS is_new,
        false AS is_active,
        false AS is_payer,
        0.0 AS revenue,
        0 AS pay_times
    FROM first_new

    UNION ALL

    SELECT
        date(e."#event_time") AS day,
        trim(e.nb_open_id) AS player_id,
        false AS is_new,
        e."$part_event" = 'in_out_log' AS is_active,
        e."$part_event" = 'pay_log' AS is_payer,
        IF(
            e."$part_event" = 'pay_log',
            coalesce(e.payment, 0),
            0
        ) AS revenue,
        IF(
            e."$part_event" = 'pay_log',
            1,
            0
        ) AS pay_times

    FROM ta.v_event_51 e
    CROSS JOIN config c

    WHERE e."$part_date" BETWEEN
          CAST(c.start_day AS varchar)
          AND CAST(c.today AS varchar)
      AND e.domain = 'release'
      AND nullif(trim(e.nb_open_id), '') IS NOT NULL
      AND (
          e."$part_event" = 'in_out_log'
          OR (
              e."$part_event" = 'pay_log'
              AND e.payment_method = '现金购买'
              AND e.payment > 0
          )
      )
),

-- 7. 每日玩家汇总
daily AS (
    SELECT
        e.day,
        e.player_id,
        bool_or(e.is_new) AS is_new,
        bool_or(e.is_active) AS is_active,
        bool_or(e.is_payer) AS is_payer,
        sum(e.revenue) AS revenue,
        sum(e.pay_times) AS pay_times

    FROM events e
    CROSS JOIN config c

    WHERE e.day BETWEEN c.start_day AND c.today

    GROUP BY 1, 2
),

-- 8. 注册次留
players AS (
    SELECT
        d.*,

        lead(day) OVER player_days
            = day + INTERVAL '1' DAY
        AND lead(is_active) OVER player_days
            AS active_next_day

    FROM daily d

    WINDOW player_days AS (
        PARTITION BY player_id
        ORDER BY day
    )
),

-- 9. 角色与nb_open_id映射
account_map AS (
    SELECT DISTINCT
        CAST("#account_id" AS varchar) AS account_id,
        trim(nb_open_id) AS player_id

    FROM ta.v_user_51

    WHERE "#account_id" IS NOT NULL
      AND nullif(trim(nb_open_id), '') IS NOT NULL
),

-- 10. 付费2留新增人群
-- 与日报使用同一个新增日期和媒体
pay_cohort AS (
    SELECT
        n.player_id,
        n.reg_day,
        coalesce(u.media_name, '自然量') AS media_name

    FROM first_new n

    LEFT JOIN user_media u
        ON n.player_id = u.player_id
),

-- 11. 切割后首次现金付费
-- 保留原参考SQL的付费条件
first_pay AS (
    SELECT
        a.player_id,
        min(date(e."$part_date")) AS first_pay_day

    FROM ta.v_event_51 e

    INNER JOIN account_map a
        ON CAST(e."#account_id" AS varchar)
            = a.account_id

    CROSS JOIN config c

    WHERE e."$part_event" = 'pay_log'
      AND e.payment_method = '现金购买'
      AND e."$part_date" BETWEEN
          CAST(c.start_day AS varchar)
          AND CAST(c.today AS varchar)

    GROUP BY 1
),

-- 12. 登录记录
-- 保留参考SQL登录事件集合
login_days AS (
    SELECT DISTINCT
        a.player_id,
        date(e."$part_date") AS login_day

    FROM ta.v_event_51 e

    INNER JOIN account_map a
        ON CAST(e."#account_id" AS varchar)
            = a.account_id

    CROSS JOIN config c

    WHERE e."$part_event" IN (
        'active_log',
        'create_role',
        'Login',
        'in_out_log'
    )
      AND e."$part_date" BETWEEN
          CAST(c.start_day AS varchar)
          AND CAST(c.today AS varchar)
),

-- 13. 分媒体付费2留
pay_retention_d2 AS (
    SELECT
        c.reg_day AS day,
        c.media_name,

        -- 分母：D1-D2首次付费
        -- 且首次付费当天有登录
        count_if(
            f.first_pay_day BETWEEN
                c.reg_day
                AND date_add('day', 1, c.reg_day)
            AND lp.player_id IS NOT NULL
        ) AS pay_d2_base,

        -- 分子：D1-D2累计付费
        -- 且D2有登录
        count_if(
            f.first_pay_day BETWEEN
                c.reg_day
                AND date_add('day', 1, c.reg_day)
            AND l2.player_id IS NOT NULL
        ) AS pay_d2_retained

    FROM pay_cohort c

    LEFT JOIN first_pay f
        ON c.player_id = f.player_id

    LEFT JOIN login_days lp
        ON c.player_id = lp.player_id
       AND lp.login_day = f.first_pay_day

    LEFT JOIN login_days l2
        ON c.player_id = l2.player_id
       AND l2.login_day = date_add(
           'day', 1, c.reg_day
       )

    GROUP BY 1, 2
)

-- 14. 最终分媒体日报
SELECT
    p.day AS "日期",

    coalesce(u.media_name, '自然量') AS "媒体",

    count_if(p.is_new) AS "累计新进",

    count_if(p.is_active) AS "累计活跃",

    count_if(p.is_payer) AS "累计付费人数",

    count_if(p.is_new AND p.is_payer)
        AS "首日付费玩家数",

    round(
        sum(
            IF(
                p.is_new AND p.is_payer,
                p.revenue,
                0
            )
        ),
        2
    ) AS "首日付费金额",

    -- 首日付费ARPPU
    CAST(
        round(
            sum(
                IF(
                    p.is_new AND p.is_payer,
                    p.revenue,
                    0
                )
            )
            / nullif(
                count_if(p.is_new AND p.is_payer),
                0
            ),
            2
        ) AS decimal(20, 2)
    ) AS "首日付费ARPPU",

    -- 首日付费玩家人均付费频次
    CAST(
        round(
            CAST(
                sum(
                    IF(
                        p.is_new AND p.is_payer,
                        p.pay_times,
                        0
                    )
                ) AS double
            )
            / nullif(
                count_if(p.is_new AND p.is_payer),
                0
            ),
            2
        ) AS decimal(20, 2)
    ) AS "首日付费玩家人均付费频次",

    round(sum(p.revenue), 2) AS "累计收入",

    CAST(
        round(
            sum(p.revenue)
            / nullif(count_if(p.is_active), 0),
            2
        ) AS decimal(20, 2)
    ) AS "当前 ARPU",

    CAST(
        round(
            CAST(count_if(p.is_payer) AS double)
            / nullif(count_if(p.is_active), 0),
            4
        ) AS decimal(20, 4)
    ) AS "付费率",

    -- 注册次留：沿用原日报逻辑
    -- 新增人群改为create_role优先
    CASE
        WHEN p.day < c.today
        THEN CAST(
            round(
                CAST(
                    count_if(
                        p.is_new
                        AND p.active_next_day
                    ) AS double
                )
                / nullif(
                    count_if(p.is_new),
                    0
                ),
                4
            ) AS decimal(20, 4)
        )
    END AS "注册次留",

    -- 付费次留：参考SQL的2留
    -- 新增日期与日报统一
    CASE
        WHEN p.day < c.today
        THEN CAST(
            IF(
                coalesce(max(r.pay_d2_base), 0) = 0,
                0.0,
                round(
                    CAST(
                        max(r.pay_d2_retained) AS double
                    )
                    / nullif(
                        max(r.pay_d2_base),
                        0
                    ),
                    4
                )
            ) AS decimal(20, 4)
        )
    END AS "付费次留"

FROM players p

LEFT JOIN user_media u
    ON p.player_id = u.player_id

CROSS JOIN config c

LEFT JOIN pay_retention_d2 r
    ON p.day = r.day
   AND coalesce(u.media_name, '自然量')
       = r.media_name

GROUP BY
    p.day,
    coalesce(u.media_name, '自然量'),
    c.today

ORDER BY
    1 DESC,
    2 ASC
