SELECT
    t.reg_date AS "新增时间",
    t.ad_platform AS "媒体平台",

    t."新增",
    t."1-1战斗开始",
    t."1-1战斗结算",
    t."1-2战斗开始",
    t."1-2战斗结算",
    t."1-3战斗开始",
    t."1-3战斗结算",
    t."1-3通关人数",

    t."新人特惠首充购买人数",

    coalesce(
        round(
            t."新人特惠首充购买人数" * 1.0000
            / nullif(t."1-3战斗结算", 0), 4
        ), 0
    ) AS "新人特惠首充购买率",

    t."首日付费",
    t."次留",

    coalesce(round(t."1-1战斗开始" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "1-1开始漏斗%",
    coalesce(round(t."1-1战斗结算" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "1-1结算漏斗%",

    coalesce(round(t."1-2战斗开始" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "1-2开始漏斗%",
    coalesce(round(t."1-2战斗结算" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "1-2结算漏斗%",

    coalesce(round(t."1-3战斗开始" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "1-3开始漏斗%",
    coalesce(round(t."1-3战斗结算" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "1-3结算漏斗%",

    coalesce(round(t."2-1战斗开始" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "2-1开始漏斗%",
    coalesce(round(t."2-1战斗结算" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "2-1结算漏斗%",

    coalesce(round(t."2-2战斗开始" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "2-2开始漏斗%",
    coalesce(round(t."2-2战斗结算" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "2-2结算漏斗%",

    coalesce(round(t."2-3战斗开始" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "2-3开始漏斗%",
    coalesce(round(t."2-3战斗结算" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "2-3结算漏斗%",

    coalesce(round(t."3-1战斗开始" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "3-1开始漏斗%",
    coalesce(round(t."3-1战斗结算" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "3-1结算漏斗%",

    coalesce(round(t."3-2战斗开始" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "3-2开始漏斗%",
    coalesce(round(t."3-2战斗结算" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "3-2结算漏斗%",

    coalesce(round(t."3-3战斗开始" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "3-3开始漏斗%",
    coalesce(round(t."3-3战斗结算" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "3-3结算漏斗%",

    coalesce(round(t."首日付费" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "付费率%",
    coalesce(round(t."次留" * 1.0000 / nullif(t."新增", 0), 4), 0) AS "次留%"

FROM (
    SELECT
        reg_date,

        CASE
            WHEN grouping(ad_platform) = 1
            THEN '汇总'
            ELSE ad_platform
        END AS ad_platform,

        grouping(ad_platform) AS is_total,

        count(DISTINCT CASE WHEN day = 0 AND "登录次数" > 0 THEN "nb_open_id" END) AS "新增",

        count(DISTINCT CASE WHEN day = 0 AND "1-1战斗开始" > 0 THEN "nb_open_id" END) AS "1-1战斗开始",
        count(DISTINCT CASE WHEN day = 0 AND "1-1战斗结算" > 0 THEN "nb_open_id" END) AS "1-1战斗结算",

        count(DISTINCT CASE WHEN day = 0 AND "1-2战斗开始" > 0 THEN "nb_open_id" END) AS "1-2战斗开始",
        count(DISTINCT CASE WHEN day = 0 AND "1-2战斗结算" > 0 THEN "nb_open_id" END) AS "1-2战斗结算",

        count(DISTINCT CASE WHEN day = 0 AND "1-3战斗开始" > 0 THEN "nb_open_id" END) AS "1-3战斗开始",
        count(DISTINCT CASE WHEN day = 0 AND "1-3战斗结算" > 0 THEN "nb_open_id" END) AS "1-3战斗结算",

        count(DISTINCT CASE WHEN day = 0 AND "1-3通关" > 0 THEN "nb_open_id" END) AS "1-3通关人数",

        count(
            DISTINCT CASE
                WHEN day = 0
                 AND "新人特惠6元购买时间" IS NOT NULL
                 AND date("新人特惠6元购买时间") = reg_date
                 AND "首充前最后主线结算关卡" = 3
                 AND coalesce("首充前是否进入2-1", 0) = 0
                THEN "nb_open_id"
            END
        ) AS "新人特惠首充购买人数",

        count(DISTINCT CASE WHEN day = 0 AND "付费次数" > 0 THEN "nb_open_id" END) AS "首日付费",
        count(DISTINCT CASE WHEN day = 1 AND "登录次数" > 0 THEN "nb_open_id" END) AS "次留",

        count(DISTINCT CASE WHEN day = 0 AND "2-1战斗开始" > 0 THEN "nb_open_id" END) AS "2-1战斗开始",
        count(DISTINCT CASE WHEN day = 0 AND "2-1战斗结算" > 0 THEN "nb_open_id" END) AS "2-1战斗结算",

        count(DISTINCT CASE WHEN day = 0 AND "2-2战斗开始" > 0 THEN "nb_open_id" END) AS "2-2战斗开始",
        count(DISTINCT CASE WHEN day = 0 AND "2-2战斗结算" > 0 THEN "nb_open_id" END) AS "2-2战斗结算",

        count(DISTINCT CASE WHEN day = 0 AND "2-3战斗开始" > 0 THEN "nb_open_id" END) AS "2-3战斗开始",
        count(DISTINCT CASE WHEN day = 0 AND "2-3战斗结算" > 0 THEN "nb_open_id" END) AS "2-3战斗结算",

        count(DISTINCT CASE WHEN day = 0 AND "3-1战斗开始" > 0 THEN "nb_open_id" END) AS "3-1战斗开始",
        count(DISTINCT CASE WHEN day = 0 AND "3-1战斗结算" > 0 THEN "nb_open_id" END) AS "3-1战斗结算",

        count(DISTINCT CASE WHEN day = 0 AND "3-2战斗开始" > 0 THEN "nb_open_id" END) AS "3-2战斗开始",
        count(DISTINCT CASE WHEN day = 0 AND "3-2战斗结算" > 0 THEN "nb_open_id" END) AS "3-2战斗结算",

        count(DISTINCT CASE WHEN day = 0 AND "3-3战斗开始" > 0 THEN "nb_open_id" END) AS "3-3战斗开始",
        count(DISTINCT CASE WHEN day = 0 AND "3-3战斗结算" > 0 THEN "nb_open_id" END) AS "3-3战斗结算"

    FROM (
        SELECT
            t_1."nb_open_id",
            t_1.openid_create_role,
            date(t_1.openid_create_role) AS reg_date,
            t_1.active_channel,
            t_1.ad_platform,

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
            t_2."1-3通关",

            t_2."2-1战斗开始",
            t_2."2-1战斗结算",
            t_2."2-2战斗开始",
            t_2."2-2战斗结算",
            t_2."2-3战斗开始",
            t_2."2-3战斗结算",

            t_2."3-1战斗开始",
            t_2."3-1战斗结算",
            t_2."3-2战斗开始",
            t_2."3-2战斗结算",
            t_2."3-3战斗开始",
            t_2."3-3战斗结算",

            t_2."付费次数",
            t_2."付费金额",

            t_3."新人特惠6元购买时间",
            t_3."首充前最后主线结算关卡",
            t_3."首充前是否进入2-1"

        FROM (
            -- 1. 全历史首次创角及首次媒体归属
            SELECT
                cast("nb_open_id" AS varchar) AS "nb_open_id",

                min("create_role_time") AS openid_create_role,

                min_by(
                    coalesce(
                        nullif(trim(cast("channel_id" AS varchar)), ''),
                        '2'
                    ),
                    "create_role_time"
                ) AS active_channel,

                min_by(
                    coalesce(
                        nullif(trim(cast("ad_platform" AS varchar)), ''),
                        '自然量'
                    ),
                    "create_role_time"
                ) AS ad_platform

            FROM ta.v_user_41

            WHERE "domain" = 'release'
              AND "nb_open_id" IS NOT NULL
              AND "create_role_time" IS NOT NULL

            GROUP BY 1
        ) t_1

        LEFT JOIN (
            -- 2. 玩家每日登录、战斗及付费行为
            SELECT
                cast("nb_open_id" AS varchar) AS "nb_open_id",
                "$part_date",

                count(
                    DISTINCT CASE
                        WHEN "$part_event" = 'in_out_log'
                        THEN "#event_time"
                    END
                ) AS "登录次数",

                count(DISTINCT CASE WHEN "$part_event" = 'battle_star' AND try_cast("map_id" AS bigint) = 1 THEN "#event_time" END) AS "1-1战斗开始",
                count(DISTINCT CASE WHEN "$part_event" = 'battle_result' AND try_cast("map_id" AS bigint) = 1 THEN "#event_time" END) AS "1-1战斗结算",

                count(DISTINCT CASE WHEN "$part_event" = 'battle_star' AND try_cast("map_id" AS bigint) = 2 THEN "#event_time" END) AS "1-2战斗开始",
                count(DISTINCT CASE WHEN "$part_event" = 'battle_result' AND try_cast("map_id" AS bigint) = 2 THEN "#event_time" END) AS "1-2战斗结算",

                count(DISTINCT CASE WHEN "$part_event" = 'battle_star' AND try_cast("map_id" AS bigint) = 3 THEN "#event_time" END) AS "1-3战斗开始",
                count(DISTINCT CASE WHEN "$part_event" = 'battle_result' AND try_cast("map_id" AS bigint) = 3 THEN "#event_time" END) AS "1-3战斗结算",

                count(
                    DISTINCT CASE
                        WHEN "$part_event" = 'battle_result'
                         AND try_cast("map_id" AS bigint) = 3
                         AND try_cast("result" AS bigint) IN (1, 2)
                        THEN "#event_time"
                    END
                ) AS "1-3通关",

                count(DISTINCT CASE WHEN "$part_event" = 'battle_star' AND try_cast("map_id" AS bigint) = 4 THEN "#event_time" END) AS "2-1战斗开始",
                count(DISTINCT CASE WHEN "$part_event" = 'battle_result' AND try_cast("map_id" AS bigint) = 4 THEN "#event_time" END) AS "2-1战斗结算",

                count(DISTINCT CASE WHEN "$part_event" = 'battle_star' AND try_cast("map_id" AS bigint) = 5 THEN "#event_time" END) AS "2-2战斗开始",
                count(DISTINCT CASE WHEN "$part_event" = 'battle_result' AND try_cast("map_id" AS bigint) = 5 THEN "#event_time" END) AS "2-2战斗结算",

                count(DISTINCT CASE WHEN "$part_event" = 'battle_star' AND try_cast("map_id" AS bigint) = 6 THEN "#event_time" END) AS "2-3战斗开始",
                count(DISTINCT CASE WHEN "$part_event" = 'battle_result' AND try_cast("map_id" AS bigint) = 6 THEN "#event_time" END) AS "2-3战斗结算",

                count(DISTINCT CASE WHEN "$part_event" = 'battle_star' AND try_cast("map_id" AS bigint) = 7 THEN "#event_time" END) AS "3-1战斗开始",
                count(DISTINCT CASE WHEN "$part_event" = 'battle_result' AND try_cast("map_id" AS bigint) = 7 THEN "#event_time" END) AS "3-1战斗结算",

                count(DISTINCT CASE WHEN "$part_event" = 'battle_star' AND try_cast("map_id" AS bigint) = 8 THEN "#event_time" END) AS "3-2战斗开始",
                count(DISTINCT CASE WHEN "$part_event" = 'battle_result' AND try_cast("map_id" AS bigint) = 8 THEN "#event_time" END) AS "3-2战斗结算",

                count(DISTINCT CASE WHEN "$part_event" = 'battle_star' AND try_cast("map_id" AS bigint) = 9 THEN "#event_time" END) AS "3-3战斗开始",
                count(DISTINCT CASE WHEN "$part_event" = 'battle_result' AND try_cast("map_id" AS bigint) = 9 THEN "#event_time" END) AS "3-3战斗结算",

                count(
                    DISTINCT CASE
                        WHEN "$part_event" = 'pay_log'
                         AND coalesce(try_cast("payment" AS double), 0) > 0
                         AND coalesce(try_cast("pay_result" AS double), 1) = 1
                        THEN "#event_time"
                    END
                ) AS "付费次数",

                sum(
                    CASE
                        WHEN "$part_event" = 'pay_log'
                         AND coalesce(try_cast("payment" AS double), 0) > 0
                         AND coalesce(try_cast("pay_result" AS double), 1) = 1
                        THEN try_cast("payment" AS double) / 100.0000
                        ELSE 0
                    END
                ) AS "付费金额"

            FROM ta.v_event_41

            WHERE "$part_event" IN (
                    'in_out_log',
                    'pay_log',
                    'battle_star',
                    'battle_result'
                  )

              AND "domain" = 'release'
              AND "nb_open_id" IS NOT NULL
              AND date("$part_date") ${Time:time1}

              AND (
                    "$part_event" NOT IN (
                        'battle_star',
                        'battle_result'
                    )

                    OR (
                        try_cast("battle_type" AS double) = 1
                        AND try_cast("map_id" AS bigint) BETWEEN 1 AND 9
                    )
                  )

            GROUP BY 1, 2
        ) t_2

            ON t_1."nb_open_id" = t_2."nb_open_id"

        LEFT JOIN (
            -- 3. 新人特惠购买前的关卡进度
            SELECT
                p."nb_open_id",
                p."新人特惠6元购买时间",

                max_by(
                    try_cast(b."map_id" AS bigint),
                    b."#event_time"
                ) FILTER (
                    WHERE b."$part_event" = 'battle_result'
                ) AS "首充前最后主线结算关卡",

                max(
                    CASE
                        WHEN b."$part_event" IN (
                            'battle_star',
                            'battle_result'
                        )
                         AND try_cast(b."map_id" AS bigint) = 4
                        THEN 1
                        ELSE 0
                    END
                ) AS "首充前是否进入2-1"

            FROM (
                -- 4. 新人特惠6元首次购买时间
                SELECT
                    cast("nb_open_id" AS varchar) AS "nb_open_id",

                    min(
                        "#event_time"
                    ) AS "新人特惠6元购买时间"

                FROM ta.v_event_41

                WHERE "$part_event" = 'pay_log'
                  AND "domain" = 'release'
                  AND "nb_open_id" IS NOT NULL
                  AND date("$part_date") ${Time:time1}

                  AND cast("product_type" AS varchar) = '新人特惠'
                  AND try_cast("product_id" AS bigint) = 1
                  AND coalesce(try_cast("payment" AS double), 0) > 0

                GROUP BY 1
            ) p

            LEFT JOIN ta.v_event_41 b

                ON cast(b."nb_open_id" AS varchar) = p."nb_open_id"

               AND b."$part_event" IN (
                    'battle_star',
                    'battle_result'
               )

               AND b."domain" = 'release'
               AND b."nb_open_id" IS NOT NULL
               AND date(b."$part_date") ${Time:time1}

               AND b."#event_time" < p."新人特惠6元购买时间"

               AND try_cast(b."battle_type" AS double) = 1
               AND try_cast(b."map_id" AS bigint) IN (3, 4)

            GROUP BY 1, 2
        ) t_3

            ON t_1."nb_open_id" = t_3."nb_open_id"

        WHERE date(t_1.openid_create_role) ${Time:time2}

          AND cast(t_1.ad_platform AS varchar) ${Text:text3}

    ) base

    -- 5. 每日媒体明细及每日媒体汇总
    GROUP BY GROUPING SETS (
        (reg_date, ad_platform),
        (reg_date)
    )
) t

ORDER BY
    t.reg_date DESC,
    t.is_total DESC,
    t.ad_platform