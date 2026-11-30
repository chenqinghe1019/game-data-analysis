SELECT 
    t_5."日期",
    t_5."行为渠道",
    ch."行为渠道名称",
    t_5.tag,
    t_5."渠道新增玩家数",
    t_5."DAU",

    round(
        t_5."内购流水",
        2
    ) "内购流水",

    round(
        coalesce(t_6.az_daily_payment, 0),
        2
    ) "微信安卓内购收入",

    coalesce(
        t_5."内购流水"
        / nullif(t_6.az_daily_payment, 0),
        0
    ) "占安卓内购",

    round(
        coalesce(t_6.daily_payment, 0),
        2
    ) "微信内购收入",

    coalesce(
        t_5."内购流水"
        / nullif(t_6.daily_payment, 0),
        0
    ) "占总内购"

FROM
(
    SELECT
        date(a.logindate) "日期",

        a.event_channel "行为渠道",

        CASE
            /* 微信小游戏来源，后续进入端包 */
            WHEN u.active_channel IN
            (
                SELECT DISTINCT
                    cast("channel_id" AS varchar)
                FROM ta_ext.channel_id_41
                WHERE "channel_type" = '微信小游戏'
            )
            THEN '转端用户'

            /* 原始来源本身就在端包 */
            ELSE '端包用户'
        END tag,

        /* 第一次进入当前实际行为渠道 */
        count_if(
            a.logindate = a.first_logindate_channel
        ) "渠道新增玩家数",

        /* 日期 × nb_open_id × 行为渠道 已提前压缩 */
        count(*) "DAU",

        /* 当天在当前实际行为渠道产生的全部内购 */
        sum(
            coalesce(p.payment, 0)
        ) "内购流水"

    FROM
    (
        /* =========================================================
           活跃数据

           粒度：
           日期 × nb_open_id × 实际行为渠道

           这里只扫描官方 Android / 官方 Apple 端包。

           first_logindate_channel：
           同一玩家第一次进入该实际行为渠道的日期
           ========================================================= */
        SELECT
            b.logindate,
            b."nb_open_id",
            b.event_channel,

            min(b.logindate) OVER
            (
                PARTITION BY
                    b."nb_open_id",
                    b.event_channel
            ) first_logindate_channel

        FROM
        (
            SELECT
                "$part_date" logindate,

                "nb_open_id",

                cast(
                    "channel_id" AS varchar
                ) event_channel

            FROM ta.v_event_41

            WHERE
                "$part_event" = 'in_out_log'

                AND "$part_date" >= '2025-10-16'

                AND "domain" = 'release'

                AND "nb_open_id" IS NOT NULL

                AND cast(
                    "channel_id" AS varchar
                ) IN
                (
                    SELECT DISTINCT
                        cast("channel_id" AS varchar)
                    FROM ta_ext.channel_id_41
                    WHERE
                        "channel_type" IN
                        (
                            '官方Android渠道',
                            '官方Apple渠道'
                        )
                )

            GROUP BY
                "$part_date",
                "nb_open_id",
                cast(
                    "channel_id" AS varchar
                )

        ) b

    ) a


    /* =============================================================
       玩家原始来源渠道

       同一个 nb_open_id：
       最早 create_role_time 对应的 channel_id
       = active_channel
       ============================================================= */
    INNER JOIN
    (
        SELECT
            "nb_open_id",

            min_by(
                cast(
                    "channel_id" AS varchar
                ),
                "create_role_time"
            ) active_channel

        FROM ta.v_user_41

        WHERE
            "domain" = 'release'

            AND "nb_open_id" IS NOT NULL

            AND "channel_id" IS NOT NULL

            AND "create_role_time" IS NOT NULL

        GROUP BY
            "nb_open_id"

    ) u

        ON a."nb_open_id" = u."nb_open_id"


    /* =============================================================
       玩家每日实际行为渠道付费

       只统计官方 Android / 官方 Apple 端包支付。

       下方了口径：
       不限制 change_reason
       不限制 pay_result
       payment > 0
       payment / 100 转元
       ============================================================= */
    LEFT JOIN
    (
        SELECT
            "$part_date" paydate,

            "nb_open_id",

            cast(
                "channel_id" AS varchar
            ) event_channel,

            sum(
                "payment"
            ) / 100.0 payment

        FROM ta.v_event_41

        WHERE
            "$part_event" = 'pay_log'

            AND "$part_date" >= '2025-10-16'

            AND "domain" = 'release'

            AND "nb_open_id" IS NOT NULL

            AND "payment" > 0

            AND cast(
                "channel_id" AS varchar
            ) IN
            (
                SELECT DISTINCT
                    cast("channel_id" AS varchar)
                FROM ta_ext.channel_id_41
                WHERE
                    "channel_type" IN
                    (
                        '官方Android渠道',
                        '官方Apple渠道'
                    )
            )

        GROUP BY
            "$part_date",
            "nb_open_id",
            cast(
                "channel_id" AS varchar
            )

    ) p

        ON a.logindate = p.paydate

        AND a."nb_open_id" = p."nb_open_id"

        AND a.event_channel = p.event_channel


    WHERE
        /* 微信小游戏来源 */
        u.active_channel IN
        (
            SELECT DISTINCT
                cast("channel_id" AS varchar)
            FROM ta_ext.channel_id_41
            WHERE
                "channel_type" = '微信小游戏'
        )

        OR

        /* 首次来源本身就是官方端包 */
        u.active_channel IN
        (
            SELECT DISTINCT
                cast("channel_id" AS varchar)
            FROM ta_ext.channel_id_41
            WHERE
                "channel_type" IN
                (
                    '官方Android渠道',
                    '官方Apple渠道'
                )
        )


    GROUP BY
        date(a.logindate),

        a.event_channel,

        CASE
            WHEN u.active_channel IN
            (
                SELECT DISTINCT
                    cast("channel_id" AS varchar)
                FROM ta_ext.channel_id_41
                WHERE
                    "channel_type" = '微信小游戏'
            )
            THEN '转端用户'

            ELSE '端包用户'
        END

) t_5


/* =================================================================
   微信体系整体收入

   动态渠道池：
   1. 微信小游戏
   2. 官方 Android 渠道
   3. 官方 Apple 渠道

   后续增加同 channel_type 的包时自动进入，无需修改 SQL。

   下方了支付口径：
   不限制 change_reason
   不限制 pay_result
   仅 payment > 0
   ================================================================= */
LEFT JOIN
(
    SELECT
        date("$part_date") paydate,

        /* 微信体系安卓内购 */
        sum(
            if(
                "system" <> 'ios',
                "payment",
                0
            )
        ) / 100.0 az_daily_payment,

        /* 微信体系全部内购 */
        sum(
            "payment"
        ) / 100.0 daily_payment

    FROM ta.v_event_41

    WHERE
        "$part_event" = 'pay_log'

        AND "$part_date" >= '2025-10-16'

        AND "domain" = 'release'

        AND "payment" > 0

        AND cast(
            "channel_id" AS varchar
        ) IN
        (
            SELECT DISTINCT
                cast("channel_id" AS varchar)
            FROM ta_ext.channel_id_41
            WHERE
                "channel_type" IN
                (
                    '微信小游戏',
                    '官方Android渠道',
                    '官方Apple渠道'
                )
        )

    GROUP BY
        date("$part_date")

) t_6

    ON t_5."日期" = t_6.paydate


/* =============================================================
   行为渠道名称

   先按 channel_id 压成唯一一行，避免维表重复导致结果膨胀
   ============================================================= */
LEFT JOIN
(
    SELECT
        cast(
            "channel_id" AS varchar
        ) "行为渠道",

        max(
            coalesce(
                nullif(
                    trim(cast("channel_name" AS varchar)),
                    ''
                ),
                '未获取'
            )
        ) "行为渠道名称"

    FROM ta_ext.channel_id_41

    WHERE
        "channel_type" IN
        (
            '官方Android渠道',
            '官方Apple渠道'
        )

    GROUP BY
        cast(
            "channel_id" AS varchar
        )

) ch

    ON t_5."行为渠道" = ch."行为渠道"


ORDER BY
    t_5."日期",
    t_5."行为渠道",
    t_5.tag
;