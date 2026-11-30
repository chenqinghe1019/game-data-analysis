
SELECT 
    date(logindate) AS "日期",
    "ad_platform" AS "媒体平台",
    -- "region_id" AS "服务器ID",

    count(DISTINCT IF(login_days = 1, "nb_open_id", NULL)) AS "新增玩家数",

    count(DISTINCT IF(pay_days = 1, "nb_open_id", NULL)) AS "新增首日付费玩家数",

    round(sum(IF(pay_days = 1, payment, 0)), 0) AS "新增首日充值金额",

    cast(
        IF(
            count(DISTINCT IF(login_days = 1, "nb_open_id", NULL)) = 0,
            0,
            count(DISTINCT IF(pay_days = 1, "nb_open_id", NULL)) * 1.00 * 100
            / count(DISTINCT IF(login_days = 1, "nb_open_id", NULL))
        ) AS varchar
    ) || '%' AS "新增首日付费率",

    IF(
        count(DISTINCT IF(login_days = 1, "nb_open_id", NULL)) = 0,
        0,
        round(
            sum(IF(pay_days = 1, payment, 0)) * 1.00
            / count(DISTINCT IF(login_days = 1, "nb_open_id", NULL)),
            2
        )
    ) AS "新增首日ARPU",

    IF(
        count(DISTINCT IF(pay_days = 1, "nb_open_id", NULL)) = 0,
        0,
        round(
            sum(IF(pay_days = 1, payment, 0)) * 1.00
            / count(DISTINCT IF(pay_days = 1, "nb_open_id", NULL)),
            2
        )
    ) AS "新增首日ARPPU",

    -- 新增首日人均付费频次
    IF(
        count(DISTINCT IF(pay_days = 1, "nb_open_id", NULL)) = 0,
        0,
        count(
            IF(pay_days = 1 AND payment > 0, 1, NULL)
        ) * 1.00
        / count(DISTINCT IF(pay_days = 1, "nb_open_id", NULL))
    ) AS "新增首日人均付费频次",

    -- 整体付费指标
    round(sum(IF("system" = 'ios', payment, 0)), 2) AS "IOS内购流水",

    round(sum(IF("system" <> 'ios', payment, 0)), 2) AS "安卓内购流水",

    round(sum(payment), 2) AS "内购流水",

    count(DISTINCT "nb_open_id") AS "DAU",

    count(DISTINCT IF(payment > 0, "nb_open_id", NULL)) AS "付费人数",

    cast(
        IF(
            count(DISTINCT "nb_open_id") = 0,
            0,
            count(DISTINCT IF(payment > 0, "nb_open_id", NULL)) * 1.00 * 100
            / count(DISTINCT "nb_open_id")
        ) AS varchar
    ) || '%' AS "付费率",

    IF(
        count(DISTINCT "nb_open_id") = 0,
        0,
        round(
            sum(payment) * 1.00
            / count(DISTINCT "nb_open_id"),
            2
        )
    ) AS "ARPU",

    IF(
        count(DISTINCT IF(payment > 0, "nb_open_id", NULL)) = 0,
        0,
        round(
            sum(payment) * 1.00
            / count(DISTINCT IF(payment > 0, "nb_open_id", NULL)),
            2
        )
    ) AS "ARPPU"

FROM 
(
    SELECT 
        t_3."#account_id",
        "nick_name",
        "region_id",
        "open_id",
        "nb_open_id",
        active_channel,
        openid_create_role,
        "ad_platform",
        "system",
        logindate,
        paydate,
        payment,

        date_diff(
            'day',
            date(openid_create_role),
            date(logindate)
        ) + 1 AS login_days,

        date_diff(
            'day',
            date(openid_create_role),
            date(paydate)
        ) + 1 AS pay_days

    FROM 
    (
        SELECT 
            t_1."#account_id",
            logindate,
            paydate,
            "system",
            payment

        FROM 
        (
            SELECT 
                "#account_id",
                "$part_date" AS logindate,
                count(1) AS logintimes

            FROM ta.v_event_41

            WHERE "$part_event" IN (
                'ta_mg_show',
                'active_log',
                'in_out_log'
            )
              AND ${PartDate:date1}

            GROUP BY 
                "#account_id",
                "$part_date"
        ) t_1

        LEFT JOIN 
        (
            SELECT 
                "system",
                "#account_id",
                "$part_event",
                "$part_date" AS paydate,
                ("payment" / 100) AS payment

            FROM ta.v_event_41

            WHERE "$part_event" = 'pay_log'
              AND ${PartDate:date1}
              AND "payment" > 0
        ) t_2
            ON t_1."#account_id" = t_2."#account_id"
           AND t_1.logindate = t_2.paydate

    ) t_3

    LEFT JOIN 
    (
        SELECT 
            "#account_id",
            "nick_name",
            "region_id",
            "open_id",
            "nb_open_id",

            "create_role_time" AS create_time,

            min("create_role_time") OVER (
                PARTITION BY "nb_open_id"
            ) AS openid_create_role,

            "channel_id" AS reg_channel,

            FIRST_VALUE("channel_id") OVER (
                PARTITION BY "nb_open_id"
                ORDER BY "create_role_time"
            ) AS active_channel,

            "latest_online_time",

            IF(
                "ad_platform" IS NULL,
                '自然量',
                "ad_platform"
            ) AS "ad_platform",

            "domain"

        FROM ta.v_user_41

        WHERE "domain" = 'release'

    ) t_4
        ON t_3."#account_id" = t_4."#account_id"

    WHERE "domain" = 'release'
)

WHERE date_format(
    openid_create_role,
    '%Y-%m-%d %T:%M'
) >= '2025-12-19 11:53'

AND active_channel${Number:number4}

AND "ad_platform"${Text:text3}

GROUP BY 
    date(logindate),
    "ad_platform"
    -- ,"region_id"

ORDER BY 
    date(logindate) DESC,
    "ad_platform"
    -- ,"region_id"
