SELECT
    date(openid_create_role) "日期",

    /* active_channel "用户来源渠道", */

    count(
        DISTINCT if(
            login_days = 1,
            "open_id",
            NULL
        )
    ) "新增玩家数",

    count(
        DISTINCT if(
            pay_days = 1
            AND payment > 0,
            "open_id",
            NULL
        )
    ) "新增首日付费玩家数",

    round(
        sum(
            if(
                pay_days = 1,
                coalesce(payment, 0),
                0
            )
        ),
        2
    ) "新增首日充值金额",

    cast(
        if(
            count(
                DISTINCT if(
                    login_days = 1,
                    "open_id",
                    NULL
                )
            ) = 0,
            0,
            count(
                DISTINCT if(
                    pay_days = 1
                    AND payment > 0,
                    "open_id",
                    NULL
                )
            ) * 1.00 * 100
            /
            count(
                DISTINCT if(
                    login_days = 1,
                    "open_id",
                    NULL
                )
            )
        ) AS varchar
    ) || '%' "新增首日付费率",

    if(
        count(
            DISTINCT if(
                login_days = 1,
                "open_id",
                NULL
            )
        ) = 0,
        0,
        round(
            sum(
                if(
                    pay_days = 1,
                    coalesce(payment, 0),
                    0
                )
            ) * 1.00
            /
            count(
                DISTINCT if(
                    login_days = 1,
                    "open_id",
                    NULL
                )
            ),
            2
        )
    ) "新增首日ARPU",

    if(
        count(
            DISTINCT if(
                pay_days = 1
                AND payment > 0,
                "open_id",
                NULL
            )
        ) = 0,
        0,
        round(
            sum(
                if(
                    pay_days = 1,
                    coalesce(payment, 0),
                    0
                )
            ) * 1.00
            /
            count(
                DISTINCT if(
                    pay_days = 1
                    AND payment > 0,
                    "open_id",
                    NULL
                )
            ),
            2
        )
    ) "新增首日ARPPU",

    /*----------------------------- 累计表现 --------------------------------------*/

    round(
        sum(
            coalesce(payment, 0)
        ),
        2
    ) "内购流水",

    count(
        DISTINCT "open_id"
    ) "DAU",

    count(
        DISTINCT if(
            payment > 0,
            "open_id",
            NULL
        )
    ) "付费人数",

    cast(
        if(
            count(
                DISTINCT "open_id"
            ) = 0,
            0,
            count(
                DISTINCT if(
                    payment > 0,
                    "open_id",
                    NULL
                )
            ) * 1.00 * 100
            /
            count(
                DISTINCT "open_id"
            )
        ) AS varchar
    ) || '%' "付费率",

    if(
        count(
            DISTINCT "open_id"
        ) = 0,
        0,
        round(
            sum(
                coalesce(payment, 0)
            ) * 1.00
            /
            count(
                DISTINCT "open_id"
            ),
            2
        )
    ) "ARPU",

    if(
        count(
            DISTINCT if(
                payment > 0,
                "open_id",
                NULL
            )
        ) = 0,
        0,
        round(
            sum(
                coalesce(payment, 0)
            ) * 1.00
            /
            count(
                DISTINCT if(
                    payment > 0,
                    "open_id",
                    NULL
                )
            ),
            2
        )
    ) "ARPPU"

FROM
(
    SELECT
        active_channel,
        reg_channel,
        "system",
        t_3."#account_id",
        logindate,
        paydate,
        payment,
        "ad_platform",
        "open_id",
        openid_create_role,

        date_diff(
            'day',
            date(openid_create_role),
            date(logindate)
        ) + 1 login_days,

        date_diff(
            'day',
            date(openid_create_role),
            date(paydate)
        ) + 1 pay_days

    FROM
    (
        /* ============================================================
           下方了活跃 + 当日付费
           ============================================================ */
        SELECT
            t_2."system",
            t_1."#account_id",
            t_1.logindate,
            t_2.paydate,
            t_2.payment

        FROM
        (
            /* ========================================================
               活跃事件：
               下方了使用 in_out_log
               ======================================================== */
            SELECT
                "#account_id",
                "$part_date" logindate

            FROM ta.v_event_41

            WHERE
                "$part_event" = 'in_out_log'

                AND "$part_date" >= '2026-01-01'

                AND date("$part_date") <= current_date

                AND "domain" = 'release'

                AND "#account_id" IS NOT NULL

            GROUP BY
                "#account_id",
                "$part_date"

        ) t_1

        LEFT JOIN
        (
            /* ========================================================
               下方了实际付费

               payment 原始单位：分
               /100 转元

               不限制：
               change_reason
               pay_result
               ======================================================== */
            SELECT
                "system",
                "#account_id",
                "$part_date" paydate,

                "payment" / 100.0 payment

            FROM ta.v_event_41

            WHERE
                "$part_event" = 'pay_log'

                AND "$part_date" >= '2026-01-01'

                AND date("$part_date") <= current_date

                AND "domain" = 'release'

                AND "#account_id" IS NOT NULL

                AND "payment" > 0

        ) t_2

            ON t_1."#account_id" = t_2."#account_id"

            AND t_1.logindate = t_2.paydate

    ) t_3

    INNER JOIN
    (
        /* ============================================================
           下方了玩家身份

           跨角色统一使用 nb_open_id

           active_channel：
           同一 nb_open_id 最早创角角色渠道

           openid_create_role：
           同一 nb_open_id 最早创角时间

           create_role_time 已经是 timestamp
           不使用 from_unixtime
           ============================================================ */
        SELECT
            cast(
                "channel_id" AS varchar
            ) reg_channel,

            first_value(
                cast(
                    "channel_id" AS varchar
                )
            ) OVER
            (
                PARTITION BY "nb_open_id"

                ORDER BY "create_role_time"
            ) active_channel,

            first_value(
                coalesce(
                    nullif(
                        trim(
                            cast(
                                "ad_platform" AS varchar
                            )
                        ),
                        ''
                    ),
                    '自然量'
                )
            ) OVER
            (
                PARTITION BY "nb_open_id"

                ORDER BY "create_role_time"
            ) "ad_platform",

            "nb_open_id" "open_id",

            "#account_id",

            "region_id",

            "create_role_time" create_time,

            min(
                "create_role_time"
            ) OVER
            (
                PARTITION BY "nb_open_id"
            ) openid_create_role

        FROM ta.v_user_41

        WHERE
            "#reg_time" IS NOT NULL

            AND "domain" = 'release'

            AND "nb_open_id" IS NOT NULL

            AND "create_role_time" IS NOT NULL

    ) t_4

        ON t_3."#account_id" = t_4."#account_id"

)

WHERE
    date(openid_create_role)${Time:time3}

GROUP BY
    date(openid_create_role)
    /* ,active_channel */

ORDER BY
    date(openid_create_role) DESC
    /* ,active_channel */
;