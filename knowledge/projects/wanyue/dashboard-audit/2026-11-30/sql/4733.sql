
WITH
-- 1. 弯月玩家基础信息
user_info AS (
    SELECT
        CAST("#account_id" AS varchar) AS account_id,

        MIN(
            FROM_UNIXTIME(
                TRY_CAST("create_role_time" AS double)
            )
        ) AS create_role_time,

        COALESCE(
            MAX(
                NULLIF(
                    TRIM(CAST("ad_platform" AS varchar)),
                    ''
                )
            ),
            '自然量'
        ) AS ad_platform

    FROM ta.v_user_44

    WHERE "domain" = 'release'
      AND "#account_id" IS NOT NULL
      AND "create_role_time" IS NOT NULL

    GROUP BY 1
),

-- 2. 新增日期及媒体筛选
filtered_users AS (
    SELECT
        account_id,
        create_role_time,
        DATE(create_role_time) AS create_date

    FROM user_info

    WHERE DATE(create_role_time) ${Time:time3}
      AND ad_platform ${Text:text2}
),

-- 3. 新增前7日累计付费
payment_d7 AS (
    SELECT
        u.account_id,

        COALESCE(
            SUM(
                TRY_CAST(p."payment" AS double) / 100.0
            ),
            0
        ) AS d7_payment

    FROM filtered_users u

    LEFT JOIN ta.v_event_44 p
        ON CAST(p."#account_id" AS varchar) = u.account_id
       AND p."$part_event" = 'pay_log'

       AND DATE(p."$part_date")
           BETWEEN u.create_date
               AND DATE_ADD('day', 6, u.create_date)

       AND p."#event_time" >= u.create_role_time

    GROUP BY 1
),

-- 4. D7累计付费分层
user_tag AS (
    SELECT
        u.account_id,
        u.create_role_time,
        u.create_date,

        CASE
            WHEN COALESCE(p.d7_payment, 0) <= 0
                THEN 'a_free'
            WHEN p.d7_payment <= 6
                THEN 'b_(0,6]'
            WHEN p.d7_payment <= 30
                THEN 'c_(6,30]'
            WHEN p.d7_payment <= 100
                THEN 'd_(30,100]'
            WHEN p.d7_payment <= 300
                THEN 'e_(100,300]'
            WHEN p.d7_payment <= 500
                THEN 'f_(300,500]'
            WHEN p.d7_payment <= 1000
                THEN 'g_(500,1000]'
            ELSE 'h_(1000,+)'
        END AS payment_group

    FROM filtered_users u

    LEFT JOIN payment_d7 p
        ON u.account_id = p.account_id
),

-- 5. 主线战斗
-- battle_type = 20
-- 排除10003及之前关卡
-- 新增天数从D1开始
main_battle AS (
    SELECT
        u.account_id,
        u.payment_group,

        a."#event_time",

        CAST(a."battle_uid" AS varchar) AS battle_uid,

        a."battle_array",

        DATE_DIFF(
            'day',
            u.create_date,
            DATE(a."$part_date")
        ) + 1 AS days

    FROM ta.v_event_44 a

    INNER JOIN user_tag u
        ON CAST(a."#account_id" AS varchar)
            = u.account_id

    WHERE a."$part_event" = 'battle_start'

      AND TRY_CAST(a."battle_type" AS bigint) = 20

      AND TRY_CAST(a."map_id" AS bigint) > 10003

      AND a."battle_uid" IS NOT NULL

      AND a."battle_array" IS NOT NULL

      AND DATE(a."$part_date") >= DATE '2025-12-19'

      AND a."#event_time"
          >= TIMESTAMP '2025-12-19 11:53:00'

      AND a."#event_time" >= u.create_role_time

      AND DATE_DIFF(
          'day',
          u.create_date,
          DATE(a."$part_date")
      ) + 1 >= 1

      AND DATE_DIFF(
          'day',
          u.create_date,
          DATE(a."$part_date")
      ) + 1 ${Number:number4}
),

-- 6. 每位玩家每天最后一次符合条件的主线战斗
last_main_battle AS (
    SELECT
        account_id,
        payment_group,
        days,
        battle_array

    FROM (
        SELECT
            *,

            ROW_NUMBER() OVER (
                PARTITION BY account_id, days
                ORDER BY
                    "#event_time" DESC,
                    battle_uid DESC
            ) AS rn

        FROM main_battle
    ) t

    WHERE rn = 1
),

-- 7. 拆分每天最终阵容英雄
-- 同一玩家、同一天、同一英雄只统计一次
last_hero AS (
    SELECT DISTINCT
        b.account_id,
        b.payment_group,
        b.days,

        TRY_CAST(t.roleid AS bigint) AS roleid

    FROM last_main_battle b

    CROSS JOIN UNNEST(
        b."battle_array"
    ) AS t(roleid)

    WHERE TRY_CAST(t.roleid AS bigint) IS NOT NULL
),

-- 8. 每个付费层级、每天的有效阵容玩家数
group_users AS (
    SELECT
        payment_group,
        days,

        COUNT(DISTINCT account_id) AS total_users

    FROM last_hero

    GROUP BY 1, 2
),

-- 9. 每个英雄的最终上阵玩家数
hero_stats AS (
    SELECT
        payment_group,
        days,
        roleid,

        COUNT(DISTINCT account_id) AS hero_users

    FROM last_hero

    GROUP BY 1, 2, 3
),

-- 10. 弯月英雄名称映射
hero_info AS (
    SELECT
        TRY_CAST("hero_id" AS bigint) AS hero_id,

        MAX(
            CAST("hero_name" AS varchar)
        ) AS hero_name

    FROM ta_ext.hero_44

    WHERE "hero_id" IS NOT NULL

    GROUP BY 1
)

-- 11. 最终结果
SELECT
    h.payment_group AS "D7累计付费分层",

    h.days AS "新增天数",

    h.roleid AS "英雄ID",

    COALESCE(
        hero.hero_name,
        CAST(h.roleid AS varchar)
    ) AS "英雄名称",

    h.hero_users AS "最终上阵人数",

    g.total_users AS "分层总人数",

    h.hero_users * 1.0000
        / NULLIF(g.total_users, 0) AS "最终上阵率"

FROM hero_stats h

LEFT JOIN group_users g
    ON h.payment_group = g.payment_group
   AND h.days = g.days

LEFT JOIN hero_info hero
    ON h.roleid = hero.hero_id

ORDER BY
    h.payment_group,
    h.days,
    "最终上阵率" DESC,
    h.roleid
