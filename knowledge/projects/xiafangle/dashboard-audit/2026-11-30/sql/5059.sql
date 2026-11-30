
SELECT
    t.D7_total_payment_R,
    t.days,
    t.roleid,
    COALESCE(
        h.heroname,
        CAST(t.roleid AS varchar)
    ) AS "英雄名称",
    t."最大星级",
    t."中位星级",
    t."场次",
    t."角色数",
    t."场次" * 1.0000
        / NULLIF(
            SUM(t."场次") OVER (
                PARTITION BY t.D7_total_payment_R, t.days
            ), 0
        ) AS "上阵率"

FROM
(
    SELECT
        CASE
            WHEN D7_total_payment = 0 OR D7_total_payment IS NULL THEN 'a_free'
            WHEN D7_total_payment > 0 AND D7_total_payment <= 6 THEN 'b_(0,6]'
            WHEN D7_total_payment > 6 AND D7_total_payment <= 30 THEN 'c_(6,30]'
            WHEN D7_total_payment > 30 AND D7_total_payment <= 100 THEN 'd_(30,100]'
            WHEN D7_total_payment > 100 AND D7_total_payment <= 300 THEN 'e_(100,300]'
            WHEN D7_total_payment > 300 AND D7_total_payment <= 500 THEN 'f_(300,500]'
            WHEN D7_total_payment > 500 AND D7_total_payment <= 1000 THEN 'g_(500,1000]'
            WHEN D7_total_payment > 1000 THEN 'h_(1000,+)'
        END AS D7_total_payment_R,

        date_diff(
            'day',
            date(create_role_time),
            date("$part_date")
        ) AS days,

        roleid,

        max(hero_star) AS "最大星级",

        round(
            approx_percentile(
                CAST(hero_star AS double),
                0.5
            ), 2
        ) AS "中位星级",

        count(DISTINCT "battle_uid") AS "场次",

        count(DISTINCT t_1."#account_id") AS "角色数"

    FROM
    (
        SELECT
            a."#account_id",
            a."$part_event",
            a."#event_time",
            a."$part_date",
            a."power",
            a."battle_uid",
            a."battle_type",
            a."map_id",

            u.hero_index,
            u.roleid,
            u.hero_star

        FROM ta.v_event_41 a

        CROSS JOIN UNNEST(
            transform(
                a.battle_array,
                x -> CAST(
                    ROW(x.roleid, x.star)
                    AS ROW(
                        roleid bigint,
                        hero_star integer
                    )
                )
            )
        ) WITH ORDINALITY AS u(
            roleid,
            hero_star,
            hero_index
        )

        WHERE a."$part_event" = 'battle_star'

          AND TRY_CAST(a."battle_type" AS integer) <> 8

          AND NOT (
              TRY_CAST(a."battle_type" AS integer) = 1
              AND COALESCE(
                  TRY_CAST(a."map_id" AS integer),
                  999999999
              ) <= 6
          )

          AND DATE(a."$part_date") >= DATE '2025-12-19'

          AND a."#event_time" >= TIMESTAMP '2025-12-19 11:53:00'

          AND ${PartDate:date1}
    ) t_1

    LEFT JOIN
    (
        SELECT
            "#account_id",
            "nick_name",
            "region_id",
            create_role_time,
            reg_channel,
            "ad_platform",

            sum(
                CASE
                    WHEN days <= 6 THEN payment
                    ELSE 0
                END
            ) AS D7_total_payment

        FROM
        (
            SELECT
                a."#account_id",
                "nick_name",
                "region_id",
                create_role_time,
                reg_channel,
                "ad_platform",

                date_diff(
                    'day',
                    date(create_role_time),
                    date("$part_date")
                ) AS days,

                "$part_date",
                login_times,
                payment

            FROM
            (
                SELECT
                    "#account_id",
                    "$part_date",

                    count(DISTINCT "#event_time") AS login_times,

                    sum(("payment" / 100)) AS payment

                FROM ta.v_event_41

                WHERE "$part_event" IN (
                    'active_log',
                    'in_out_log',
                    'pay_log'
                )

                  AND ${PartDate:date1}

                GROUP BY
                    "#account_id",
                    "$part_date"
            ) a

            LEFT JOIN
            (
                SELECT
                    "#account_id",
                    "nick_name",
                    "region_id",
                    "create_role_time" AS create_role_time,
                    "channel_id" AS reg_channel,
                    "nb_open_id",
                    "open_id",

                    date(
                        min("create_role_time") OVER (
                            PARTITION BY "nb_open_id"
                        )
                    ) AS openid_create_role,

                    FIRST_VALUE("channel_id") OVER (
                        PARTITION BY "nb_open_id"
                        ORDER BY "create_role_time"
                    ) AS active_channel,

                    "ad_platform"

                FROM ta.v_user_41

                WHERE "domain" = 'release'
            ) b
                ON a."#account_id" = b."#account_id"
        )

        GROUP BY
            1, 2, 3, 4, 5, 6
    ) t_2
        ON t_1."#account_id" = t_2."#account_id"

    WHERE date_diff(
        'day',
        date(create_role_time),
        date("$part_date")
    )${Number:number4}

      AND date_diff(
          'day',
          date(create_role_time),
          date("$part_date")
      ) >= 0

      AND date(create_role_time)${Time:time3}

      AND coalesce("ad_platform", '自然量')${Text:text2}

    GROUP BY
        CASE
            WHEN D7_total_payment = 0 OR D7_total_payment IS NULL THEN 'a_free'
            WHEN D7_total_payment > 0 AND D7_total_payment <= 6 THEN 'b_(0,6]'
            WHEN D7_total_payment > 6 AND D7_total_payment <= 30 THEN 'c_(6,30]'
            WHEN D7_total_payment > 30 AND D7_total_payment <= 100 THEN 'd_(30,100]'
            WHEN D7_total_payment > 100 AND D7_total_payment <= 300 THEN 'e_(100,300]'
            WHEN D7_total_payment > 300 AND D7_total_payment <= 500 THEN 'f_(300,500]'
            WHEN D7_total_payment > 500 AND D7_total_payment <= 1000 THEN 'g_(500,1000]'
            WHEN D7_total_payment > 1000 THEN 'h_(1000,+)'
        END,

        date_diff(
            'day',
            date(create_role_time),
            date("$part_date")
        ),

        roleid
) t

-- 英雄名称配置表
LEFT JOIN
(
    SELECT
        TRY_CAST("heroid" AS bigint) AS roleid,
        MAX(CAST("heroname" AS varchar)) AS heroname

    FROM ta_ext.heroid_41

    WHERE TRY_CAST("heroid" AS bigint) IS NOT NULL

    GROUP BY 1
) h
    ON t.roleid = h.roleid

ORDER BY
    t.D7_total_payment_R,
    t.days,
    "上阵率" DESC;
