SELECT
    /*----------------------------- 新增 --------------------------------------*/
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
        0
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

    /*----------------------------- 活跃 / 付费 --------------------------------------*/

    round(
        sum(
            if(
                "system" = 'ios',
                coalesce(payment, 0),
                0
            )
        ),
        0
    ) "IOS内购流水",

    round(
        sum(
            if(
                "system" <> 'ios',
                coalesce(payment, 0),
                0
            )
        ),
        0
    ) "安卓内购流水",

    round(
        sum(
            coalesce(payment, 0)
        ),
        0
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
        "region_id",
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
           下方了活跃 + 当日支付

           活跃事件：
           in_out_log

           粒度：
           角色 × 日期
           ============================================================ */
        SELECT
            t_2."system",
            t_1."#account_id",
            t_1.logindate,
            t_2.paydate,
            t_2.payment

        FROM
        (
            SELECT
                "#account_id",
                "$part_date" logindate

            FROM ta.v_event_41

            WHERE
                "$part_event" = 'in_out_log'

                /* 历史扫描下限，用于控制事件表扫描范围 */
                AND "$part_date" >= '2026-01-01'

                AND "$part_date" <= date_format(
                    current_date,
                    '%Y-%m-%d'
                )

                AND "domain" = 'release'

                AND "#account_id" IS NOT NULL

            GROUP BY
                "#account_id",
                "$part_date"

        ) t_1

        LEFT JOIN
        (
            /* ========================================================
               下方了支付

               payment 单位：分
               /100 转为元

               不套用步步：
               change_reason = 1
               pay_result = 1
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

                AND "$part_date" <= date_format(
                    current_date,
                    '%Y-%m-%d'
                )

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
           下方了用户信息

           open_id：
           这里统一使用 nb_open_id 作为跨角色 / 跨渠道玩家身份

           active_channel：
           同一 nb_open_id 最早创角对应的 channel_id

           openid_create_role：
           同一 nb_open_id 最早创角时间

           ad_platform：
           取同一 nb_open_id 最早创角对应的媒体平台
           空值 / 空字符串 = 自然量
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

                ORDER BY
                    "create_role_time"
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

                ORDER BY
                    "create_role_time"
            ) "ad_platform",

            "nb_open_id" "open_id",

            "#account_id",

            "region_id",

            "#active_time",

            "#reg_time",

            "create_role_time" create_time,

            min(
                "#active_time"
            ) OVER
            (
                PARTITION BY "nb_open_id"
            ) openid_active,

            min(
                "#reg_time"
            ) OVER
            (
                PARTITION BY "nb_open_id"
            ) openid_reg,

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
    date(logindate)${Time:time3}

    AND "ad_platform"${Text:text6}

    AND active_channel${Text:text4}

    /*
     * 下方了用户表 region_id 为 varchar，
     * 原步步看板这里使用 Number 筛选，因此转成 double
     */
    AND try_cast(
        "region_id" AS double
    )${Number:number5}

/*
GROUP BY
    date(logindate)

ORDER BY
    date(logindate) DESC
*/
;