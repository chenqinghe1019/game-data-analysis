SELECT
    date(openid_create_role) AS "新增时间",
    "ad_platform" AS "媒体平台",
    "广告主ID",
    "广告计划ID",
    "广告计划名称",
    "广告ID",
    "广告名称",
    "优化师",
    "推广活动ID",
    "推广活动名称",
    "广告创意ID",
    "广告创意名称",
    "巨量引擎视频素材ID",

    count(
        DISTINCT CASE
            WHEN day = 0
             AND "登录次数" > 0
            THEN "nb_open_id"
        END
    ) AS "新增",

    count(
        DISTINCT CASE
            WHEN day = 0
             AND "1-1战斗开始" > 0
            THEN "nb_open_id"
        END
    ) AS "1-1战斗开始",

    count(
        DISTINCT CASE
            WHEN day = 0
             AND "1-1战斗结算" > 0
            THEN "nb_open_id"
        END
    ) AS "1-1战斗结算",

    count(
        DISTINCT CASE
            WHEN day = 0
             AND "1-2战斗开始" > 0
            THEN "nb_open_id"
        END
    ) AS "1-2战斗开始",

    count(
        DISTINCT CASE
            WHEN day = 0
             AND "1-2战斗结算" > 0
            THEN "nb_open_id"
        END
    ) AS "1-2战斗结算",

    count(
        DISTINCT CASE
            WHEN day = 0
             AND "1-3战斗开始" > 0
            THEN "nb_open_id"
        END
    ) AS "1-3战斗开始",

    count(
        DISTINCT CASE
            WHEN day = 0
             AND "1-3战斗结算" > 0
            THEN "nb_open_id"
        END
    ) AS "1-3战斗结算",

    count(
        DISTINCT CASE
            WHEN day = 0
             AND "付费次数" > 0
            THEN "nb_open_id"
        END
    ) AS "首日付费",

    count(
        DISTINCT CASE
            WHEN day = 1
             AND "登录次数" > 0
            THEN "nb_open_id"
        END
    ) AS "次留",

    count(
        DISTINCT CASE
            WHEN day = 1
             AND "登录次数" > 0
             AND "是否首日付费" = 1
            THEN "nb_open_id"
        END
    ) AS "付费次留"

FROM
(
    SELECT
        t_1."#account_id",
        t_1."nb_open_id",
        t_1."open_id",
        t_1.openid_create_role,
        t_1.active_channel,
        t_1."ad_platform",
        t_1."广告主ID",
        t_1."广告计划ID",
        t_1."广告计划名称",
        t_1."广告ID",
        t_1."广告名称",
        t_1."优化师",
        t_1."推广活动ID",
        t_1."推广活动名称",
        t_1."广告创意ID",
        t_1."广告创意名称",
        t_1."巨量引擎视频素材ID",

        date_diff(
            'day',
            date(t_1.openid_create_role),
            date(t_2."$part_date")
        ) AS day,

        t_2."登录次数",
        t_2."1-1战斗开始",
        t_2."1-1战斗结算",
        t_2."1-2战斗开始",
        t_2."1-2战斗结算",
        t_2."1-3战斗开始",
        t_2."1-3战斗结算",
        t_2."付费次数",
        t_2."付费金额",

        max(
            CASE
                WHEN date_diff(
                    'day',
                    date(t_1.openid_create_role),
                    date(t_2."$part_date")
                ) = 0
                 AND coalesce(t_2."付费次数", 0) > 0
                THEN 1
                ELSE 0
            END
        ) OVER (
            PARTITION BY t_1."nb_open_id"
        ) AS "是否首日付费"

    FROM
    (
        SELECT
            "#account_id",
            "nb_open_id",
            "open_id",

            date(
                min("create_role_time") OVER (
                    PARTITION BY "nb_open_id"
                )
            ) AS openid_create_role,

            first_value("channel_id") OVER (
                PARTITION BY "nb_open_id"
                ORDER BY "create_role_time"
            ) AS active_channel,

            "ad_platform",

            "advertiser_id" AS "广告主ID",
            "campaign_id" AS "广告计划ID",
            "campaign_name" AS "广告计划名称",
            "creative_id" AS "广告创意ID",
            "creative_name" AS "广告创意名称",
            "ad_id" AS "广告ID",
            "mid3" AS "巨量引擎视频素材ID",
            "ad_name" AS "广告名称",
            CAST(NULL AS varchar) AS "优化师",
            "promotion_id" AS "推广活动ID",
            CAST(NULL AS varchar) AS "推广活动名称"

        FROM ta.v_user_51
        WHERE "domain" = 'release' AND create_role_time >= timestamp '2026-11-16 00:00:00'
    ) t_1

    LEFT JOIN
    (
        SELECT
            "#account_id",
            "$part_date",

            count(DISTINCT logintime) AS "登录次数",
            count(DISTINCT battle_star_time_101) AS "1-1战斗开始",
            count(DISTINCT battle_end_time_101) AS "1-1战斗结算",
            count(DISTINCT battle_star_time_102) AS "1-2战斗开始",
            count(DISTINCT battle_end_time_102) AS "1-2战斗结算",
            count(DISTINCT battle_star_time_103) AS "1-3战斗开始",
            count(DISTINCT battle_end_time_103) AS "1-3战斗结算",
            count(DISTINCT paytime) AS "付费次数",
            sum(payment) AS "付费金额"

        FROM
        (
            SELECT
                "#account_id",
                "$part_date",
                "#event_time",
                "$part_event",

                CASE
                    WHEN "$part_event" IN (
                        'ta_app_start',
                        'ta_app_end',
                        'active_log',
                        'in_out_log'
                    )
                    THEN "#event_time"
                END AS logintime,

                CASE
                    WHEN "$part_event" = 'battle_start'
                     AND "map_id" = 10001
                    THEN "#event_time"
                END AS battle_star_time_101,

                CASE
                    WHEN "$part_event" = 'battle_result'
                     AND "map_id" = 10001
                    THEN "#event_time"
                END AS battle_end_time_101,

                CASE
                    WHEN "$part_event" = 'battle_start'
                     AND "map_id" = 10002
                    THEN "#event_time"
                END AS battle_star_time_102,

                CASE
                    WHEN "$part_event" = 'battle_result'
                     AND "map_id" = 10002
                    THEN "#event_time"
                END AS battle_end_time_102,

                CASE
                    WHEN "$part_event" = 'battle_start'
                     AND "map_id" = 10003
                    THEN "#event_time"
                END AS battle_star_time_103,

                CASE
                    WHEN "$part_event" = 'battle_result'
                     AND "map_id" = 10003
                    THEN "#event_time"
                END AS battle_end_time_103,

                CASE
                    WHEN "$part_event" = 'pay_log' AND "payment_method" = '现金购买' AND "payment" > 0
                    THEN "#event_time"
                END AS paytime,

                CASE
                    WHEN "$part_event" = 'pay_log' AND "payment_method" = '现金购买' AND "payment" > 0
                     AND "payment" > 0
                    THEN "payment"
                END AS payment

            FROM ta.v_event_51

            WHERE "$part_event" IN (
                'ta_app_start',
                'ta_app_end',
                'active_log',
                'in_out_log',
                'pay_log',
                'battle_start',
                'battle_result'
            )
              AND "$part_date" >= '2026-11-16' AND domain = 'release' AND date("$part_date")${Time:time1}
              AND (
                    CASE
                        WHEN "$part_event" IN (
                            'battle_start',
                            'battle_result'
                        )
                        THEN "map_id" IN (10001, 10002, 10003)
                        ELSE TRUE
                    END
              )
        )

        GROUP BY
            "#account_id",
            "$part_date"
    ) t_2
        ON t_1."#account_id" = t_2."#account_id"

    WHERE date(t_1.openid_create_role)${Time:time2}
      AND t_1."ad_platform"${Text:text3}
)

WHERE "广告ID"${Text:text4}

GROUP BY
    date(openid_create_role),
    "ad_platform",
    "广告主ID",
    "广告计划ID",
    "广告计划名称",
    "广告ID",
    "广告名称",
    "优化师",
    "推广活动ID",
    "推广活动名称",
    "广告创意ID",
    "广告创意名称",
    "巨量引擎视频素材ID"

ORDER BY
    date(openid_create_role) DESC,
    "ad_platform",
    "广告主ID",
    "广告计划ID",
    "广告计划名称",
    "广告ID",
    "广告名称",
    "优化师",
    "推广活动ID",
    "推广活动名称",
    "广告创意ID",
    "广告创意名称",
    "巨量引擎视频素材ID"