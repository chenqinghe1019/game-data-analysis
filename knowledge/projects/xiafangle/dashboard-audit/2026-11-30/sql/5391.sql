SELECT
    row_number() OVER (
        ORDER BY
            q."分层排序",
            q."礼包类型",
            q."商品价格",
            q."礼包名"
    ) AS "序号",

    q."VIP层级（活动开始前）",
    q."礼包类型",
    q."礼包名",
    q."商品价格",
    q."活动活跃人数",

    new_stats."对应新增开始日期",
    new_stats."对应新增结束日期",
    new_stats."对应区间新增人数",

    round(
        coalesce(
            package_ltv."对应区间礼包付费金额",
            0
        ) * 1.0000
        / nullif(
            new_stats."对应区间新增人数",
            0
        ),
        4
    ) AS "对应区间礼包LTV贡献",

    q."付费人数",

    round(
        q."付费人数" * 1.0000
        / nullif(
            q."活动活跃人数",
            0
        ),
        4
    ) AS "活跃购买率",

    q."购买次数",

    round(
        q."购买次数" * 1.0000
        / nullif(
            q."付费人数",
            0
        ),
        2
    ) AS "人均购买次数",

    round(
        q."付费金额",
        2
    ) AS "付费金额",

    round(
        q."付费金额" * 1.0000
        / nullif(
            sum(
                q."付费金额"
            ) OVER (
                PARTITION BY
                    q."VIP层级（活动开始前）",
                    q."礼包类型"
            ),
            0
        ),
        4
    ) AS "付费金额占比（层内）",

    round(
        q."付费金额" * 1.0000
        / nullif(
            q."付费人数",
            0
        ),
        2
    ) AS "人均付费金额"

FROM
(
    SELECT
        CASE
            WHEN grouping(
                r."VIP层级（活动开始前）"
            ) = 1
                THEN '汇总'
            ELSE r."VIP层级（活动开始前）"
        END AS "VIP层级（活动开始前）",

        CASE
            WHEN grouping(
                r."VIP层级（活动开始前）"
            ) = 1
                THEN 0
            ELSE max(
                r."分层排序"
            )
        END AS "分层排序",

        r."礼包类型",
        r."礼包名",
        r."商品价格",

        CASE
            WHEN grouping(
                r."VIP层级（活动开始前）"
            ) = 1
                THEN max(
                    r."总活动活跃人数"
                )
            ELSE max(
                r."层内活动活跃人数"
            )
        END AS "活动活跃人数",

        count(
            DISTINCT r."#account_id"
        ) AS "付费人数",

        sum(
            r."购买次数"
        ) AS "购买次数",

        sum(
            r."付费金额"
        ) AS "付费金额"

    FROM
    (
        SELECT
            s."#account_id",
            s."VIP层级（活动开始前）",
            s."分层排序",
            s."层内活动活跃人数",
            s."总活动活跃人数",

            p."礼包类型",
            p."礼包名",
            p."商品价格",

            count(
                p."#event_time"
            ) AS "购买次数",

            sum(
                coalesce(
                    p."单笔付费金额",
                    0
                )
            ) AS "付费金额"

        FROM
        (
            SELECT
                z.*,

                count(*) OVER (
                    PARTITION BY
                        z."VIP层级（活动开始前）"
                ) AS "层内活动活跃人数",

                count(*) OVER () AS "总活动活跃人数"

            FROM
            (
                SELECT
                    y."#account_id",
                    y."活动开始时间",
                    y."活动结束时间",

                    CASE
                        WHEN coalesce(
                            y."活动开始前VIP等级",
                            0
                        ) BETWEEN 0 AND 3
                            THEN 'a.V0-V3'

                        WHEN coalesce(
                            y."活动开始前VIP等级",
                            0
                        ) BETWEEN 4 AND 6
                            THEN 'b.V4-V6'

                        WHEN coalesce(
                            y."活动开始前VIP等级",
                            0
                        ) BETWEEN 7 AND 9
                            THEN 'c.V7-V9'

                        ELSE 'd.V10+'
                    END AS "VIP层级（活动开始前）",

                    CASE
                        WHEN coalesce(
                            y."活动开始前VIP等级",
                            0
                        ) BETWEEN 0 AND 3
                            THEN 1

                        WHEN coalesce(
                            y."活动开始前VIP等级",
                            0
                        ) BETWEEN 4 AND 6
                            THEN 2

                        WHEN coalesce(
                            y."活动开始前VIP等级",
                            0
                        ) BETWEEN 7 AND 9
                            THEN 3

                        ELSE 4
                    END AS "分层排序"

                FROM
                (
                    SELECT
                        active_user."#account_id",
                        active_user."活动开始时间",
                        active_user."活动结束时间",

                        max(
                            try_cast(
                                vip_e."after"
                                AS bigint
                            )
                        ) AS "活动开始前VIP等级"

                    FROM
                    (
                        SELECT DISTINCT
                            cast(
                                a."#account_id"
                                AS varchar
                            ) AS "#account_id",

                            date(
                                u."server_open_time"
                            ) AS "开服日期",

                            cast(
                                date_add(
                                    'day',
                                    activity_param."活动开始天数" - 1,
                                    date(
                                        u."server_open_time"
                                    )
                                )
                                AS timestamp
                            ) AS "活动开始时间",

                            cast(
                                date_add(
                                    'day',
                                    activity_param."活动结束天数",
                                    date(
                                        u."server_open_time"
                                    )
                                )
                                AS timestamp
                            ) AS "活动结束时间"

                        FROM
                        (
                            SELECT
                                "#account_id",
                                "#event_time"

                            FROM ta.v_event_41

                            WHERE ${PartDate:date2}

                              AND "domain" = 'release'

                              AND "$part_event"
                                    = 'in_out_log'

                              AND "#account_id"
                                    IS NOT NULL
                        ) a

                        INNER JOIN ta.v_user_41 u

                            ON cast(
                                a."#account_id"
                                AS varchar
                            )
                            =
                            cast(
                                u."#account_id"
                                AS varchar
                            )

                        CROSS JOIN
                        (
                            SELECT
                                try_cast(
                                    regexp_extract(
                                        '${Selector:selector2}',
                                        '(?i)between *([0-9]+) *and *([0-9]+)',
                                        1
                                    )
                                    AS bigint
                                ) AS "活动开始天数",

                                try_cast(
                                    regexp_extract(
                                        '${Selector:selector2}',
                                        '(?i)between *([0-9]+) *and *([0-9]+)',
                                        2
                                    )
                                    AS bigint
                                ) AS "活动结束天数"
                        ) activity_param

                        CROSS JOIN
                        (
                            SELECT
                                min(
                                    cast(
                                        d."$part_date"
                                        AS date
                                    )
                                ) AS "统计开始日期",

                                max(
                                    cast(
                                        d."$part_date"
                                        AS date
                                    )
                                ) AS "统计结束日期"

                            FROM
                            (
                                SELECT
                                    "$part_date"

                                FROM ta.v_event_41

                                WHERE ${PartDate:date2}
                            ) d
                        ) stats_period

                        WHERE u."domain" = 'release'

                          AND u."server_open_time"
                                IS NOT NULL

                          AND date_add(
                                'day',
                                activity_param."活动开始天数" - 1,
                                date(
                                    u."server_open_time"
                                )
                              )
                              >= stats_period."统计开始日期"

                          AND date_add(
                                'day',
                                activity_param."活动结束天数" - 1,
                                date(
                                    u."server_open_time"
                                )
                              )
                              <= stats_period."统计结束日期"

                          AND
                          (
                              date_diff(
                                  'day',
                                  date(
                                      u."server_open_time"
                                  ),
                                  date(
                                      a."#event_time"
                                  )
                              ) + 1
                          )
                          ${Selector:selector2}
                    ) active_user

                    LEFT JOIN ta.v_event_41 vip_e

                        ON cast(
                            vip_e."#account_id"
                            AS varchar
                        ) = active_user."#account_id"

                       AND vip_e."$part_event"
                            = 'vip_change_log'

                       AND vip_e."domain"
                            = 'release'

                       AND vip_e."#event_time"
                            < active_user."活动开始时间"

                       AND vip_e."$part_date"
                            BETWEEN cast(
                                active_user."开服日期"
                                AS varchar
                            )
                            AND cast(
                                date_add(
                                    'day',
                                    -1,
                                    date(
                                        active_user."活动开始时间"
                                    )
                                )
                                AS varchar
                            )

                    GROUP BY
                        1,
                        2,
                        3
                ) y
            ) z
        ) s

        LEFT JOIN
        (
            SELECT
                cast(
                    e."#account_id"
                    AS varchar
                ) AS "#account_id",

                e."#event_time",

                product_cfg."product_type_two"
                    AS "礼包类型",

                product_cfg."product_name"
                    AS "礼包名",

                product_cfg."price"
                    AS "商品价格",

                (
                    coalesce(
                        try_cast(
                            e."payment"
                            AS double
                        ),
                        0
                    )
                    +
                    coalesce(
                        try_cast(
                            e."token_payment"
                            AS double
                        ),
                        0
                    )
                ) / 100.0000 AS "单笔付费金额"

            FROM
            (
                SELECT
                    "#account_id",
                    "#event_time",
                    "product_id",
                    "product_name",
                    "payment",
                    "token_payment"

                FROM ta.v_event_41

                WHERE ${PartDate:date2}

                  AND "domain"
                        = 'release'

                  AND "$part_event"
                        = 'pay_log'

                  AND "#account_id"
                        IS NOT NULL

                  AND
                  (
                      coalesce(
                          try_cast(
                              "payment"
                              AS double
                          ),
                          0
                      ) > 0

                      OR

                      coalesce(
                          try_cast(
                              "token_payment"
                              AS double
                          ),
                          0
                      ) > 0
                  )
            ) e

            INNER JOIN
            (
                SELECT
                    try_cast(
                        "product_id"
                        AS bigint
                    ) AS "product_id",

                    cast(
                        "product_name"
                        AS varchar
                    ) AS "product_name",

                    max(
                        cast(
                            "product_type_two"
                            AS varchar
                        )
                    ) AS "product_type_two",

                    max(
                        try_cast(
                            "price"
                            AS double
                        )
                    ) AS "price"

                FROM ta_ext.product_id_name_41

                WHERE "product_id"
                        IS NOT NULL

                  AND "product_name"
                        IS NOT NULL

                GROUP BY
                    1,
                    2

                HAVING regexp_like(
                    coalesce(
                        max(
                            cast(
                                "product_type_two"
                                AS varchar
                            )
                        ),
                        ''
                    ),
                    '${Selector:selector1}'
                )
            ) product_cfg

                ON try_cast(
                    e."product_id"
                    AS bigint
                ) = product_cfg."product_id"

               AND cast(
                    e."product_name"
                    AS varchar
                   ) = product_cfg."product_name"
        ) p

            ON p."#account_id"
                = s."#account_id"

           AND p."#event_time"
                >= s."活动开始时间"

           AND p."#event_time"
                < s."活动结束时间"

        GROUP BY
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8

        HAVING count(
            p."#event_time"
        ) > 0
    ) r

    GROUP BY GROUPING SETS
    (
        (
            r."VIP层级（活动开始前）",
            r."分层排序",
            r."礼包类型",
            r."礼包名",
            r."商品价格"
        ),

        (
            r."礼包类型",
            r."礼包名",
            r."商品价格"
        )
    )
) q

CROSS JOIN
(
    SELECT
        min(
            new_user."对应新增开始日期"
        ) AS "对应新增开始日期",

        max(
            new_user."对应新增结束日期"
        ) AS "对应新增结束日期",

        count(
            DISTINCT new_user."#account_id"
        ) AS "对应区间新增人数"

    FROM
    (
        SELECT DISTINCT
            cast(
                u."#account_id"
                AS varchar
            ) AS "#account_id",

            cohort_period."对应新增开始日期",
            cohort_period."对应新增结束日期"

        FROM ta.v_user_41 u

        CROSS JOIN
        (
            SELECT
                date_add(
                    'day',
                    1 - activity_param."活动开始天数",
                    stats_period."统计开始日期"
                ) AS "对应新增开始日期",

                date_add(
                    'day',
                    1 - activity_param."活动结束天数",
                    stats_period."统计结束日期"
                ) AS "对应新增结束日期"

            FROM
            (
                SELECT
                    min(
                        cast(
                            d."$part_date"
                            AS date
                        )
                    ) AS "统计开始日期",

                    max(
                        cast(
                            d."$part_date"
                            AS date
                        )
                    ) AS "统计结束日期"

                FROM
                (
                    SELECT
                        "$part_date"

                    FROM ta.v_event_41

                    WHERE ${PartDate:date2}
                ) d
            ) stats_period

            CROSS JOIN
            (
                SELECT
                    try_cast(
                        regexp_extract(
                            '${Selector:selector2}',
                            '(?i)between *([0-9]+) *and *([0-9]+)',
                            1
                        )
                        AS bigint
                    ) AS "活动开始天数",

                    try_cast(
                        regexp_extract(
                            '${Selector:selector2}',
                            '(?i)between *([0-9]+) *and *([0-9]+)',
                            2
                        )
                        AS bigint
                    ) AS "活动结束天数"
            ) activity_param
        ) cohort_period

        WHERE u."domain"
                = 'release'

          AND u."#account_id"
                IS NOT NULL

          AND u."create_role_time"
                IS NOT NULL

          AND date(
                try_cast(
                    u."create_role_time"
                    AS timestamp
                )
              )
              BETWEEN cohort_period."对应新增开始日期"
                  AND cohort_period."对应新增结束日期"
    ) new_user
) new_stats

LEFT JOIN
(
    SELECT
        product_cfg."product_type_two"
            AS "礼包类型",

        product_cfg."product_name"
            AS "礼包名",

        product_cfg."price"
            AS "商品价格",

        sum(
            (
                coalesce(
                    try_cast(
                        pay_event."payment"
                        AS double
                    ),
                    0
                )
                +
                coalesce(
                    try_cast(
                        pay_event."token_payment"
                        AS double
                    ),
                    0
                )
            ) / 100.0000
        ) AS "对应区间礼包付费金额"

    FROM
    (
        SELECT DISTINCT
            cast(
                u."#account_id"
                AS varchar
            ) AS "#account_id",

            try_cast(
                u."create_role_time"
                AS timestamp
            ) AS "创角时间"

        FROM ta.v_user_41 u

        CROSS JOIN
        (
            SELECT
                date_add(
                    'day',
                    1 - activity_param."活动开始天数",
                    stats_period."统计开始日期"
                ) AS "对应新增开始日期",

                date_add(
                    'day',
                    1 - activity_param."活动结束天数",
                    stats_period."统计结束日期"
                ) AS "对应新增结束日期"

            FROM
            (
                SELECT
                    min(
                        cast(
                            d."$part_date"
                            AS date
                        )
                    ) AS "统计开始日期",

                    max(
                        cast(
                            d."$part_date"
                            AS date
                        )
                    ) AS "统计结束日期"

                FROM
                (
                    SELECT
                        "$part_date"

                    FROM ta.v_event_41

                    WHERE ${PartDate:date2}
                ) d
            ) stats_period

            CROSS JOIN
            (
                SELECT
                    try_cast(
                        regexp_extract(
                            '${Selector:selector2}',
                            '(?i)between *([0-9]+) *and *([0-9]+)',
                            1
                        )
                        AS bigint
                    ) AS "活动开始天数",

                    try_cast(
                        regexp_extract(
                            '${Selector:selector2}',
                            '(?i)between *([0-9]+) *and *([0-9]+)',
                            2
                        )
                        AS bigint
                    ) AS "活动结束天数"
            ) activity_param
        ) cohort_period

        WHERE u."domain"
                = 'release'

          AND u."#account_id"
                IS NOT NULL

          AND u."create_role_time"
                IS NOT NULL

          AND date(
                try_cast(
                    u."create_role_time"
                    AS timestamp
                )
              )
              BETWEEN cohort_period."对应新增开始日期"
                  AND cohort_period."对应新增结束日期"
    ) new_user

    INNER JOIN
    (
        SELECT
            cast(
                e."#account_id"
                AS varchar
            ) AS "#account_id",

            e."#event_time",
            e."product_id",
            e."product_name",
            e."payment",
            e."token_payment"

        FROM ta.v_event_41 e

        WHERE ${PartDate:date2}

          AND e."domain"
                = 'release'

          AND e."$part_event"
                = 'pay_log'

          AND e."#account_id"
                IS NOT NULL

          AND
          (
              coalesce(
                  try_cast(
                      e."payment"
                      AS double
                  ),
                  0
              ) > 0

              OR

              coalesce(
                  try_cast(
                      e."token_payment"
                      AS double
                  ),
                  0
              ) > 0
          )
    ) pay_event

        ON pay_event."#account_id"
            = new_user."#account_id"

       AND pay_event."#event_time"
            >= new_user."创角时间"

       AND
       (
           date_diff(
               'day',
               date(
                   new_user."创角时间"
               ),
               date(
                   pay_event."#event_time"
               )
           ) + 1
       )
       ${Selector:selector2}

    INNER JOIN
    (
        SELECT
            try_cast(
                "product_id"
                AS bigint
            ) AS "product_id",

            cast(
                "product_name"
                AS varchar
            ) AS "product_name",

            max(
                cast(
                    "product_type_two"
                    AS varchar
                )
            ) AS "product_type_two",

            max(
                try_cast(
                    "price"
                    AS double
                )
            ) AS "price"

        FROM ta_ext.product_id_name_41

        WHERE "product_id"
                IS NOT NULL

          AND "product_name"
                IS NOT NULL

        GROUP BY
            1,
            2

        HAVING regexp_like(
            coalesce(
                max(
                    cast(
                        "product_type_two"
                        AS varchar
                    )
                ),
                ''
            ),
            '${Selector:selector1}'
        )
    ) product_cfg

        ON try_cast(
            pay_event."product_id"
            AS bigint
        ) = product_cfg."product_id"

       AND cast(
            pay_event."product_name"
            AS varchar
           ) = product_cfg."product_name"

    GROUP BY
        1,
        2,
        3
) package_ltv

    ON q."礼包类型"
        = package_ltv."礼包类型"

   AND q."礼包名"
        = package_ltv."礼包名"

   AND q."商品价格"
        = package_ltv."商品价格"

ORDER BY
    q."分层排序",
    q."礼包类型",
    q."商品价格",
    q."礼包名"