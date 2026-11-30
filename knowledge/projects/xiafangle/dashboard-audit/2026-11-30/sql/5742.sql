SELECT
    a."年份",
    a."月份",
    b."channel_id" "充值渠道ID",

    CASE
        WHEN b."channel_id" = '3056222' THEN '官方Android渠道'
        WHEN b."channel_id" = '3056221' THEN '好游快爆'
        WHEN b."channel_id" = '3056220' THEN '支付宝小游戏'
        WHEN b."channel_id" = '3056219' THEN '抖音直播投放包'
        WHEN b."channel_id" = '3056218' THEN '主播直播体验包'
        WHEN b."channel_id" = '3056215' THEN '官方Apple渠道'
        WHEN b."channel_id" = '3056214' THEN '抖音小游戏'
        WHEN b."channel_id" = '3056211' THEN '微信小游戏'
        WHEN b."channel_id" = '3056210' THEN 'TapTap'
        ELSE '其他渠道'
    END "充值渠道",

    a."新增玩家数",

    coalesce(
        b."新增首日付费玩家数",
        0
    ) "新增首日付费玩家数",

    round(
        coalesce(
            b."新增首日充值金额",
            0
        ),
        2
    ) "新增首日充值金额",

    cast(
        if(
            a."新增玩家数" = 0,
            0,
            coalesce(
                b."新增首日付费玩家数",
                0
            ) * 1.00 * 100
            /
            a."新增玩家数"
        ) AS varchar
    ) || '%' "新增首日付费率",

    if(
        a."新增玩家数" = 0,
        0,
        round(
            coalesce(
                b."新增首日充值金额",
                0
            ) * 1.00
            /
            a."新增玩家数",
            2
        )
    ) "新增首日ARPU",

    if(
        coalesce(
            b."新增首日付费玩家数",
            0
        ) = 0,
        0,
        round(
            coalesce(
                b."新增首日充值金额",
                0
            ) * 1.00
            /
            b."新增首日付费玩家数",
            2
        )
    ) "新增首日ARPPU",

    /*----------------------------- 月度付费 --------------------------------------*/

    round(
        coalesce(
            b."IOS内购流水",
            0
        ),
        2
    ) "IOS内购流水",

    round(
        coalesce(
            b."安卓内购流水",
            0
        ),
        2
    ) "安卓内购流水",

    round(
        coalesce(
            b."内购流水",
            0
        ),
        2
    ) "内购流水",

    a."MAU",

    coalesce(
        b."付费人数",
        0
    ) "付费人数",

    cast(
        if(
            a."MAU" = 0,
            0,
            coalesce(
                b."付费人数",
                0
            ) * 1.00 * 100
            /
            a."MAU"
        ) AS varchar
    ) || '%' "付费率",

    if(
        a."MAU" = 0,
        0,
        round(
            coalesce(
                b."内购流水",
                0
            ) * 1.00
            /
            a."MAU",
            2
        )
    ) "ARPU",

    if(
        coalesce(
            b."付费人数",
            0
        ) = 0,
        0,
        round(
            coalesce(
                b."内购流水",
                0
            ) * 1.00
            /
            b."付费人数",
            2
        )
    ) "ARPPU"

FROM
(
    /*================================================================
      月度总新增 / MAU
      不按充值渠道拆分
      作为所有充值渠道统一分母
      ================================================================*/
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
            DISTINCT "open_id"
        ) "MAU"

    FROM
    (
        SELECT
            t_1.logindate,

            t_4."open_id",
            t_4.openid_create_role,
            t_4.active_channel,
            t_4.reg_channel,
            t_4."ad_platform",

            date_diff(
                'day',
                date(t_4.openid_create_role),
                date(t_1.logindate)
            ) + 1 login_days

        FROM
        (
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

        INNER JOIN
        (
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

            ON t_1."#account_id" = t_4."#account_id"

    )

    WHERE
        date(logindate)${Time:time3}

        ${Selector:selector1}

        ${Selector:selector2}

    GROUP BY
        year(date(logindate)),
        month(date(logindate))

) a

INNER JOIN
(
    /*================================================================
      各实际充值渠道付费表现
      channel_id 只来源于 pay_log
      ================================================================*/
    SELECT
        year(date(paydate)) "年份",
        month(date(paydate)) "月份",

        "channel_id",

        count(
            DISTINCT if(
                pay_days = 1,
                "open_id",
                NULL
            )
        ) "新增首日付费玩家数",

        round(
            sum(
                if(
                    pay_days = 1,
                    payment,
                    0
                )
            ),
            2
        ) "新增首日充值金额",

        round(
            sum(
                if(
                    "system" = 'ios',
                    payment,
                    0
                )
            ),
            2
        ) "IOS内购流水",

        round(
            sum(
                if(
                    "system" <> 'ios',
                    payment,
                    0
                )
            ),
            2
        ) "安卓内购流水",

        round(
            sum(payment),
            2
        ) "内购流水",

        count(
            DISTINCT "open_id"
        ) "付费人数"

    FROM
    (
        SELECT
            t_3."channel_id",
            t_3."system",
            t_3.paydate,
            t_3.payment,

            t_4."open_id",
            t_4.openid_create_role,
            t_4.active_channel,
            t_4.reg_channel,
            t_4."ad_platform",

            date_diff(
                'day',
                date(t_4.openid_create_role),
                date(t_3.paydate)
            ) + 1 pay_days

        FROM
        (
            /*==========================================================
              仍沿用原 SQL：
              只有当天存在 in_out_log 的支付进入统计
              ==========================================================*/
            SELECT
                t_2."channel_id",
                t_2."system",
                t_2."#account_id",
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

            INNER JOIN
            (
                SELECT
                    cast(
                        "channel_id" AS varchar
                    ) "channel_id",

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
        date(paydate)${Time:time3}

        ${Selector:selector1}

        ${Selector:selector2}

        AND "channel_id" IS NOT NULL

    GROUP BY
        year(date(paydate)),
        month(date(paydate)),
        "channel_id"

) b

    ON a."年份" = b."年份"
    AND a."月份" = b."月份"

ORDER BY
    a."年份" DESC,
    a."月份" DESC,
    b."channel_id"
;