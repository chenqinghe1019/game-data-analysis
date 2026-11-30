SELECT 
    year(date(logindate)) "年份",
    month(date(logindate)) "月份",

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

    /*----------------------------- 月度活跃 / 付费 --------------------------------------*/

    round(
        sum(
            if(
                "system" = 'ios',
                coalesce(payment, 0),
                0
            )
        ),
        2
    ) "IOS内购流水",

    round(
        sum(
            if(
                "system" <> 'ios',
                coalesce(payment, 0),
                0
            )
        ),
        2
    ) "安卓内购流水",

    round(
        sum(
            coalesce(payment, 0)
        ),
        2
    ) "内购流水",

    count(
        DISTINCT "open_id"
    ) "MAU",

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
        channel_id,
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
        SELECT 
            t_2.channel_id,
            t_2."system",
            t_1."#account_id",
            t_1.logindate,
            t_2.paydate,
            t_2.payment

        FROM 
        (
            /* =========================================================
               下方了活跃
               ========================================================= */
            SELECT 
                "#account_id",
                "$part_date" logindate

            FROM ta.v_event_41

            WHERE 
                "$part_event" = 'in_out_log'

                AND "$part_date" >= '2025-10-16'

                AND date_format(
                    "#event_time",
                    '%Y-%m-%d %T:%M'
                ) >= '2025-10-16 09:45'

                AND date("$part_date") <= current_date

                AND "domain" = 'release'

                AND "#account_id" IS NOT NULL

            GROUP BY 
                "#account_id",
                "$part_date"

        ) t_1

        LEFT JOIN 
        (
            /* =========================================================
               下方了支付

               payment：分 → 元

               不限制：
               pay_result
               change_reason
               ========================================================= */
            SELECT 
                cast(
                    "channel_id" AS varchar
                ) channel_id,

                "system",
                "#account_id",
                "$part_date" paydate,

                sum(
                    "payment"
                ) / 100.0 payment

            FROM ta.v_event_41

            WHERE 
                "$part_event" = 'pay_log'

                AND "$part_date" >= '2025-10-16'

                AND date_format(
                    "#event_time",
                    '%Y-%m-%d %T:%M'
                ) >= '2025-10-16 09:45'

                AND date("$part_date") <= current_date

                AND "domain" = 'release'

                AND "#account_id" IS NOT NULL

                AND "payment" > 0

            GROUP BY 
                cast(
                    "channel_id" AS varchar
                ),
                "system",
                "#account_id",
                "$part_date"

        ) t_2

            ON t_1."#account_id" = t_2."#account_id"

            AND t_1.logindate = t_2.paydate

    ) t_3

    INNER JOIN 
    (
        /* =============================================================
           下方了玩家信息

           open_id：
           统一使用 nb_open_id

           active_channel：
           同一 nb_open_id 最早创角角色渠道

           ad_platform：
           同一 nb_open_id 最早创角角色媒体

           openid_create_role：
           同一 nb_open_id 最早创角时间
           ============================================================= */
        SELECT 
            r."#account_id",

            r."nb_open_id" "open_id",

            cast(
                r."channel_id" AS varchar
            ) reg_channel,

            d.active_channel,

            d."ad_platform",

            d.openid_create_role

        FROM ta.v_user_41 r

        INNER JOIN
        (
            SELECT
                "nb_open_id",

                min(
                    "create_role_time"
                ) openid_create_role,

                min_by(
                    cast(
                        "channel_id" AS varchar
                    ),
                    "create_role_time"
                ) active_channel,

                min_by(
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
                    ),
                    "create_role_time"
                ) "ad_platform"

            FROM ta.v_user_41

            WHERE
                "domain" = 'release'

                AND "#reg_time" IS NOT NULL

                AND "nb_open_id" IS NOT NULL

                AND trim(
                    cast(
                        "nb_open_id" AS varchar
                    )
                ) <> ''

                AND "create_role_time" IS NOT NULL

            GROUP BY
                "nb_open_id"

        ) d

            ON r."nb_open_id" = d."nb_open_id"

        WHERE
            r."domain" = 'release'

            AND r."#reg_time" IS NOT NULL

            AND r."nb_open_id" IS NOT NULL

    ) t_4

        ON t_3."#account_id" = t_4."#account_id"

)

WHERE 
    date(logindate)${Time:time3}

    ${Selector:selector1}

    ${Selector:selector2}
 
GROUP BY 
    year(date(logindate)),
    month(date(logindate))

ORDER BY 
    year(date(logindate)) DESC,
    month(date(logindate)) DESC
;