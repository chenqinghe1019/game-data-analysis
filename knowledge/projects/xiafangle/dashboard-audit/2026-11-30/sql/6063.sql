WITH
-- 1. 新增玩家
user_create AS (
    SELECT
        CAST(u."#account_id" AS varchar) AS account_id,
        MIN(DATE(u.create_role_time)) AS create_date

    FROM (
        SELECT
            "#account_id",
            create_role_time,
            CAST(DATE(create_role_time) AS varchar) AS "$part_date"

        FROM ta.v_user_41

        WHERE create_role_time IS NOT NULL
          AND "#account_id" IS NOT NULL
    ) u

    WHERE u.${PartDate:date}

    GROUP BY 1
),

-- 2. 生成新增D1-D30
user_days AS (
    SELECT
        u.account_id,
        u.create_date,

        n.days + 1 AS new_day,

        DATE_ADD(
            'day',
            n.days,
            u.create_date
        ) AS target_date

    FROM user_create u

    CROSS JOIN UNNEST(
        SEQUENCE(0, 29)
    ) AS n(days)

    WHERE n.days + 1 ${Number:number1}

      AND DATE_ADD(
          'day',
          n.days,
          u.create_date
      ) < CURRENT_DATE
),

-- 3. 玩家每日付费
pay_daily AS (
    SELECT
        CAST(e."#account_id" AS varchar) AS account_id,

        DATE(e."#event_time") AS pay_date,

        SUM(
            TRY_CAST(e.payment AS double)
        ) / 100.0000 AS daily_payment

    FROM ta.v_event_41 e

    INNER JOIN user_create u
        ON CAST(e."#account_id" AS varchar) = u.account_id

    WHERE e."$part_event" = 'pay_log'

      AND e."#account_id" IS NOT NULL

      AND COALESCE(
            TRY_CAST(e.payment AS double),
            0
          ) > 0

      AND DATE(e."#event_time")
          BETWEEN u.create_date
              AND DATE_ADD(
                  'day',
                  29,
                  u.create_date
              )

    GROUP BY 1,2
),

-- 4. 截至新增第N天累计付费
user_payment AS (
    SELECT
        ud.account_id,
        ud.create_date,
        ud.new_day,
        ud.target_date,

        COALESCE(
            SUM(p.daily_payment),
            0
        ) AS cumulative_payment

    FROM user_days ud

    LEFT JOIN pay_daily p
        ON ud.account_id = p.account_id

       AND p.pay_date
           BETWEEN ud.create_date
               AND ud.target_date

    GROUP BY
        ud.account_id,
        ud.create_date,
        ud.new_day,
        ud.target_date
),

-- 5. 每日动态累计付费分层
user_layer AS (
    SELECT
        account_id,
        create_date,
        new_day,
        target_date,
        cumulative_payment,

        CASE
            WHEN cumulative_payment <= 0
                THEN 'a_free'

            WHEN cumulative_payment <= 6
                THEN 'b_(0,6]'

            WHEN cumulative_payment <= 30
                THEN 'c_(6,30]'

            WHEN cumulative_payment <= 100
                THEN 'd_(30,100]'

            WHEN cumulative_payment <= 300
                THEN 'e_(100,300]'

            WHEN cumulative_payment <= 500
                THEN 'f_(300,500]'

            WHEN cumulative_payment <= 1000
                THEN 'g_(500,1000]'

            WHEN cumulative_payment <= 3000
                THEN 'h_(1000,3000]'

            WHEN cumulative_payment <= 5000
                THEN 'i_(3000,5000]'

            ELSE 'j_(5000,+)'

        END AS payment_layer

    FROM user_payment
),

-- 6. 英雄相关事件
hero_events AS (
    SELECT
        CAST(e."#account_id" AS varchar) AS account_id,

        e."#event_time" AS event_time,

        TRY_CAST(
            e."$part_date" AS date
        ) AS event_date,

        e."$part_event" AS part_event,

        CAST(e.ins_id AS varchar) AS ins_id,

        CAST(e.role_id AS varchar) AS raw_role_id,

        h."heroname" AS dim_hero_name,

        CASE
            WHEN e."$part_event" = 'role_obtain_log'
            THEN COALESCE(
                TRY_CAST(e.init_star AS double),
                TRY_CAST(h."star" AS double)
            )

            WHEN e."$part_event" IN (
                'role_upstar_log',
                'role_back_star_log'
            )
            THEN TRY_CAST(e.nstar AS double)

            ELSE NULL
        END AS star_value,

        CASE
            WHEN e."$part_event" = 'role_lost_log'
                THEN 0
            ELSE 1
        END AS is_owned

    FROM ta.v_event_41 e

    INNER JOIN user_create u
        ON CAST(e."#account_id" AS varchar) = u.account_id

    LEFT JOIN ta_ext.heroid_41 h
        ON CAST(e.role_id AS varchar)
         = CAST(h."heroname" AS varchar)

    WHERE e."$part_event" IN (
        'role_obtain_log',
        'role_upstar_log',
        'role_back_star_log',
        'role_lost_log'
    )

      AND e."#account_id" IS NOT NULL
),

-- 7. 玩家每天每个英雄实例的最终状态
hero_instance AS (
    SELECT
        ud.account_id,
        ud.payment_layer,
        ud.new_day,
        ev.ins_id,

        COALESCE(
            MAX(ev.dim_hero_name),
            MAX(ev.raw_role_id)
        ) AS hero_name,

        MAX_BY(
            ev.star_value,
            ev.event_time
        ) FILTER (
            WHERE ev.star_value IS NOT NULL
        ) AS current_star,

        MAX_BY(
            ev.is_owned,
            ev.event_time
        ) AS is_owned

    FROM user_layer ud

    INNER JOIN hero_events ev
        ON ev.account_id = ud.account_id

       AND ev.event_date
           BETWEEN ud.create_date
               AND ud.target_date

       AND DATE(ev.event_time)
           BETWEEN ud.create_date
               AND ud.target_date

    GROUP BY
        ud.account_id,
        ud.payment_layer,
        ud.new_day,
        ev.ins_id
),

-- 8. 每个玩家每天每个英雄的最高星级
player_hero AS (
    SELECT
        account_id,
        payment_layer,
        new_day,
        hero_name,

        MAX(current_star) AS player_hero_star

    FROM hero_instance

    WHERE is_owned = 1
      AND current_star IS NOT NULL
      AND hero_name IS NOT NULL

    GROUP BY
        account_id,
        payment_layer,
        new_day,
        hero_name
),

-- 9. 每日动态分层、英雄汇总
result AS (
    SELECT
        payment_layer,
        new_day,
        hero_name,

        ROUND(
            AVG(player_hero_star),
            2
        ) AS avg_max_star,

        COUNT(DISTINCT account_id) AS player_count

    FROM player_hero

    GROUP BY
        payment_layer,
        new_day,
        hero_name
)

-- 10. 最终输出
SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            payment_layer,
            new_day,
            hero_name
    ) AS "序号",

    payment_layer AS "累计付费分层",

    new_day AS "新增第N天",

    hero_name AS "英雄名称",

    avg_max_star AS "人均最高星级",

    player_count AS "玩家数"

FROM result

ORDER BY
    payment_layer,
    new_day,
    hero_name