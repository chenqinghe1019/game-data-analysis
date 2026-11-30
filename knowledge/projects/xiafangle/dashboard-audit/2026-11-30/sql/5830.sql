SELECT
    row_number() OVER (
        ORDER BY
            q."活动体验天数" DESC,
            q."分层排序"
    ) AS "序号",

    q."活动体验天数",
    q."区服数",
    q."VIP层级（活动开始前）",
    q."活动活跃人数",

    new_stats."对应新增开始日期",
    new_stats."对应新增结束日期",

    coalesce(
        new_stats."对应区间新增人数",
        0
    ) AS "对应区间新增人数",

    coalesce(
        new_stats."对应区间新增玩家活动LTV贡献",
        0
    ) AS "对应区间新增玩家活动LTV贡献",

    q."活动参与人数",

    round(
        q."活动参与人数" * 1.0000
        / nullif(q."活动活跃人数", 0),
        4
    ) AS "活动参与率",

    q."活动付费人数",

    round(
        q."活动付费人数" * 1.0000
        / nullif(q."活动参与人数", 0),
        4
    ) AS "活动付费率",

    round(
        q."活动付费金额",
        2
    ) AS "活动付费金额",

    round(
        q."活动付费金额" * 1.0000
        / nullif(q."活动活跃人数", 0),
        2
    ) AS "活动ARPU",

    round(
        q."活动付费金额" * 1.0000
        / nullif(q."活动付费人数", 0),
        2
    ) AS "活动ARPPU"

FROM
(
    SELECT
        p."活动体验天数",

        CASE
            WHEN grouping(p."VIP层级") = 1
                THEN '汇总'
            ELSE p."VIP层级"
        END AS "VIP层级（活动开始前）",

        CASE
            WHEN grouping(p."VIP层级") = 1
                THEN 0
            ELSE p."分层排序"
        END AS "分层排序",

        count(
            DISTINCT p."region_id"
        ) AS "区服数",

        count(
            DISTINCT p."#account_id"
        ) AS "活动活跃人数",

        count(
            DISTINCT CASE
                WHEN p."是否参与活动" = 1
                    THEN p."#account_id"
            END
        ) AS "活动参与人数",

        count(
            DISTINCT CASE
                WHEN p."是否参与活动" = 1
                 AND p."活动付费金额" > 0
                    THEN p."#account_id"
            END
        ) AS "活动付费人数",

        sum(
            CASE
                WHEN p."是否参与活动" = 1
                    THEN p."活动付费金额"
                ELSE 0
            END
        ) AS "活动付费金额"

    FROM
    (
        SELECT
            y."#account_id",
            y."region_id",
            y."活动体验天数",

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
            END AS "VIP层级",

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
            END AS "分层排序",

            y."是否参与活动",
            y."活动付费金额"

        FROM
        (
            SELECT
                x."#account_id",
                x."region_id",
                x."活动体验天数",
                x."是否参与活动",
                x."活动付费金额",

                max(
                    try_cast(
                        vip_e."after"
                        AS bigint
                    )
                ) AS "活动开始前VIP等级"

            FROM
            (
                SELECT
                    active_user."#account_id",
                    active_user."region_id",
                    active_user."开服日期",
                    active_user."活动开始时间",
                    active_user."活动体验天数",

                    max(
                        CASE
                            WHEN e."$part_event" = 'mission_reward_log'
                                THEN 1
                            ELSE 0
                        END
                    ) AS "是否参与活动",

                    sum(
                        CASE
                            WHEN e."$part_event" = 'pay_log'
                             AND product_cfg."product_id" IS NOT NULL
                                THEN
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
                                ) / 100.0000

                            ELSE 0
                        END
                    ) AS "活动付费金额"

                FROM
                (
                    SELECT DISTINCT
                        t."#account_id",
                        t."region_id",
                        t."开服日期",

                        cast(
                            t."活动开始日期"
                            AS timestamp
                        ) AS "活动开始时间",

                        cast(
                            date_add(
                                'day',
                                1,
                                t."活动实际结束日期"
                            )
                            AS timestamp
                        ) AS "活动结束时间",

                        date_diff(
                            'day',
                            t."活动开始日期",
                            t."活动实际结束日期"
                        ) + 1 AS "活动体验天数"

                    FROM
                    (
                        SELECT
                            cast(
                                a."#account_id"
                                AS varchar
                            ) AS "#account_id",

                            try_cast(
                                u."region_id"
                                AS bigint
                            ) AS "region_id",

                            a."#event_time",

                            date(
                                u."server_open_time"
                            ) AS "开服日期",

                            date_add(
                                'day',
                                activity_param."活动开始天数" - 1,
                                date(
                                    u."server_open_time"
                                )
                            ) AS "活动开始日期",

                            least(
                                date_add(
                                    'day',
                                    activity_param."活动结束天数" - 1,
                                    date(
                                        u."server_open_time"
                                    )
                                ),
                                stats_period."统计结束日期"
                            ) AS "活动实际结束日期",

                            stats_period."统计开始日期",
                            stats_period."统计结束日期"

                        FROM
                        (
                            SELECT
                                "#account_id",
                                "#event_time"

                            FROM ta.v_event_41

                            WHERE ${PartDate:date2}

                              AND "domain" = 'release'

                              AND "$part_event" = 'in_out_log'

                              AND "#account_id" IS NOT NULL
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

                          AND u."server_open_time" IS NOT NULL

                          AND u."region_id" IS NOT NULL
                    ) t

                    WHERE t."活动开始日期"
                            >= t."统计开始日期"

                      AND t."活动开始日期"
                            <= t."统计结束日期"

                      AND date(
                            t."#event_time"
                          )
                          BETWEEN t."活动开始日期"
                              AND t."活动实际结束日期"
                ) active_user

                LEFT JOIN
                (
                    SELECT
                        cast(
                            e0."#account_id"
                            AS varchar
                        ) AS "#account_id",

                        e0."$part_event",
                        e0."#event_time",
                        e0."task_type",
                        e0."product_id",
                        e0."product_name",
                        e0."payment",
                        e0."token_payment"

                    FROM ta.v_event_41 e0

                    WHERE ${PartDate:date2}

                      AND e0."domain" = 'release'

                      AND e0."#account_id" IS NOT NULL

                      AND
                      (
                          (
                              e0."$part_event" = 'mission_reward_log'

                              AND try_cast(
                                  e0."task_type"
                                  AS bigint
                              )
                              ${Selector:selector}
                          )

                          OR

                          (
                              e0."$part_event" = 'pay_log'

                              AND
                              (
                                  coalesce(
                                      try_cast(
                                          e0."payment"
                                          AS double
                                      ),
                                      0
                                  ) > 0

                                  OR

                                  coalesce(
                                      try_cast(
                                          e0."token_payment"
                                          AS double
                                      ),
                                      0
                                  ) > 0
                              )
                          )
                      )
                ) e

                    ON e."#account_id"
                        = active_user."#account_id"

                   AND e."#event_time"
                        >= active_user."活动开始时间"

                   AND e."#event_time"
                        < active_user."活动结束时间"

                LEFT JOIN
                (
                    SELECT
                        try_cast(
                            "product_id"
                            AS bigint
                        ) AS "product_id",

                        cast(
                            "product_name"
                            AS varchar
                        ) AS "product_name"

                    FROM ta_ext.product_id_name_41

                    WHERE "product_id" IS NOT NULL

                      AND "product_name" IS NOT NULL

                      AND regexp_like(
                          coalesce(
                              cast(
                                  "product_type_two"
                                  AS varchar
                              ),
                              ''
                          ),
                          '${Selector:selector1}'
                      )

                    GROUP BY
                        1,
                        2
                ) product_cfg

                    ON e."$part_event" = 'pay_log'

                   AND try_cast(
                        e."product_id"
                        AS bigint
                       ) = product_cfg."product_id"

                   AND cast(
                        e."product_name"
                        AS varchar
                       ) = product_cfg."product_name"

                GROUP BY
                    1,
                    2,
                    3,
                    4,
                    5
            ) x

            LEFT JOIN ta.v_event_41 vip_e

                ON cast(
                    vip_e."#account_id"
                    AS varchar
                ) = x."#account_id"

               AND vip_e."$part_event" = 'vip_change_log'

               AND vip_e."domain" = 'release'

               AND vip_e."#event_time"
                    < x."活动开始时间"

               AND vip_e."$part_date"
                    BETWEEN cast(
                        x."开服日期"
                        AS varchar
                    )
                    AND cast(
                        date_add(
                            'day',
                            -1,
                            date(
                                x."活动开始时间"
                            )
                        )
                        AS varchar
                    )

            GROUP BY
                1,
                2,
                3,
                4,
                5
        ) y
    ) p

    GROUP BY GROUPING SETS
    (
        (
            p."活动体验天数",
            p."VIP层级",
            p."分层排序"
        ),
        (
            p."活动体验天数"
        )
    )
) q

LEFT JOIN
(
    SELECT
        cohort_pay."活动体验天数",

        CASE
            WHEN grouping(
                cohort_pay."VIP层级"
            ) = 1
                THEN '汇总'
            ELSE cohort_pay."VIP层级"
        END AS "VIP层级（活动开始前）",

        CASE
            WHEN grouping(
                cohort_pay."VIP层级"
            ) = 1
                THEN 0
            ELSE cohort_pay."分层排序"
        END AS "分层排序",

        min(
            cohort_pay."对应新增开始日期"
        ) AS "对应新增开始日期",

        max(
            cohort_pay."对应新增结束日期"
        ) AS "对应新增结束日期",

        count(
            DISTINCT cohort_pay."#account_id"
        ) AS "对应区间新增人数",

        round(
            coalesce(
                sum(
                    CASE
                        WHEN pay_event."#account_id" IS NOT NULL
                            THEN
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
                        ELSE 0
                    END
                ),
                0
            ) * 1.0000
            / nullif(
                count(
                    DISTINCT cohort_pay."#account_id"
                ),
                0
            ),
            2
        ) AS "对应区间新增玩家活动LTV贡献"

    FROM
    (
        SELECT
            vip_user."#account_id",
            vip_user."创角时间",
            vip_user."活动体验天数",
            vip_user."实际开始天数",
            vip_user."实际结束天数",
            vip_user."对应新增开始日期",
            vip_user."对应新增结束日期",

            CASE
                WHEN coalesce(
                    vip_user."活动开始前VIP等级",
                    0
                ) BETWEEN 0 AND 3
                    THEN 'a.V0-V3'

                WHEN coalesce(
                    vip_user."活动开始前VIP等级",
                    0
                ) BETWEEN 4 AND 6
                    THEN 'b.V4-V6'

                WHEN coalesce(
                    vip_user."活动开始前VIP等级",
                    0
                ) BETWEEN 7 AND 9
                    THEN 'c.V7-V9'

                ELSE 'd.V10+'
            END AS "VIP层级",

            CASE
                WHEN coalesce(
                    vip_user."活动开始前VIP等级",
                    0
                ) BETWEEN 0 AND 3
                    THEN 1

                WHEN coalesce(
                    vip_user."活动开始前VIP等级",
                    0
                ) BETWEEN 4 AND 6
                    THEN 2

                WHEN coalesce(
                    vip_user."活动开始前VIP等级",
                    0
                ) BETWEEN 7 AND 9
                    THEN 3

                ELSE 4
            END AS "分层排序"

        FROM
        (
            SELECT
                new_user."#account_id",
                new_user."创角时间",
                new_user."活动体验天数",
                new_user."实际开始天数",
                new_user."实际结束天数",
                new_user."对应新增开始日期",
                new_user."对应新增结束日期",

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
                        u."#account_id"
                        AS varchar
                    ) AS "#account_id",

                    try_cast(
                        u."create_role_time"
                        AS timestamp
                    ) AS "创角时间",

                    date(
                        u."server_open_time"
                    ) AS "开服日期",

                    cohort_period."活动体验天数",
                    cohort_period."实际开始天数",
                    cohort_period."实际结束天数",

                    cast(
                        date_add(
                            'day',
                            cohort_period."实际开始天数" - 1,
                            date(
                                u."server_open_time"
                            )
                        )
                        AS timestamp
                    ) AS "活动开始时间",

                    cohort_period."对应新增开始日期",
                    cohort_period."对应新增结束日期"

                FROM ta.v_user_41 u

                CROSS JOIN
                (
                    SELECT
                        exp_days."活动体验天数",

                        activity_param."活动开始天数"
                            AS "实际开始天数",

                        activity_param."活动开始天数"
                            + exp_days."活动体验天数"
                            - 1
                            AS "实际结束天数",

                        date_add(
                            'day',
                            1 - activity_param."活动开始天数",
                            stats_period."统计开始日期"
                        ) AS "对应新增开始日期",

                        date_add(
                            'day',
                            1
                            - (
                                activity_param."活动开始天数"
                                + exp_days."活动体验天数"
                                - 1
                              ),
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

                    CROSS JOIN UNNEST(
                        sequence(
                            cast(1 AS bigint),
                            activity_param."活动结束天数"
                            - activity_param."活动开始天数"
                            + 1
                        )
                    ) AS exp_days("活动体验天数")
                ) cohort_period

                WHERE u."domain" = 'release'

                  AND u."#account_id" IS NOT NULL

                  AND u."create_role_time" IS NOT NULL

                  AND u."server_open_time" IS NOT NULL

                  AND date(
                        try_cast(
                            u."create_role_time"
                            AS timestamp
                        )
                      )
                      BETWEEN cohort_period."对应新增开始日期"
                          AND cohort_period."对应新增结束日期"
            ) new_user

            LEFT JOIN ta.v_event_41 vip_e

                ON cast(
                    vip_e."#account_id"
                    AS varchar
                ) = new_user."#account_id"

               AND vip_e."$part_event" = 'vip_change_log'

               AND vip_e."domain" = 'release'

               AND vip_e."#event_time"
                    < new_user."活动开始时间"

               AND vip_e."$part_date"
                    BETWEEN cast(
                        new_user."开服日期"
                        AS varchar
                    )
                    AND cast(
                        date_add(
                            'day',
                            -1,
                            date(
                                new_user."活动开始时间"
                            )
                        )
                        AS varchar
                    )

            GROUP BY
                1,
                2,
                3,
                4,
                5,
                6,
                7
        ) vip_user
    ) cohort_pay

    LEFT JOIN
    (
        SELECT
            cast(
                e."#account_id"
                AS varchar
            ) AS "#account_id",

            e."#event_time",
            e."payment",
            e."token_payment"

        FROM ta.v_event_41 e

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
                ) AS "product_name"

            FROM ta_ext.product_id_name_41

            WHERE "product_id" IS NOT NULL
              AND "product_name" IS NOT NULL

              AND regexp_like(
                    coalesce(
                        cast(
                            "product_type_two"
                            AS varchar
                        ),
                        ''
                    ),
                    '${Selector:selector1}'
              )

            GROUP BY
                1,
                2
        ) product_cfg

            ON try_cast(
                e."product_id"
                AS bigint
               ) = product_cfg."product_id"

           AND cast(
                e."product_name"
                AS varchar
               ) = product_cfg."product_name"

        WHERE ${PartDate:date2}

          AND e."domain" = 'release'

          AND e."$part_event" = 'pay_log'

          AND e."#account_id" IS NOT NULL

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
            = cohort_pay."#account_id"

       AND pay_event."#event_time"
            >= cohort_pay."创角时间"

       AND
       (
           date_diff(
               'day',
               date(
                   cohort_pay."创角时间"
               ),
               date(
                   pay_event."#event_time"
               )
           ) + 1
       )
       BETWEEN cohort_pay."实际开始天数"
           AND cohort_pay."实际结束天数"

    GROUP BY GROUPING SETS
    (
        (
            cohort_pay."活动体验天数",
            cohort_pay."VIP层级",
            cohort_pay."分层排序"
        ),
        (
            cohort_pay."活动体验天数"
        )
    )
) new_stats

    ON q."活动体验天数"
        = new_stats."活动体验天数"

   AND q."VIP层级（活动开始前）"
        = new_stats."VIP层级（活动开始前）"

ORDER BY
    q."活动体验天数" DESC,
    q."分层排序";