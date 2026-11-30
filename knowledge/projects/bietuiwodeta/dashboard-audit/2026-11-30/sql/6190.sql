SELECT
    row_number() OVER (
        ORDER BY
            r."排序",
            r."礼包类型"
    ) AS "序号",

    r."礼包类型",

    r."D1",
    r."D2",
    r."D3",
    r."D4",
    r."D5",
    r."D6",
    r."D7",
    r."D8",
    r."D9",
    r."D10",
    r."D11",
    r."D12",
    r."D13",
    r."D14",
    r."D15",
    r."D16",
    r."D17",
    r."D18",
    r."D19",
    r."D20",
    r."D21",
    r."D22",
    r."D23",
    r."D24",
    r."D25",
    r."D26",
    r."D27",
    r."D28",
    r."D29",
    r."D30"

FROM
(
    SELECT
        CASE
            WHEN x."是否汇总" = 1
                THEN '汇总'
            ELSE x."product_type"
        END AS "礼包类型",

        CASE
            WHEN x."是否汇总" = 1
                THEN 0
            ELSE 1
        END AS "排序",

        round(
            max(
                CASE
                    WHEN x.days = 0
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D1",

        round(
            max(
                CASE
                    WHEN x.days = 1
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D2",

        round(
            max(
                CASE
                    WHEN x.days = 2
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D3",

        round(
            max(
                CASE
                    WHEN x.days = 3
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D4",

        round(
            max(
                CASE
                    WHEN x.days = 4
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D5",

        round(
            max(
                CASE
                    WHEN x.days = 5
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D6",

        round(
            max(
                CASE
                    WHEN x.days = 6
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D7",

        round(
            max(
                CASE
                    WHEN x.days = 7
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D8",

        round(
            max(
                CASE
                    WHEN x.days = 8
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D9",

        round(
            max(
                CASE
                    WHEN x.days = 9
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D10",

        round(
            max(
                CASE
                    WHEN x.days = 10
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D11",

        round(
            max(
                CASE
                    WHEN x.days = 11
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D12",

        round(
            max(
                CASE
                    WHEN x.days = 12
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D13",

        round(
            max(
                CASE
                    WHEN x.days = 13
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D14",

        round(
            max(
                CASE
                    WHEN x.days = 14
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D15",

        round(
            max(
                CASE
                    WHEN x.days = 15
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D16",

        round(
            max(
                CASE
                    WHEN x.days = 16
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D17",

        round(
            max(
                CASE
                    WHEN x.days = 17
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D18",

        round(
            max(
                CASE
                    WHEN x.days = 18
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D19",

        round(
            max(
                CASE
                    WHEN x.days = 19
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D20",

        round(
            max(
                CASE
                    WHEN x.days = 20
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D21",

        round(
            max(
                CASE
                    WHEN x.days = 21
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D22",

        round(
            max(
                CASE
                    WHEN x.days = 22
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D23",

        round(
            max(
                CASE
                    WHEN x.days = 23
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D24",

        round(
            max(
                CASE
                    WHEN x.days = 24
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D25",

        round(
            max(
                CASE
                    WHEN x.days = 25
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D26",

        round(
            max(
                CASE
                    WHEN x.days = 26
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D27",

        round(
            max(
                CASE
                    WHEN x.days = 27
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D28",

        round(
            max(
                CASE
                    WHEN x.days = 28
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D29",

        round(
            max(
                CASE
                    WHEN x.days = 29
                        THEN x."累计付费金额" * 1.0000
                             / nullif(x."新增人数", 0)
                END
            ),
            4
        ) AS "D30"

    FROM
    (
        SELECT
            g.*,

            max(
                CASE
                    WHEN g."是否汇总" = 1
                        THEN g."分组人数"
                END
            ) OVER (
                PARTITION BY g.days
            ) AS "新增人数"

        FROM
        (
            SELECT
                ud.days,

                grouping(
                    p."product_type"
                ) AS "是否汇总",

                p."product_type",

                count(
                    DISTINCT ud."#account_id"
                ) AS "分组人数",

                sum(
                    coalesce(
                        p."pay_amount",
                        0
                    )
                ) AS "累计付费金额"

            FROM
            (
                SELECT
                    c."#account_id",
                    c."create_date",
                    n.days,

                    date_add(
                        'day',
                        n.days,
                        c."create_date"
                    ) AS "target_date"

                FROM
                (
                    SELECT DISTINCT
                        cast(
                            u."#account_id"
                            AS varchar
                        ) AS "#account_id",

                        date(
                            u."create_role_time"
                        ) AS "create_date"

                    FROM
                    (
                        SELECT
                            "#account_id",
                            "create_role_time",

                            "$part_date"

                        FROM ta.v_event_51

                        WHERE "$part_event" = 'Register'
                          AND "domain" = 'release'
                          AND "#account_id" IS NOT NULL
                          AND "create_role_time" IS NOT NULL
                    ) u

                    WHERE u.${PartDate:date}
                ) c

                CROSS JOIN UNNEST(
                    sequence(0, 29)
                ) AS n(days)

                WHERE
                    (n.days + 1) ${Number:number6}

                  AND date_add(
                        'day',
                        n.days,
                        c."create_date"
                      ) <= current_date
            ) ud

            LEFT JOIN
            (
                SELECT
                    c."#account_id",
                    c."create_date",

                    date(
                        e."#event_time"
                    ) AS "event_date",

                    coalesce(nullif(trim(e."product_type"), ''), '未分类') AS "product_type",

                    sum(
                        coalesce(try_cast(e."payment" AS double), 0)
                    ) AS "pay_amount"

                FROM
                (
                    SELECT DISTINCT
                        cast(
                            u."#account_id"
                            AS varchar
                        ) AS "#account_id",

                        date(
                            u."create_role_time"
                        ) AS "create_date"

                    FROM
                    (
                        SELECT
                            "#account_id",
                            "create_role_time",

                            "$part_date"

                        FROM ta.v_event_51

                        WHERE "$part_event" = 'Register'
                          AND "domain" = 'release'
                          AND "#account_id" IS NOT NULL
                          AND "create_role_time" IS NOT NULL
                    ) u

                    WHERE u.${PartDate:date}
                ) c

                CROSS JOIN
                (
                    SELECT
                        max(day_num) AS "最大新增天数"

                    FROM UNNEST(
                        sequence(1, 30)
                    ) AS t(day_num)

                    WHERE day_num ${Number:number6}
                ) day_param

                INNER JOIN ta.v_event_51 e

                    ON cast(
                        e."#account_id"
                        AS varchar
                       ) = c."#account_id"

                   AND cast(
                        e."$part_date"
                        AS date
                       )
                       BETWEEN c."create_date"
                           AND least(
                               date_add(
                                   'day',
                                   day_param."最大新增天数" - 1,
                                   c."create_date"
                               ),
                               current_date
                           )

                   AND date(
                        e."#event_time"
                       )
                       BETWEEN c."create_date"
                           AND least(
                               date_add(
                                   'day',
                                   day_param."最大新增天数" - 1,
                                   c."create_date"
                               ),
                               current_date
                           )

                WHERE e."$part_event" = 'pay_log'
                  AND e."domain" = 'release'
                  AND e."payment_method" IN ('现金购买', '代金券购买')
                  AND e."#account_id" IS NOT NULL
                  AND e."$part_date" IS NOT NULL

                  AND coalesce(try_cast(e."payment" AS double), 0) > 0

                  AND
                  (
                      coalesce(
                          cast(
                              e."product_type"
                              AS varchar
                          ),
                          ''
                      ) <> '直充'

                      OR strpos(
                          coalesce(
                              cast(
                                  e."product_name"
                                  AS varchar
                              ),
                              ''
                          ),
                          '钻石'
                      ) > 0
                  )

                GROUP BY
                    1,
                    2,
                    3,
                    4
            ) p

                ON p."#account_id"
                    = ud."#account_id"

               AND p."create_date"
                    = ud."create_date"

               AND p."event_date"
                    BETWEEN ud."create_date"
                        AND ud."target_date"

            GROUP BY GROUPING SETS
            (
                (
                    ud.days,
                    p."product_type"
                ),
                (
                    ud.days
                )
            )
        ) g
    ) x

    WHERE
        x."是否汇总" = 1
        OR x."product_type" IS NOT NULL

    GROUP BY
        x."是否汇总",
        x."product_type"
) r

ORDER BY
    r."排序",
    r."礼包类型"