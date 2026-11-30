SELECT 
    year(date(openid_create_role)) "年份",
    month(date(openid_create_role)) "月份",
    "ad_platform" "媒体平台",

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

    /*----------------------------- 后续表现 --------------------------------------*/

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
        t_3."#account_id",
        t_3.logindate,
        t_3.paydate,
        t_3.payment,

        t_4."ad_platform",
        t_4."open_id",
        t_4.openid_create_role,
        t_4.openid_region_id,

        date_diff(
            'day',
            date(t_4.openid_create_role),
            date(t_3.logindate)
        ) + 1 login_days,

        date_diff(
            'day',
            date(t_4.openid_create_role),
            date(t_3.paydate)
        ) + 1 pay_days

    FROM 
    (
        /* ============================================================
           下方了活跃 + 当日支付
           ============================================================ */
        SELECT
            t_1."#account_id",
            t_1.logindate,
            t_2.paydate,
            t_2.payment

        FROM
        (
            /* ========================================================
               活跃：
               下方了使用 in_out_log
               ======================================================== */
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
            /* ========================================================
               支付：
               payment 原始单位为分
               /100 转元

               不限制：
               change_reason
               pay_result
               ======================================================== */
            SELECT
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
                "#account_id",
                "$part_date"

        ) t_2

            ON t_1."#account_id" = t_2."#account_id"

            AND t_1.logindate = t_2.paydate

    ) t_3

    INNER JOIN
    (
        /* ============================================================
           下方了新增 cohort

           open_id：
           统一按 nb_open_id

           openid_create_role：
           同一 nb_open_id 最早创角时间

           ad_platform：
           同一 nb_open_id 最早创角角色媒体

           openid_region_id：
           同一 nb_open_id 最早创角角色区服
           ============================================================ */
        SELECT
            u."#account_id",

            u."nb_open_id" "open_id",

            min(
                u."create_role_time"
            ) OVER
            (
                PARTITION BY u."nb_open_id"
            ) openid_create_role,

            first_value(
                coalesce(
                    nullif(
                        trim(
                            cast(
                                u."ad_platform" AS varchar
                            )
                        ),
                        ''
                    ),
                    '自然量'
                )
            ) OVER
            (
                PARTITION BY u."nb_open_id"

                ORDER BY
                    u."create_role_time"
            ) "ad_platform",

            first_value(
                u."region_id"
            ) OVER
            (
                PARTITION BY u."nb_open_id"

                ORDER BY
                    u."create_role_time"
            ) openid_region_id

        FROM ta.v_user_41 u

        WHERE
            u."domain" = 'release'

            AND u."#reg_time" IS NOT NULL

            AND u."nb_open_id" IS NOT NULL

            AND trim(
                cast(
                    u."nb_open_id" AS varchar
                )
            ) <> ''

            AND u."create_role_time" IS NOT NULL

    ) t_4

        ON t_3."#account_id" = t_4."#account_id"

)

WHERE
    date(openid_create_role)${Time:time3}

GROUP BY
    year(date(openid_create_role)),
    month(date(openid_create_role)),
    "ad_platform"

ORDER BY
    year(date(openid_create_role)) DESC,
    month(date(openid_create_role)) DESC,
    "ad_platform"
;