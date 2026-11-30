SELECT
    summary_data.*,

    round(
        summary_data."1-1战斗开始" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "1-1开始漏斗%",

    round(
        summary_data."1-1战斗结算" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "1-1结算漏斗%",

    round(
        summary_data."1-2战斗开始" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "1-2开始漏斗%",

    round(
        summary_data."1-2战斗结算" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "1-2结算漏斗%",

    round(
        summary_data."1-3战斗开始" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "1-3开始漏斗%",

    round(
        summary_data."1-3战斗结算" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "1-3结算漏斗%",

    round(
        summary_data."2-1战斗开始" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "2-1开始漏斗%",

    round(
        summary_data."2-1战斗结算" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "2-1结算漏斗%",

    round(
        summary_data."2-2战斗开始" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "2-2开始漏斗%",

    round(
        summary_data."2-2战斗结算" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "2-2结算漏斗%",

    round(
        summary_data."2-3战斗开始" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "2-3开始漏斗%",

    round(
        summary_data."2-3战斗结算" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "2-3结算漏斗%",

    round(
        summary_data."3-1战斗开始" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "3-1开始漏斗%",

    round(
        summary_data."3-1战斗结算" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "3-1结算漏斗%",

    round(
        summary_data."3-2战斗开始" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "3-2开始漏斗%",

    round(
        summary_data."3-2战斗结算" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "3-2结算漏斗%",

    round(
        summary_data."3-3战斗开始" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "3-3开始漏斗%",

    round(
        summary_data."3-3战斗结算" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "3-3结算漏斗%",

    /* =========================================================
       新人首充付费率
       分子：首充 product_id=42 前最后完成主线=1-3
       分母：首日1-3结算人数
       ========================================================= */
    round(
        summary_data."新人首充人数" * 1.0000
        / nullif(summary_data."1-3战斗结算", 0),
        4
    ) AS "新人首充付费率%",

    round(
        summary_data."首日付费" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "付费率%",

    round(
        summary_data."次留" * 1.0000
        / nullif(summary_data."新增", 0),
        4
    ) AS "次留%"

FROM
(
    SELECT
        date(result_data.openid_create_role) AS "新增时间",

        result_data."ad_platform" AS "媒体平台",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."登录次数" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "新增",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."1-1战斗开始" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "1-1战斗开始",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."1-1战斗结算" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "1-1战斗结算",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."1-2战斗开始" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "1-2战斗开始",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."1-2战斗结算" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "1-2战斗结算",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."1-3战斗开始" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "1-3战斗开始",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."1-3战斗结算" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "1-3战斗结算",

        /* =====================================================
           product_id=42首充
           首充之前最后一次主线结算必须为1-3
           弯月1-3 map_id = 10003
           ===================================================== */
        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."1-3战斗结算" > 0
                 AND result_data."首充前最后主线关卡" = 10003
                THEN result_data."nb_open_id"
            END
        ) AS "新人首充人数",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."2-1战斗开始" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "2-1战斗开始",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."2-1战斗结算" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "2-1战斗结算",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."2-2战斗开始" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "2-2战斗开始",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."2-2战斗结算" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "2-2战斗结算",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."2-3战斗开始" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "2-3战斗开始",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."2-3战斗结算" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "2-3战斗结算",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."3-1战斗开始" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "3-1战斗开始",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."3-1战斗结算" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "3-1战斗结算",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."3-2战斗开始" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "3-2战斗开始",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."3-2战斗结算" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "3-2战斗结算",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."3-3战斗开始" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "3-3战斗开始",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."3-3战斗结算" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "3-3战斗结算",

        count(
            DISTINCT CASE
                WHEN result_data.day = 0
                 AND result_data."付费次数" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "首日付费",

        count(
            DISTINCT CASE
                WHEN result_data.day = 1
                 AND result_data."登录次数" > 0
                THEN result_data."nb_open_id"
            END
        ) AS "次留"

    FROM
    (
        SELECT
            user_data."#account_id",
            user_data."nb_open_id",
            user_data."open_id",
            user_data.openid_create_role,
            user_data.active_channel,
            user_data."ad_platform",

            date_diff(
                'day',
                date(user_data.openid_create_role),
                date(event_data."$part_date")
            ) AS day,

            event_data."登录次数",

            event_data."1-1战斗开始",
            event_data."1-1战斗结算",

            event_data."1-2战斗开始",
            event_data."1-2战斗结算",

            event_data."1-3战斗开始",
            event_data."1-3战斗结算",

            first_charge_data."首充前最后主线关卡",

            event_data."2-1战斗开始",
            event_data."2-1战斗结算",

            event_data."2-2战斗开始",
            event_data."2-2战斗结算",

            event_data."2-3战斗开始",
            event_data."2-3战斗结算",

            event_data."3-1战斗开始",
            event_data."3-1战斗结算",

            event_data."3-2战斗开始",
            event_data."3-2战斗结算",

            event_data."3-3战斗开始",
            event_data."3-3战斗结算",

            event_data."付费次数",
            event_data."付费金额"

        FROM
        (
            /* =================================================
               用户数据

               nb_open_id首个创角日期作为新增日期
               ================================================= */
            SELECT
                u."#account_id",
                u."nb_open_id",
                u."open_id",

                date(
                    min(
                        from_unixtime(
                            u."create_role_time"
                        )
                    ) OVER
                    (
                        PARTITION BY u."nb_open_id"
                    )
                ) AS openid_create_role,

                FIRST_VALUE(
                    u."channel_id"
                ) OVER
                (
                    PARTITION BY u."nb_open_id"
                    ORDER BY from_unixtime(
                        u."create_role_time"
                    )
                ) AS active_channel,

                u."ad_platform"

            FROM ta.v_user_44 u

            WHERE
                u."domain" = 'release'
        ) user_data


        LEFT JOIN
        (
            /* =================================================
               每角色 × 每日行为聚合
               ================================================= */
            SELECT
                e."#account_id",
                e."$part_date",

                count(
                    DISTINCT CASE
                        WHEN e."$part_event" IN
                        (
                            'ta_app_start',
                            'ta_app_end',
                            'active_log',
                            'in_out_log'
                        )
                        THEN e."#event_time"
                    END
                ) AS "登录次数",


                /* ================= 1-1 ================= */
                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_start'
                         AND TRY_CAST(e."map_id" AS bigint) = 10001
                        THEN e."#event_time"
                    END
                ) AS "1-1战斗开始",

                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_result'
                         AND TRY_CAST(e."map_id" AS bigint) = 10001
                        THEN e."#event_time"
                    END
                ) AS "1-1战斗结算",


                /* ================= 1-2 ================= */
                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_start'
                         AND TRY_CAST(e."map_id" AS bigint) = 10002
                        THEN e."#event_time"
                    END
                ) AS "1-2战斗开始",

                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_result'
                         AND TRY_CAST(e."map_id" AS bigint) = 10002
                        THEN e."#event_time"
                    END
                ) AS "1-2战斗结算",


                /* ================= 1-3 ================= */
                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_start'
                         AND TRY_CAST(e."map_id" AS bigint) = 10003
                        THEN e."#event_time"
                    END
                ) AS "1-3战斗开始",

                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_result'
                         AND TRY_CAST(e."map_id" AS bigint) = 10003
                        THEN e."#event_time"
                    END
                ) AS "1-3战斗结算",


                /* ================= 2-1 ================= */
                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_start'
                         AND TRY_CAST(e."map_id" AS bigint) = 10004
                        THEN e."#event_time"
                    END
                ) AS "2-1战斗开始",

                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_result'
                         AND TRY_CAST(e."map_id" AS bigint) = 10004
                        THEN e."#event_time"
                    END
                ) AS "2-1战斗结算",


                /* ================= 2-2 ================= */
                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_start'
                         AND TRY_CAST(e."map_id" AS bigint) = 10005
                        THEN e."#event_time"
                    END
                ) AS "2-2战斗开始",

                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_result'
                         AND TRY_CAST(e."map_id" AS bigint) = 10005
                        THEN e."#event_time"
                    END
                ) AS "2-2战斗结算",


                /* ================= 2-3 ================= */
                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_start'
                         AND TRY_CAST(e."map_id" AS bigint) = 10006
                        THEN e."#event_time"
                    END
                ) AS "2-3战斗开始",

                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_result'
                         AND TRY_CAST(e."map_id" AS bigint) = 10006
                        THEN e."#event_time"
                    END
                ) AS "2-3战斗结算",


                /* ================= 3-1 ================= */
                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_start'
                         AND TRY_CAST(e."map_id" AS bigint) = 10007
                        THEN e."#event_time"
                    END
                ) AS "3-1战斗开始",

                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_result'
                         AND TRY_CAST(e."map_id" AS bigint) = 10007
                        THEN e."#event_time"
                    END
                ) AS "3-1战斗结算",


                /* ================= 3-2 ================= */
                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_start'
                         AND TRY_CAST(e."map_id" AS bigint) = 10008
                        THEN e."#event_time"
                    END
                ) AS "3-2战斗开始",

                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_result'
                         AND TRY_CAST(e."map_id" AS bigint) = 10008
                        THEN e."#event_time"
                    END
                ) AS "3-2战斗结算",


                /* ================= 3-3 ================= */
                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_start'
                         AND TRY_CAST(e."map_id" AS bigint) = 10009
                        THEN e."#event_time"
                    END
                ) AS "3-3战斗开始",

                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'battle_result'
                         AND TRY_CAST(e."map_id" AS bigint) = 10009
                        THEN e."#event_time"
                    END
                ) AS "3-3战斗结算",


                /* ================= 付费 ================= */
                count(
                    DISTINCT CASE
                        WHEN e."$part_event" = 'pay_log'
                         AND TRY_CAST(e."payment" AS double) > 0
                        THEN e."#event_time"
                    END
                ) AS "付费次数",

                sum(
                    CASE
                        WHEN e."$part_event" = 'pay_log'
                         AND TRY_CAST(e."payment" AS double) > 0
                        THEN TRY_CAST(
                            e."payment" AS double
                        ) / 100
                        ELSE 0
                    END
                ) AS "付费金额"

            FROM ta.v_event_44 e

            WHERE
                e."$part_event" IN
                (
                    'ta_app_start',
                    'ta_app_end',
                    'active_log',
                    'in_out_log',
                    'pay_log',
                    'battle_start',
                    'battle_result'
                )

                AND date(e."$part_date")${Time:time1}

                AND
                (
                    e."$part_event" NOT IN
                    (
                        'battle_start',
                        'battle_result'
                    )

                    OR TRY_CAST(
                        e."map_id" AS bigint
                    ) IN
                    (
                        10001,
                        10002,
                        10003,
                        10004,
                        10005,
                        10006,
                        10007,
                        10008,
                        10009
                    )
                )

            GROUP BY
                e."#account_id",
                e."$part_date"

        ) event_data

            ON user_data."#account_id"
             = event_data."#account_id"


        /* =====================================================
           新人首充判断

           1. 找当天第一次购买 product_id=42 的时间
           2. 找购买前最后一次 battle_result
           3. 如果最后一次主线结算 map_id=10003
              则认为在1-3后完成新人首充
           ===================================================== */
        LEFT JOIN
        (
            SELECT
                pay_data."#account_id",
                pay_data."$part_date",

                max_by(
                    TRY_CAST(
                        battle_data."map_id" AS bigint
                    ),
                    battle_data."#event_time"
                ) AS "首充前最后主线关卡"

            FROM
            (
                SELECT
                    p."#account_id",
                    p."$part_date",

                    min(
                        p."#event_time"
                    ) AS "新人首充购买时间"

                FROM ta.v_event_44 p

                WHERE
                    p."$part_event" = 'pay_log'

                    AND TRY_CAST(
                        p."product_id" AS bigint
                    ) = 42

                    AND TRY_CAST(
                        p."payment" AS double
                    ) > 0

                    AND date(
                        p."$part_date"
                    )${Time:time1}

                GROUP BY
                    p."#account_id",
                    p."$part_date"

            ) pay_data


            LEFT JOIN ta.v_event_44 battle_data

                ON pay_data."#account_id"
                 = battle_data."#account_id"

                AND pay_data."$part_date"
                 = battle_data."$part_date"

                AND battle_data."$part_event"
                    = 'battle_result'

                AND TRY_CAST(
                    battle_data."map_id" AS bigint
                ) IN
                (
                    10001,
                    10002,
                    10003,
                    10004,
                    10005,
                    10006,
                    10007,
                    10008,
                    10009
                )

                AND battle_data."#event_time"
                    < pay_data."新人首充购买时间"

            GROUP BY
                pay_data."#account_id",
                pay_data."$part_date"

        ) first_charge_data

            ON event_data."#account_id"
             = first_charge_data."#account_id"

            AND event_data."$part_date"
             = first_charge_data."$part_date"


        WHERE
            date(
                user_data.openid_create_role
            )${Time:time2}

            AND coalesce(user_data."ad_platform",'自然量')${Text:text3}

    ) result_data


    GROUP BY
        date(result_data.openid_create_role),
        result_data."ad_platform"

) summary_data


ORDER BY
    summary_data."新增时间" DESC,
    summary_data."媒体平台"
;