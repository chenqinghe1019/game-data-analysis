SELECT
    a.*,
    b."LTV1",
    b."LTV2",
    b."LTV3",
    b."LTV4",
    b."LTV5",
    b."LTV6",
    b."LTV7",
    b."LTV8",
    b."LTV9",
    b."LTV10",
    b."LTV11",
    b."LTV12",
    b."LTV13",
    b."LTV14",
    b."LTV21",
    b."LTV30",
    b."LTV45",
    b."LTV60",
    b."LTV75",
    b."LTV90",
    b."LTV105",
    b."LTV120",
    b."LTV135",
    b."LTV150",
    b."LTV180",
    b."LTV210",
    b."LTV240",
    b."LTV270",
    b."LTV300",
    b."LTV330",
    b."LTV360",
    b."LTV终身"

FROM
(
    SELECT
        active_channel,
        logindate AS "日期",

        count(
            DISTINCT if(login_days = 1, "open_id", NULL)
        ) AS "新增玩家数",

        count(
            DISTINCT if(
                login_days = 1 AND payment > 0,
                "open_id",
                NULL
            )
        ) AS "新增首日付费玩家数",

        round(
            sum(if(login_days = 1, payment, 0)),
            2
        ) AS "新增首日充值金额",

        if(
            count(DISTINCT if(login_days = 1, "open_id", NULL)) = 0,
            0,
            round(
                count(
                    DISTINCT if(
                        login_days = 1 AND payment > 0,
                        "open_id",
                        NULL
                    )
                ) * 1.0000
                / count(
                    DISTINCT if(login_days = 1, "open_id", NULL)
                ),
                4
            )
        ) AS "新增首日付费率",

        if(
            count(DISTINCT if(login_days = 1, "open_id", NULL)) = 0,
            0,
            round(
                sum(if(login_days = 1, payment, 0)) * 1.00
                / count(
                    DISTINCT if(login_days = 1, "open_id", NULL)
                ),
                2
            )
        ) AS "新增首日ARPU",

        if(
            count(
                DISTINCT if(
                    login_days = 1 AND payment > 0,
                    "open_id",
                    NULL
                )
            ) = 0,
            0,
            round(
                sum(if(login_days = 1, payment, 0)) * 1.00
                / count(
                    DISTINCT if(
                        login_days = 1 AND payment > 0,
                        "open_id",
                        NULL
                    )
                ),
                2
            )
        ) AS "新增首日ARPPU",

        round(sum(ios_payment), 2) AS "IOS内购流水",
        round(sum(android_payment), 2) AS "安卓内购流水",
        round(sum(payment), 2) AS "内购流水",

        count(DISTINCT "open_id") AS "DAU",

        count(
            DISTINCT if(payment > 0, "open_id", NULL)
        ) AS "付费人数",

        if(
            count(DISTINCT "open_id") = 0,
            0,
            round(
                count(
                    DISTINCT if(payment > 0, "open_id", NULL)
                ) * 1.0000
                / count(DISTINCT "open_id"),
                4
            )
        ) AS "付费率",

        if(
            count(DISTINCT "open_id") = 0,
            0,
            round(
                sum(payment) * 1.00
                / count(DISTINCT "open_id"),
                2
            )
        ) AS "ARPU",

        if(
            count(DISTINCT if(payment > 0, "open_id", NULL)) = 0,
            0,
            round(
                sum(payment) * 1.00
                / count(
                    DISTINCT if(payment > 0, "open_id", NULL)
                ),
                2
            )
        ) AS "ARPPU"

    FROM
    (
        SELECT
            active_channel,
            ad_platform,
            "open_id",
            openid_create_role,
            logindate,
            payment,
            ios_payment,
            android_payment,
            date_diff(
                'day',
                date(openid_create_role),
                logindate
            ) + 1 AS login_days

        FROM
        (
            SELECT
                u.active_channel,
                u.ad_platform,
                u."open_id",
                u.openid_create_role,
                date(e."$part_date") AS logindate,

                max(
                    if(e."$part_event" = 'in_out_log', 1, 0)
                ) AS is_active,

                sum(
                    if(
                        e."$part_event" = 'pay_log'
                        AND coalesce(try_cast(e.payment AS double), 0) > 0,
                        try_cast(e.payment AS double) / 100.0,
                        0
                    )
                ) AS payment,

                sum(
                    if(
                        e."$part_event" = 'pay_log'
                        AND coalesce(try_cast(e.payment AS double), 0) > 0
                        AND lower(
                            coalesce(cast(e."system" AS varchar), '')
                        ) = 'ios',
                        try_cast(e.payment AS double) / 100.0,
                        0
                    )
                ) AS ios_payment,

                sum(
                    if(
                        e."$part_event" = 'pay_log'
                        AND coalesce(try_cast(e.payment AS double), 0) > 0
                        AND lower(
                            coalesce(cast(e."system" AS varchar), '')
                        ) <> 'ios',
                        try_cast(e.payment AS double) / 100.0,
                        0
                    )
                ) AS android_payment

            FROM ta.v_event_41 e

            INNER JOIN
            (
                SELECT
                    y."#account_id",
                    y.player_identity AS "open_id",

                    first_value(y.reg_channel) OVER (
                        PARTITION BY y.player_identity
                        ORDER BY
                            y.create_role_time,
                            y."#account_id"
                    ) AS active_channel,

                    first_value(y.media_platform) OVER (
                        PARTITION BY y.player_identity
                        ORDER BY
                            y.create_role_time,
                            y."#account_id"
                    ) AS ad_platform,

                    min(y.create_role_time) OVER (
                        PARTITION BY y.player_identity
                    ) AS openid_create_role

                FROM
                (
                    SELECT
                        x."#account_id",
                        x.create_role_time,

                        coalesce(
                            nullif(trim(cast(x.nb_open_id AS varchar)), ''),
                            nullif(trim(cast(x.open_id AS varchar)), ''),
                            cast(x."#account_id" AS varchar)
                        ) AS player_identity,

                        coalesce(
                            nullif(trim(cast(x.channel_id AS varchar)), ''),
                            '未知渠道'
                        ) AS reg_channel,

                        coalesce(
                            nullif(trim(cast(x.ad_platform AS varchar)), ''),
                            '自然量'
                        ) AS media_platform

                    FROM
                    (
                        SELECT
                            vu.*,
                            row_number() OVER (
                                PARTITION BY vu."#account_id"
                                ORDER BY
                                    vu."#active_time" DESC,
                                    vu.create_role_time
                            ) AS account_rank

                        FROM ta.v_user_41 vu

                        WHERE vu.domain = 'release'
                          AND vu."#reg_time" IS NOT NULL
                          AND vu."#account_id" IS NOT NULL
                          AND vu.create_role_time IS NOT NULL
                    ) x

                    WHERE x.account_rank = 1
                ) y
            ) u
              ON e."#account_id" = u."#account_id"

            WHERE e."$part_event" IN (
                    'in_out_log',
                    'pay_log'
                  )
              AND e.domain = 'release'
              AND e.${PartDate:date}

            GROUP BY
                u.active_channel,
                u.ad_platform,
                u."open_id",
                u.openid_create_role,
                date(e."$part_date")
        ) d

        WHERE is_active = 1
    ) t

    WHERE 1 = 1
      ${Selector:selector1}
      ${Selector:selector2}

    GROUP BY
        active_channel,
        logindate
) a

LEFT JOIN
(
    SELECT
        active_channel,
        date(openid_create_role) AS "新增日期",
        count(DISTINCT "open_id") AS "新增",

        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 0,
            round(sum(if(pay_days BETWEEN 1 AND 1, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV1",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 1,
            round(sum(if(pay_days BETWEEN 1 AND 2, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV2",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 2,
            round(sum(if(pay_days BETWEEN 1 AND 3, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV3",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 3,
            round(sum(if(pay_days BETWEEN 1 AND 4, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV4",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 4,
            round(sum(if(pay_days BETWEEN 1 AND 5, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV5",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 5,
            round(sum(if(pay_days BETWEEN 1 AND 6, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV6",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 6,
            round(sum(if(pay_days BETWEEN 1 AND 7, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV7",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 7,
            round(sum(if(pay_days BETWEEN 1 AND 8, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV8",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 8,
            round(sum(if(pay_days BETWEEN 1 AND 9, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV9",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 9,
            round(sum(if(pay_days BETWEEN 1 AND 10, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV10",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 10,
            round(sum(if(pay_days BETWEEN 1 AND 11, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV11",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 11,
            round(sum(if(pay_days BETWEEN 1 AND 12, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV12",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 12,
            round(sum(if(pay_days BETWEEN 1 AND 13, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV13",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 13,
            round(sum(if(pay_days BETWEEN 1 AND 14, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV14",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 20,
            round(sum(if(pay_days BETWEEN 1 AND 21, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV21",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 29,
            round(sum(if(pay_days BETWEEN 1 AND 30, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV30",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 44,
            round(sum(if(pay_days BETWEEN 1 AND 45, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV45",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 59,
            round(sum(if(pay_days BETWEEN 1 AND 60, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV60",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 74,
            round(sum(if(pay_days BETWEEN 1 AND 75, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV75",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 89,
            round(sum(if(pay_days BETWEEN 1 AND 90, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV90",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 104,
            round(sum(if(pay_days BETWEEN 1 AND 105, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV105",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 119,
            round(sum(if(pay_days BETWEEN 1 AND 120, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV120",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 134,
            round(sum(if(pay_days BETWEEN 1 AND 135, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV135",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 149,
            round(sum(if(pay_days BETWEEN 1 AND 150, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV150",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 179,
            round(sum(if(pay_days BETWEEN 1 AND 180, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV180",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 209,
            round(sum(if(pay_days BETWEEN 1 AND 210, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV210",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 239,
            round(sum(if(pay_days BETWEEN 1 AND 240, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV240",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 269,
            round(sum(if(pay_days BETWEEN 1 AND 270, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV270",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 299,
            round(sum(if(pay_days BETWEEN 1 AND 300, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV300",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 329,
            round(sum(if(pay_days BETWEEN 1 AND 330, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV330",
        if(date_diff('day', date(openid_create_role), date(date_add('day',-1,date(now())))) >= 359,
            round(sum(if(pay_days BETWEEN 1 AND 360, payment, 0)) * 1.00 / nullif(count(DISTINCT "open_id"), 0), 2),
            NULL
        ) AS "LTV360",

        round(
            sum(if(pay_days BETWEEN 1 AND 10000, payment, 0)) * 1.00
            / nullif(count(DISTINCT "open_id"), 0),
            2
        ) AS "LTV终身"

    FROM
    (
        SELECT
            u.active_channel,
            u.ad_platform,
            u."open_id",
            u.openid_create_role,

            date_diff(
                'day',
                date(u.openid_create_role),
                date(p."$part_date")
            ) + 1 AS pay_days,

            coalesce(try_cast(p.payment AS double), 0) / 100.0 AS payment

        FROM
        (
            SELECT
                z."#account_id",
                z."open_id",
                z.active_channel,
                z.ad_platform,
                z.openid_create_role,
                date_format(
                    z.openid_create_role,
                    '%Y-%m-%d'
                ) AS "$part_date"

            FROM
            (
                SELECT
                    y."#account_id",
                    y.player_identity AS "open_id",

                    first_value(y.reg_channel) OVER (
                        PARTITION BY y.player_identity
                        ORDER BY
                            y.create_role_time,
                            y."#account_id"
                    ) AS active_channel,

                    first_value(y.media_platform) OVER (
                        PARTITION BY y.player_identity
                        ORDER BY
                            y.create_role_time,
                            y."#account_id"
                    ) AS ad_platform,

                    min(y.create_role_time) OVER (
                        PARTITION BY y.player_identity
                    ) AS openid_create_role

                FROM
                (
                    SELECT
                        x."#account_id",
                        x.create_role_time,

                        coalesce(
                            nullif(trim(cast(x.nb_open_id AS varchar)), ''),
                            nullif(trim(cast(x.open_id AS varchar)), ''),
                            cast(x."#account_id" AS varchar)
                        ) AS player_identity,

                        coalesce(
                            nullif(trim(cast(x.channel_id AS varchar)), ''),
                            '未知渠道'
                        ) AS reg_channel,

                        coalesce(
                            nullif(trim(cast(x.ad_platform AS varchar)), ''),
                            '自然量'
                        ) AS media_platform

                    FROM
                    (
                        SELECT
                            vu.*,
                            row_number() OVER (
                                PARTITION BY vu."#account_id"
                                ORDER BY
                                    vu."#active_time" DESC,
                                    vu.create_role_time
                            ) AS account_rank

                        FROM ta.v_user_41 vu

                        WHERE vu.domain = 'release'
                          AND vu."#reg_time" IS NOT NULL
                          AND vu."#account_id" IS NOT NULL
                          AND vu.create_role_time IS NOT NULL
                    ) x

                    WHERE x.account_rank = 1
                ) y
            ) z
        ) u

        LEFT JOIN ta.v_event_41 p
          ON p."#account_id" = u."#account_id"
         AND p."$part_event" = 'pay_log'
         AND p.domain = 'release'
         AND coalesce(try_cast(p.payment AS double), 0) > 0
         AND p."$part_date" >= cast(date(u.openid_create_role) AS varchar)
         AND p."$part_date" <= cast(date(date_add('day',-1,date(now()))) AS varchar)

        WHERE u.${PartDate:date}
          ${Selector:selector1}
          ${Selector:selector2}
    ) t

    GROUP BY
        active_channel,
        date(openid_create_role)
) b
  ON a."日期" = b."新增日期"
 AND a.active_channel = b.active_channel

ORDER BY
    a."日期",
    a.active_channel