
SELECT
    t.cumulative_payment_R AS "累计付费分层",
    t.active_days AS "新增天数",

    COUNT(*) AS "玩家数",

    ROUND(
        AVG(t.cumulative_payment), 2
    ) AS "人均累计付费",

    ROUND(
        AVG(t.max_power), 2
    ) AS "均值最高战力"

FROM
(
    SELECT
        a."#account_id",
        a.active_days,
        a.max_power,
        a.cumulative_payment,

        CASE
            WHEN a.cumulative_payment <= 0
                THEN 'a_free'
            WHEN a.cumulative_payment <= 6
                THEN 'b_(0,6]'
            WHEN a.cumulative_payment <= 30
                THEN 'c_(6,30]'
            WHEN a.cumulative_payment <= 100
                THEN 'd_(30,100]'
            WHEN a.cumulative_payment <= 300
                THEN 'e_(100,300]'
            WHEN a.cumulative_payment <= 500
                THEN 'f_(300,500]'
            WHEN a.cumulative_payment <= 1000
                THEN 'g_(500,1000]'
            ELSE 'h_(1000,+)'
        END AS cumulative_payment_R

    FROM
    (
        SELECT
            d."#account_id",
            d.active_days,
            d.max_power,

            SUM(d.daily_payment) OVER (
                PARTITION BY d."#account_id"
                ORDER BY d.active_days
                ROWS BETWEEN UNBOUNDED PRECEDING
                         AND CURRENT ROW
            ) AS cumulative_payment

        FROM
        (
            SELECT
                u."#account_id",
                n.active_days,

                COALESCE(
                    SUM(
                        CASE
                            WHEN e."$part_event" = 'pay_log'
                            THEN COALESCE(
                                TRY_CAST(e.payment AS DOUBLE), 0
                            ) / 100.0
                            ELSE 0
                        END
                    ), 0
                ) AS daily_payment,

                MAX(
                    CASE
                        WHEN e."$part_event" IN (
                            'battle_start',
                            'battle_result'
                        )
                        AND TRY_CAST(
                            e.battle_type AS INTEGER
                        ) = 20
                        AND TRY_CAST(
                            e.map_id AS BIGINT
                        ) >= 10004

                        THEN TRY_CAST(
                            e.fighting_power AS DOUBLE
                        )
                    END
                ) AS max_power

            FROM
            (
                SELECT
                    "#account_id",
                    create_date,
                    ad_platform,
                    region_id

                FROM
                (
                    SELECT
                        "#account_id",

                        DATE(
                            FROM_UNIXTIME(
                                TRY_CAST(
                                    create_role_time AS DOUBLE
                                )
                            )
                        ) AS create_date,

                        COALESCE(
                            NULLIF(
                                TRIM(
                                    CAST(ad_platform AS VARCHAR)
                                ), ''
                            ),
                            '自然量'
                        ) AS ad_platform,

                        TRY_CAST(
                            region_id AS DOUBLE
                        ) AS region_id,

                        CAST(
                            DATE(
                                FROM_UNIXTIME(
                                    TRY_CAST(
                                        create_role_time AS DOUBLE
                                    )
                                )
                            ) AS VARCHAR
                        ) AS "$part_date"

                    FROM ta.v_user_44

                    WHERE domain = 'release'
                      AND "#account_id" IS NOT NULL
                      AND create_role_time IS NOT NULL
                ) u0

                WHERE ${PartDate:date1}

            ) u

            CROSS JOIN
            (
                SELECT active_days
                FROM UNNEST(
                    SEQUENCE(1, 7)
                ) AS x(active_days)
            ) n

            LEFT JOIN ta.v_event_44 e
                ON u."#account_id" = e."#account_id"

               AND DATE(e."$part_date") =
                   DATE_ADD(
                       'day',
                       n.active_days - 1,
                       u.create_date
                   )

               AND e.domain = 'release'

               AND e."$part_event" IN (
                   'pay_log',
                   'battle_start',
                   'battle_result'
               )

            WHERE
                u.ad_platform ${Text:text2}

                AND u.region_id ${Number:number8}

                AND DATE_ADD(
                    'day',
                    n.active_days - 1,
                    u.create_date
                ) <= CURRENT_DATE - INTERVAL '1' DAY

            GROUP BY
                u."#account_id",
                n.active_days

        ) d

    ) a

    WHERE a.active_days ${Number:number6}
      AND a.max_power IS NOT NULL

) t

GROUP BY
    t.cumulative_payment_R,
    t.active_days

ORDER BY
    t.active_days,
    t.cumulative_payment_R
