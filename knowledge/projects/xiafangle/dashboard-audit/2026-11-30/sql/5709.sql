SELECT
    q."日期",

    CASE
        WHEN grouping(q."用户来源ID") = 1
        THEN '汇总'
        ELSE q."用户来源ID"
    END AS "用户来源ID",

    q."微端包ID",

    max(ch."微端包名称") AS "微端包名称",

    CASE
        WHEN grouping(q."新增类型") = 1
        THEN '汇总'
        ELSE q."新增类型"
    END AS "新增类型",

    /* =========================
       新增人数类：不打折
       ========================= */
    sum(
        q."渠道新增玩家数"
    ) AS "渠道新增玩家数",

    sum(
        q."渠道新增首日付费玩家数"
    ) AS "渠道新增首日付费玩家数",

    /* =========================
       新增流水类：
       3056211 3056211 转端 × 0.4；3056214 抖小转端 × 1.0；3056214 抖小转端 × 1.0
       ========================= */
    round(
        sum(
            CASE
                WHEN q."用户来源ID" = '3056211'
                THEN q."渠道新增首日充值金额" * 0.4
                ELSE q."渠道新增首日充值金额"
            END
        ),
        2
    ) AS "渠道新增首日充值金额",

    round(
        sum(
            CASE
                WHEN q."用户来源ID" = '3056211'
                THEN q."渠道新增后续总付费金额" * 0.4
                ELSE q."渠道新增后续总付费金额"
            END
        ),
        2
    ) AS "渠道新增后续总付费金额",

    /* =========================
       新增首日付费率
       人数口径，不打折
       ========================= */
    coalesce(
        sum(
            q."渠道新增首日付费玩家数"
        ) * 1.0000
        /
        nullif(
            sum(
                q."渠道新增玩家数"
            ),
            0
        ),
        0
    ) AS "渠道新增首日付费率",

    /* =========================
       新增首日 ARPU
       使用折算后首日充值金额
       ========================= */
    coalesce(
        sum(
            CASE
                WHEN q."用户来源ID" = '3056211'
                THEN q."渠道新增首日充值金额" * 0.4
                ELSE q."渠道新增首日充值金额"
            END
        )
        /
        nullif(
            sum(
                q."渠道新增玩家数"
            ),
            0
        ),
        0
    ) AS "新增首日ARPU",

    /* =========================
       新增首日 ARPPU
       使用折算后首日充值金额
       ========================= */
    coalesce(
        sum(
            CASE
                WHEN q."用户来源ID" = '3056211'
                THEN q."渠道新增首日充值金额" * 0.4
                ELSE q."渠道新增首日充值金额"
            END
        )
        /
        nullif(
            sum(
                q."渠道新增首日付费玩家数"
            ),
            0
        ),
        0
    ) AS "新增首日ARPPU",

    /* =========================
       IOS 流水
       3056211 转端 × 0.4；3056214 抖小转端 × 1.0
       ========================= */
    round(
        sum(
            CASE
                WHEN q."用户来源ID" = '3056211'
                THEN q."IOS内购流水" * 0.4
                ELSE q."IOS内购流水"
            END
        ),
        2
    ) AS "IOS内购流水",

    /* =========================
       安卓流水
       3056211 转端 × 0.4；3056214 抖小转端 × 1.0
       ========================= */
    round(
        sum(
            CASE
                WHEN q."用户来源ID" = '3056211'
                THEN q."安卓内购流水" * 0.4
                ELSE q."安卓内购流水"
            END
        ),
        2
    ) AS "安卓内购流水",

    /* =========================
       总内购流水
       3056211 转端 × 0.4；3056214 抖小转端 × 1.0
       ========================= */
    round(
        sum(
            CASE
                WHEN q."用户来源ID" = '3056211'
                THEN q."内购流水" * 0.4
                ELSE q."内购流水"
            END
        ),
        2
    ) AS "内购流水",

    /* =========================
       DAU / 付费人数不打折
       ========================= */
    sum(
        q."DAU"
    ) AS "DAU",

    sum(
        q."付费人数"
    ) AS "付费人数",

    coalesce(
        sum(
            q."付费人数"
        ) * 1.0000
        /
        nullif(
            sum(
                q."DAU"
            ),
            0
        ),
        0
    ) AS "付费率",

    /* =========================
       ARPU
       使用折算后的内购流水
       ========================= */
    coalesce(
        sum(
            CASE
                WHEN q."用户来源ID" = '3056211'
                THEN q."内购流水" * 0.4
                ELSE q."内购流水"
            END
        )
        /
        nullif(
            sum(
                q."DAU"
            ),
            0
        ),
        0
    ) AS "ARPU",

    /* =========================
       ARPPU
       使用折算后的内购流水
       ========================= */
    coalesce(
        sum(
            CASE
                WHEN q."用户来源ID" = '3056211'
                THEN q."内购流水" * 0.4
                ELSE q."内购流水"
            END
        )
        /
        nullif(
            sum(
                q."付费人数"
            ),
            0
        ),
        0
    ) AS "ARPPU"

FROM
(
    SELECT
        coalesce(
            d."日期",
            p."日期"
        ) AS "日期",

        coalesce(
            d."用户来源ID",
            p."用户来源ID"
        ) AS "用户来源ID",

        coalesce(
            d."微端包ID",
            p."微端包ID"
        ) AS "微端包ID",

        coalesce(
            d."新增类型",
            p."新增类型"
        ) AS "新增类型",

        coalesce(
            d."渠道新增玩家数",
            0
        ) AS "渠道新增玩家数",

        coalesce(
            d."渠道新增首日付费玩家数",
            0
        ) AS "渠道新增首日付费玩家数",

        coalesce(
            d."渠道新增首日充值金额",
            0
        ) AS "渠道新增首日充值金额",

        coalesce(
            d."渠道新增后续总付费金额",
            0
        ) AS "渠道新增后续总付费金额",

        coalesce(
            p."IOS内购流水",
            0
        ) AS "IOS内购流水",

        coalesce(
            p."安卓内购流水",
            0
        ) AS "安卓内购流水",

        coalesce(
            p."内购流水",
            0
        ) AS "内购流水",

        coalesce(
            d."DAU",
            0
        ) AS "DAU",

        coalesce(
            p."付费人数",
            0
        ) AS "付费人数"

    FROM
    (
        /* ============================================================
           活跃、新增和渠道新增后续付费
           ============================================================ */
        SELECT
            date(
                a.logindate
            ) AS "日期",

            u.active_channel AS "用户来源ID",

            a.event_channel AS "微端包ID",

            CASE
                WHEN u.active_channel IN ('3056211', '3056214')
                THEN '转端用户'
                ELSE '端包用户'
            END AS "新增类型",

            /* 第一次进入当前行为渠道 */
            count_if(
                a.logindate = f.first_logindate_channel
            ) AS "渠道新增玩家数",

            /* 第一次进入行为渠道当天付费 */
            count_if(
                a.logindate = f.first_logindate_channel
                AND coalesce(
                    np.payment,
                    0
                ) > 0
            ) AS "渠道新增首日付费玩家数",

            sum(
                if(
                    a.logindate = f.first_logindate_channel,
                    coalesce(
                        np.payment,
                        0
                    ),
                    0
                )
            ) AS "渠道新增首日充值金额",

            /* 从首次进入该行为渠道开始的后续总付费 */
            sum(
                if(
                    a.logindate = f.first_logindate_channel,
                    coalesce(
                        f.new_player_total_payment,
                        0
                    ),
                    0
                )
            ) AS "渠道新增后续总付费金额",

            count(*) AS "DAU"

        FROM
        (
            /* ========================================================
               统计周期实际行为玩家
               粒度：
               日期 × nb_open_id × 行为渠道
               ======================================================== */
            SELECT
                "$part_date" AS logindate,

                "nb_open_id",

                cast(
                    "channel_id" AS varchar
                ) AS event_channel

            FROM ta.v_event_41

            WHERE
                ${PartDate:date}

                AND "$part_event" = 'in_out_log'

                AND "domain" = 'release'

                AND "nb_open_id" IS NOT NULL

                AND "channel_id" IS NOT NULL

                AND cast(
                    "channel_id" AS varchar
                ) IN (
                    SELECT DISTINCT
                        cast("channel_id" AS varchar)
                    FROM ta_ext.channel_id_41
                    WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
                )

            GROUP BY
                "$part_date",
                "nb_open_id",
                cast(
                    "channel_id" AS varchar
                )

        ) a

        INNER JOIN
        (
            /* ============================================================
               玩家首次激活渠道 + 首次媒体
               ============================================================ */
            SELECT
                s."nb_open_id",

                s.active_channel,

                s.ad_platform

            FROM
            (
                SELECT
                    "nb_open_id",

                    min_by(
                        cast(
                            "channel_id" AS varchar
                        ),
                        "create_role_time"
                    ) AS active_channel,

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
                            'natural'
                        ),
                        "create_role_time"
                    ) AS ad_platform

                FROM ta.v_user_41

                WHERE
                    "domain" = 'release'

                    AND "nb_open_id" IS NOT NULL

                    AND "channel_id" IS NOT NULL

                    AND "create_role_time" IS NOT NULL

                GROUP BY
                    "nb_open_id"

            ) s

            WHERE
                s.ad_platform ${Text:text3}

                AND
                (
                    s.active_channel IN ('3056211', '3056214')
                    OR s.active_channel IN (
                    SELECT DISTINCT
                        cast("channel_id" AS varchar)
                    FROM ta_ext.channel_id_41
                    WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
                )
                )

        ) u

            ON a."nb_open_id" = u."nb_open_id"

        INNER JOIN
        (
            /* ============================================================
               玩家首次进入行为渠道日期
               + 首次进入以后该行为渠道全部付费
               ============================================================ */
            SELECT
                ff."nb_open_id",

                ff.event_channel,

                ff.first_logindate_channel,

                sum(
                    coalesce(
                        hp.payment,
                        0
                    )
                ) AS new_player_total_payment

            FROM
            (
                SELECT
                    "nb_open_id",

                    cast(
                        "channel_id" AS varchar
                    ) AS event_channel,

                    min(
                        "$part_date"
                    ) AS first_logindate_channel

                FROM ta.v_event_41

                WHERE
                    "$part_date" >= '2025-10-16'

                    AND "$part_date" <= date_format(
                        current_date,
                        '%Y-%m-%d'
                    )

                    AND "$part_event" = 'in_out_log'

                    AND "domain" = 'release'

                    AND "nb_open_id" IS NOT NULL

                    AND "channel_id" IS NOT NULL

                    AND cast(
                        "channel_id" AS varchar
                    ) IN (
                        SELECT DISTINCT
                            cast("channel_id" AS varchar)
                        FROM ta_ext.channel_id_41
                        WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
                    )

                GROUP BY
                    "nb_open_id",
                    cast(
                        "channel_id" AS varchar
                    )

            ) ff

            LEFT JOIN
            (
                SELECT
                    "$part_date" AS paydate,

                    "nb_open_id",

                    cast(
                        "channel_id" AS varchar
                    ) AS event_channel,

                    sum(
                        "payment"
                    ) / 100.0 AS payment

                FROM ta.v_event_41

                WHERE
                    "$part_date" >= '2025-10-16'

                    AND "$part_date" <= date_format(
                        current_date,
                        '%Y-%m-%d'
                    )

                    AND "$part_event" = 'pay_log'

                    AND "domain" = 'release'

                    AND "nb_open_id" IS NOT NULL

                    AND "channel_id" IS NOT NULL

                    AND "payment" > 0

                    AND cast(
                        "channel_id" AS varchar
                    ) IN (
                        SELECT DISTINCT
                            cast("channel_id" AS varchar)
                        FROM ta_ext.channel_id_41
                        WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
                    )

                GROUP BY
                    "$part_date",
                    "nb_open_id",
                    cast(
                        "channel_id" AS varchar
                    )

            ) hp

                ON ff."nb_open_id" = hp."nb_open_id"

                AND ff.event_channel = hp.event_channel

                AND hp.paydate >= ff.first_logindate_channel

            GROUP BY
                ff."nb_open_id",
                ff.event_channel,
                ff.first_logindate_channel

        ) f

            ON a."nb_open_id" = f."nb_open_id"

            AND a.event_channel = f.event_channel

        LEFT JOIN
        (
            /* ============================================================
               渠道新增首日付费
               ============================================================ */
            SELECT
                "$part_date" AS paydate,

                "nb_open_id",

                cast(
                    "channel_id" AS varchar
                ) AS event_channel,

                sum(
                    "payment"
                ) / 100.0 AS payment

            FROM ta.v_event_41

            WHERE
                ${PartDate:date}

                AND "$part_event" = 'pay_log'

                AND "domain" = 'release'

                AND "nb_open_id" IS NOT NULL

                AND "channel_id" IS NOT NULL

                AND "payment" > 0

                AND cast(
                    "channel_id" AS varchar
                ) IN (
                    SELECT DISTINCT
                        cast("channel_id" AS varchar)
                    FROM ta_ext.channel_id_41
                    WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
                )

            GROUP BY
                "$part_date",
                "nb_open_id",
                cast(
                    "channel_id" AS varchar
                )

        ) np

            ON a.logindate = np.paydate

            AND a."nb_open_id" = np."nb_open_id"

            AND a.event_channel = np.event_channel

        GROUP BY
            date(
                a.logindate
            ),

            u.active_channel,

            a.event_channel,

            CASE
                WHEN u.active_channel IN ('3056211', '3056214')
                THEN '转端用户'
                ELSE '端包用户'
            END

    ) d

    FULL OUTER JOIN
    (
        /* ============================================================
           当前支付行为渠道完整流水与付费人数
           不要求当天存在 in_out_log
           ============================================================ */
        SELECT
            date(
                pp.paydate
            ) AS "日期",

            pu.active_channel AS "用户来源ID",

            pp.event_channel AS "微端包ID",

            CASE
                WHEN pu.active_channel IN ('3056211', '3056214')
                THEN '转端用户'
                ELSE '端包用户'
            END AS "新增类型",

            sum(
                pp.ios_payment
            ) AS "IOS内购流水",

            sum(
                pp.android_payment
            ) AS "安卓内购流水",

            sum(
                pp.payment
            ) AS "内购流水",

            count_if(
                pp.payment > 0
            ) AS "付费人数"

        FROM
        (
            SELECT
                "$part_date" AS paydate,

                "nb_open_id",

                cast(
                    "channel_id" AS varchar
                ) AS event_channel,

                /* IOS流水 */
                sum(
                    if(
                        "system" = 'ios',
                        "payment",
                        0
                    )
                ) / 100.0 AS ios_payment,

                /* 安卓流水 */
                sum(
                    if(
                        "system" <> 'ios',
                        "payment",
                        0
                    )
                ) / 100.0 AS android_payment,

                /* 当前支付行为渠道全部内购流水 */
                sum(
                    "payment"
                ) / 100.0 AS payment

            FROM ta.v_event_41

            WHERE
                ${PartDate:date}

                AND "$part_event" = 'pay_log'

                AND "domain" = 'release'

                AND "nb_open_id" IS NOT NULL

                AND "channel_id" IS NOT NULL

                AND "payment" > 0

                AND cast(
                    "channel_id" AS varchar
                ) IN (
                    SELECT DISTINCT
                        cast("channel_id" AS varchar)
                    FROM ta_ext.channel_id_41
                    WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
                )

            GROUP BY
                "$part_date",
                "nb_open_id",
                cast(
                    "channel_id" AS varchar
                )

        ) pp

        INNER JOIN
        (
            /* ============================================================
               关联首次激活渠道 + 首次媒体
               ============================================================ */
            SELECT
                s."nb_open_id",

                s.active_channel,

                s.ad_platform

            FROM
            (
                SELECT
                    "nb_open_id",

                    min_by(
                        cast(
                            "channel_id" AS varchar
                        ),
                        "create_role_time"
                    ) AS active_channel,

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
                            'natural'
                        ),
                        "create_role_time"
                    ) AS ad_platform

                FROM ta.v_user_41

                WHERE
                    "domain" = 'release'

                    AND "nb_open_id" IS NOT NULL

                    AND "channel_id" IS NOT NULL

                    AND "create_role_time" IS NOT NULL

                GROUP BY
                    "nb_open_id"

            ) s

            WHERE
                s.ad_platform ${Text:text3}

                AND
                (
                    s.active_channel IN ('3056211', '3056214')
                    OR s.active_channel IN (
                    SELECT DISTINCT
                        cast("channel_id" AS varchar)
                    FROM ta_ext.channel_id_41
                    WHERE "channel_type" IN ('官方Android渠道','官方Apple渠道')
                )
                )

        ) pu

            ON pp."nb_open_id" = pu."nb_open_id"

        GROUP BY
            date(
                pp.paydate
            ),

            pu.active_channel,

            pp.event_channel,

            CASE
                WHEN pu.active_channel IN ('3056211', '3056214')
                THEN '转端用户'
                ELSE '端包用户'
            END

    ) p

        ON d."日期" = p."日期"

        AND d."用户来源ID" = p."用户来源ID"

        AND d."微端包ID" = p."微端包ID"

        AND d."新增类型" = p."新增类型"

) q

LEFT JOIN
(
    SELECT
        cast("channel_id" AS varchar) AS "微端包ID",
        max("channel_name") AS "微端包名称"

    FROM ta_ext.channel_id_41

    WHERE
        "channel_type" IN ('官方Android渠道','官方Apple渠道')

    GROUP BY
        cast("channel_id" AS varchar)
) ch

    ON q."微端包ID" = ch."微端包ID"

GROUP BY
    GROUPING SETS
    (
        (
            q."日期",
            q."用户来源ID",
            q."微端包ID",
            q."新增类型"
        ),
        (
            q."日期",
            q."微端包ID"
        )
    )

ORDER BY
    "日期",
    "微端包ID",

    CASE
        WHEN "新增类型" = '端包用户' THEN 1
        WHEN "新增类型" = '转端用户' THEN 2
        WHEN "新增类型" = '汇总' THEN 3
        ELSE 4
    END,

    "用户来源ID"
;