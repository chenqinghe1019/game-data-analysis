SELECT
    result_data."服务器ID",

    count(*) AS "近3日活跃玩家数",

    round(
        max(
            CASE
                WHEN result_data.power_rank = 1
                THEN result_data."战力"
            END
        ),
        2
    ) AS "战力TOP1",

    round(
        max(
            CASE
                WHEN result_data.power_rank = 2
                THEN result_data."战力"
            END
        ),
        2
    ) AS "战力TOP2",

    round(
        max(
            CASE
                WHEN result_data.power_rank = 3
                THEN result_data."战力"
            END
        ),
        2
    ) AS "战力TOP3",

    round(
        avg(result_data."战力"),
        2
    ) AS "平均战力",

    round(
        approx_percentile(
            result_data."战力",
            0.50
        ),
        2
    ) AS "战力P50",

    round(
        approx_percentile(
            result_data."战力",
            0.75
        ),
        2
    ) AS "战力P75",

    round(
        approx_percentile(
            result_data."战力",
            0.90
        ),
        2
    ) AS "战力P90",

    round(
        avg(
            result_data."生命周期累充"
        ),
        2
    ) AS "区服人均累充金额",

    round(
        sum(
            result_data."生命周期累充"
        ),
        2
    ) AS "近3日活跃玩家累计累充"


FROM
(
    SELECT
        player_data.*,

        row_number() OVER
        (
            PARTITION BY player_data."服务器ID"

            ORDER BY
                player_data."战力" DESC,
                player_data."#account_id"
        ) AS power_rank

    FROM
    (
        SELECT
            active_data."#account_id",

            user_data."服务器ID",

            coalesce(
                user_data."战力",
                0
            ) AS "战力",

            coalesce(
                pay_data."生命周期累充",
                0
            ) AS "生命周期累充"

        FROM
        (
            /* =================================================
               最近3个完整自然日活跃玩家

               今天不算：
               current_date - 3
               ~
               current_date - 1
               ================================================= */
            SELECT DISTINCT
                cast(
                    e."#account_id" AS varchar
                ) AS "#account_id"

            FROM ta.v_event_41 e

            WHERE
                e."$part_event" = 'in_out_log'

                AND e."domain" = 'release'

                AND e."#account_id" IS NOT NULL

                AND e."$part_date"
                    BETWEEN cast(
                        date_add(
                            'day',
                            -3,
                            current_date
                        ) AS varchar
                    )
                    AND cast(
                        date_add(
                            'day',
                            -1,
                            current_date
                        ) AS varchar
                    )

        ) active_data


        INNER JOIN
        (
            /* =================================================
               玩家当前所在区服 + 当前战力

               同角色如果用户表存在多行，
               按 latest_online_time 取最新状态
               ================================================= */
            SELECT
                cast(
                    u."#account_id" AS varchar
                ) AS "#account_id",

                max_by(
                    u."region_id",
                    u."latest_online_time"
                ) AS "服务器ID",

                max_by(
                    try_cast(
                        u."fighting_power" AS double
                    ),
                    u."latest_online_time"
                ) AS "战力"

            FROM ta.v_user_41 u

            WHERE
                u."domain" = 'release'

                AND u."#account_id" IS NOT NULL

                AND u."region_id" IS NOT NULL

            GROUP BY
                cast(
                    u."#account_id" AS varchar
                )

        ) user_data

            ON active_data."#account_id"
             = user_data."#account_id"


        LEFT JOIN
        (
            /* =================================================
               玩家生命周期累充

               payment：分 → 元

               下方了数据从2026年开始，
               $part_date >= 2026-01-01
               同时满足事件表分区要求
               ================================================= */
            SELECT
                cast(
                    p."#account_id" AS varchar
                ) AS "#account_id",

                sum(
                    try_cast(
                        p."payment" AS double
                    )
                ) / 100.0 AS "生命周期累充"

            FROM ta.v_event_41 p

            WHERE
                p."$part_event" = 'pay_log'

                AND p."domain" = 'release'

                AND p."$part_date" >= '2026-01-01'

                AND p."#account_id" IS NOT NULL

                AND try_cast(
                    p."payment" AS double
                ) > 0

            GROUP BY
                cast(
                    p."#account_id" AS varchar
                )

        ) pay_data

            ON active_data."#account_id"
             = pay_data."#account_id"

    ) player_data

) result_data


GROUP BY
    result_data."服务器ID"

ORDER BY
    result_data."服务器ID"
;