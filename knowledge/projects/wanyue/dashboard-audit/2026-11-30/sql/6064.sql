WITH
-- 1. 新增玩家
user_create AS (
    SELECT
        u.account_id,
        u.create_date
    FROM (
        SELECT
            t.account_id,
            t.create_date,
            CAST(t.create_date AS varchar) AS "$part_date"
        FROM (
            SELECT
                CAST("#account_id" AS varchar) AS account_id,
                MIN(
                    COALESCE(
                        DATE(
                            TRY_CAST(
                                CAST(create_role_time AS varchar) AS timestamp
                            )
                        ),
                        DATE(
                            FROM_UNIXTIME(
                                TRY_CAST(
                                    CAST(create_role_time AS varchar) AS double
                                )
                            )
                        )
                    )
                ) AS create_date
            FROM ta.v_user_44
            WHERE "#account_id" IS NOT NULL
              AND create_role_time IS NOT NULL
            GROUP BY 1
        ) t
    ) u
    WHERE u.${PartDate:date}
),

-- 2. 生成新增D1-D30
user_days AS (
    SELECT
        u.account_id,
        u.create_date,
        n.days + 1 AS new_day,
        DATE_ADD('day', n.days, u.create_date) AS target_date
    FROM user_create u
    CROSS JOIN UNNEST(
        SEQUENCE(0, 29)
    ) AS n(days)
    WHERE n.days + 1 ${Number:number1}
      AND DATE_ADD('day', n.days, u.create_date) < CURRENT_DATE
),

-- 3. 玩家每日付费
pay_daily AS (
    SELECT
        CAST(e."#account_id" AS varchar) AS account_id,
        DATE(e."#event_time") AS pay_date,
        SUM(
            COALESCE(
                TRY_CAST(e.payment AS double),
                0
            )
        ) / 100.0000 AS daily_payment
    FROM ta.v_event_44 e
    INNER JOIN user_create u
        ON CAST(e."#account_id" AS varchar) = u.account_id
    WHERE e."$part_event" = 'pay_log'
      AND COALESCE(
            TRY_CAST(e.payment AS double),
            0
          ) > 0
      AND DATE(e."#event_time")
          BETWEEN u.create_date
              AND DATE_ADD('day', 29, u.create_date)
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
       AND p.pay_date BETWEEN ud.create_date AND ud.target_date
    GROUP BY 1,2,3,4
),

-- 5. 每日动态累计付费分层
user_layer AS (
    SELECT
        account_id,
        create_date,
        new_day,
        target_date,
        CASE
            WHEN cumulative_payment <= 0 THEN 'a_free'
            WHEN cumulative_payment <= 6 THEN 'b_(0,6]'
            WHEN cumulative_payment <= 30 THEN 'c_(6,30]'
            WHEN cumulative_payment <= 100 THEN 'd_(30,100]'
            WHEN cumulative_payment <= 300 THEN 'e_(100,300]'
            WHEN cumulative_payment <= 500 THEN 'f_(300,500]'
            WHEN cumulative_payment <= 1000 THEN 'g_(500,1000]'
            ELSE 'h_(1000,+)'
        END AS payment_layer
    FROM user_payment
),

-- 6. 英雄配置表
hero_dim AS (
    SELECT
        TRY_CAST(hero_id AS bigint) AS hero_id,
        CAST(hero_name AS varchar) AS hero_name,
        CAST(hero_quality AS varchar) AS hero_quality,
        CASE
            WHEN CAST(hero_quality AS varchar) IN ('橙+', '橙色') THEN 5
            WHEN CAST(hero_quality AS varchar) = '紫色' THEN 4
            WHEN CAST(hero_quality AS varchar) = '蓝色' THEN 3
            WHEN CAST(hero_quality AS varchar) = '绿色' THEN 2
            ELSE NULL
        END AS quality_star
    FROM ta_ext.hero_44
    WHERE hero_id IS NOT NULL
),

-- 7. 英雄获得事件
hero_get AS (
    SELECT
        CAST(e."#account_id" AS varchar) AS account_id,
        DATE(e."#event_time") AS event_date,
        e."#event_time" AS event_time,
        TRY_CAST(
            TRY_CAST(e.hero_id AS double) AS bigint
        ) AS hero_id,
        TRY_CAST(e.star AS double) AS get_star,
        COALESCE(
            TRY_CAST(e.hero_num AS double),
            1
        ) AS hero_num
    FROM ta.v_event_44 e
    INNER JOIN user_create u
        ON CAST(e."#account_id" AS varchar) = u.account_id
    WHERE e."$part_event" = 'hero_get_log'
      AND e.hero_id IS NOT NULL
      AND DATE(e."#event_time")
          BETWEEN u.create_date
              AND DATE_ADD('day', 29, u.create_date)
),

-- 8. 英雄升星事件
hero_star_up AS (
    SELECT
        CAST(e."#account_id" AS varchar) AS account_id,
        DATE(e."#event_time") AS event_date,
        e."#event_time" AS event_time,
        TRY_CAST(
            TRY_CAST(e.hero_id AS double) AS bigint
        ) AS hero_id,
        TRY_CAST(e.star_after AS double) AS up_star
    FROM ta.v_event_44 e
    INNER JOIN user_create u
        ON CAST(e."#account_id" AS varchar) = u.account_id
    WHERE e."$part_event" = 'hero_star_up_log'
      AND e.hero_id IS NOT NULL
      AND DATE(e."#event_time")
          BETWEEN u.create_date
              AND DATE_ADD('day', 29, u.create_date)
),

-- 9. 玩家截至新增第N天的英雄快照
hero_snapshot AS (
    SELECT
        ul.account_id,
        ul.payment_layer,
        ul.new_day,
        g.hero_id,

        MAX(g.get_star) AS get_star,
        MAX(s.up_star) AS up_star,
        SUM(
            COALESCE(g.hero_num, 0)
        ) AS total_get_num

    FROM user_layer ul

    LEFT JOIN hero_get g
        ON ul.account_id = g.account_id
       AND g.event_date BETWEEN ul.create_date AND ul.target_date

    LEFT JOIN hero_star_up s
        ON ul.account_id = s.account_id
       AND g.hero_id = s.hero_id
       AND s.event_date BETWEEN ul.create_date AND ul.target_date

    WHERE g.hero_id IS NOT NULL

    GROUP BY
        ul.account_id,
        ul.payment_layer,
        ul.new_day,
        g.hero_id
),

-- 10. 每个玩家每个英雄的最高星级
player_hero AS (
    SELECT
        hs.account_id,
        hs.payment_layer,
        hs.new_day,
        hs.hero_id,
        hd.hero_name,

        COALESCE(
            hs.up_star,
            hs.get_star,
            hd.quality_star
        ) AS player_hero_star

    FROM hero_snapshot hs
    LEFT JOIN hero_dim hd
        ON hs.hero_id = hd.hero_id

    WHERE hs.total_get_num > 0
      AND COALESCE(
            hs.up_star,
            hs.get_star,
            hd.quality_star
          ) IS NOT NULL
),

-- 11. 汇总结果
result AS (
    SELECT
        payment_layer,
        new_day,
        hero_id,
        MAX(hero_name) AS hero_name,
        ROUND(
            AVG(player_hero_star),
            2
        ) AS avg_max_star,
        COUNT(DISTINCT account_id) AS player_count
    FROM player_hero
    GROUP BY
        payment_layer,
        new_day,
        hero_id
)

-- 12. 最终输出
SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            payment_layer,
            new_day,
            hero_id
    ) AS "序号",
    payment_layer AS "累计付费分层",
    new_day AS "新增第N天",
    hero_id AS "英雄ID",
    hero_name AS "英雄名称",
    avg_max_star AS "人均最高星级",
    player_count AS "玩家数"
FROM result
ORDER BY
    payment_layer,
    new_day,
    hero_id