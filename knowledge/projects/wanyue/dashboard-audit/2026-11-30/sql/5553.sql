SELECT 
    c."#account_id",
    d."ad_platform",
    d."region_id",
    date(d.create_time) create_time,

    round(
        coalesce(e.first_day_pay, 0),
        2
    ) "首日付费",

    CASE
        WHEN coalesce(e.first_day_pay, 0) = 0 THEN 'a_free'
        WHEN e.first_day_pay > 0 AND e.first_day_pay <= 6 THEN 'b_(0,6]'
        WHEN e.first_day_pay > 6 AND e.first_day_pay <= 30 THEN 'c_(6,30]'
        WHEN e.first_day_pay > 30 AND e.first_day_pay <= 100 THEN 'd_(30,100]'
        WHEN e.first_day_pay > 100 AND e.first_day_pay <= 300 THEN 'e_(100,300]'
        WHEN e.first_day_pay > 300 AND e.first_day_pay <= 500 THEN 'f_(300,500]'
        WHEN e.first_day_pay > 500 AND e.first_day_pay <= 1000 THEN 'g_(500,1000]'
        WHEN e.first_day_pay > 1000 THEN 'h_(1000,+∞)'
    END "首日付费分层",

    c.end_time,
    c."battle_type",
    c."map_id",
    c."battle_result",
    c.paydate,
    c.paytime,
    c."product_id",
    c."product_name",
    c."product_type",
    c.payment,
    c.longtime,
    c.first_pay

FROM 
(
    SELECT 
        "#account_id",
        end_time,
        "battle_type",
        "map_id",
        "battle_result",
        paydate,
        paytime,
        "product_id",
        "product_name",
        "product_type",
        payment,
        longtime,
        first_pay

    FROM 
    (
        SELECT  
            a."#account_id",
            a."#event_time" end_time,
            "power",
            "battle_uid",
            "battle_type",
            "map_id",
            "battle_result",

            paydate,
            b."#event_time" paytime,
            "product_id",
            "product_name",
            "product_type",
            payment,
            first_pay,

            date_diff(
                'second',
                a."#event_time",
                b."#event_time"
            ) longtime,

            rank() over(
                partition by a."#account_id" 
                ORDER BY date_diff(
                    'second',
                    a."#event_time",
                    b."#event_time"
                )
            ) paixu

        FROM 
        (
            SELECT 
                "#account_id",
                "#event_time",
                "$part_date",
                "power",
                "battle_uid",
                "battle_type",
                "map_id",
                "battle_array",
                "battle_result" battle_result

            FROM v_event_44 

            WHERE "$part_event" = 'battle_result'

            AND "$part_date" >= '2025-12-19'

            AND date_format(
                    "#event_time",
                    '%Y-%m-%d %T:%M'
                ) >= '2025-12-19 11:53'

            AND date("$part_date")${Time:time1}

        ) a

        LEFT JOIN 
        (
            SELECT 
                "#account_id",
                "$part_date" paydate,
                "#event_time",
                "product_id",
                "product_name",
                "product_type",
                ("payment" / 100) payment,

                min("#event_time") over(
                    partition by "#account_id"
                ) first_paytime,

                if(
                    min("#event_time") over(
                        partition by "#account_id"
                    ) = "#event_time",
                    1,
                    0
                ) first_pay

            FROM v_event_44 

            WHERE "$part_event" IN ('pay_log')

            AND "$part_date" >= '2025-12-19'

            AND date_format(
                    "#event_time",
                    '%Y-%m-%d %T:%M'
                ) >= '2025-12-19 11:53'

            AND date("$part_date")${Time:time1}

            AND "payment" > 0

        ) b

        ON a."#account_id" = b."#account_id"
        AND a."#event_time" <= b."#event_time"

    )

    WHERE paixu = 1
    AND first_pay = 1

) c

LEFT JOIN 
(
    SELECT 
        "#account_id",
        "nick_name",
        "region_id",
        "open_id",
        "nb_open_id",

        from_unixtime("create_role_time") create_time,

        min(
            from_unixtime("create_role_time")
        ) over(
            partition by "nb_open_id"
        ) openid_create_role,

        "channel_id" reg_channel,

        FIRST_VALUE("channel_id") OVER(
            PARTITION BY "nb_open_id" 
            ORDER BY from_unixtime("create_role_time")
        ) active_channel,

        "latest_online_time",

        if(
            "ad_platform" IS NULL,
            '自然量',
            "ad_platform"
        ) "ad_platform",

        "domain"

    FROM ta.v_user_44

    WHERE "domain" = 'release'

) d

ON c."#account_id" = d."#account_id"


LEFT JOIN
(
    SELECT
        p."#account_id",

        sum(
            p."payment" / 100
        ) first_day_pay

    FROM v_event_44 p

    INNER JOIN
    (
        SELECT
            "#account_id",
            date(
                from_unixtime("create_role_time")
            ) create_date

        FROM ta.v_user_44

        WHERE "domain" = 'release'

    ) u

    ON p."#account_id" = u."#account_id"
    AND date(p."#event_time") = u.create_date

    WHERE p."$part_event" = 'pay_log'

    AND p."payment" > 0

    AND p."$part_date" >= '2025-12-19'

    AND date(p."$part_date")${Time:time1}

    GROUP BY
        p."#account_id"

) e

ON c."#account_id" = e."#account_id"

WHERE date(d.create_time)${Time:time1}