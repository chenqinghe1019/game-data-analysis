SELECT
    row_number() OVER
    (
        ORDER BY
            t."日期排序",
            try_cast(t."新增日期" AS date) DESC,
            t.day_n,
            t."分层排序",
            t."首日付费分层",
            t."持续付费排序",
            t."截至第N天是否持续付费",
            t."关卡ID"
    ) AS "序号",
    t."新增日期",
    t."累计天数",
    t."首日付费分层",
    t."截至第N天是否持续付费",
    t."关卡ID",
    t."挑战人数",
    t."通关人数",
    t."玩家通过占比",
    t."挑战次数",
    t."通关次数",
    t."挑战通过率_次数",
    t."上层通关人数",
    round(
        t."挑战人数" * 1.0000
        / nullif(t."上层通关人数", 0),
        4
    ) AS "上层通过到本层挑战转化率"
FROM
(
    SELECT
        q."新增日期",
        q."日期排序",
        q."累计天数",
        q.day_n,
        q."首日付费分层",
        q."分层排序",
        q."截至第N天是否持续付费",
        q."持续付费排序",
        q."关卡ID",
        q."挑战人数",
        q."通关人数",
        q."玩家通过占比",
        q."挑战次数",
        q."通关次数",
        q."挑战通过率_次数",
        lag(q."通关人数") OVER
        (
            PARTITION BY
                q."新增日期",
                q.day_n,
                q."首日付费分层",
                q."截至第N天是否持续付费"
            ORDER BY q."关卡ID"
        ) AS "上层通关人数"
    FROM
    (
        SELECT
            CASE
                WHEN grouping(p."新增日期") = 1
                    THEN '汇总'
                ELSE p."新增日期"
            END AS "新增日期",

            CASE
                WHEN grouping(p."新增日期") = 1 THEN 0
                ELSE 1
            END AS "日期排序",

            concat(
                'D',
                cast(p.day_n AS varchar),
                '累计'
            ) AS "累计天数",

            p.day_n,

            CASE
                WHEN grouping(p.pay_level) = 1
                    THEN '汇总'
                ELSE p.pay_level
            END AS "首日付费分层",

            CASE
                WHEN grouping(p.pay_level) = 1 THEN 0
                ELSE 1
            END AS "分层排序",

            p.continue_pay_group AS "截至第N天是否持续付费",
            p.continue_pay_sort AS "持续付费排序",
            e.map_id AS "关卡ID",

            count(
                DISTINCT p."#account_id"
            ) AS "挑战人数",

            count(
                DISTINCT CASE
                    WHEN e.battle_result = 1
                        THEN p."#account_id"
                END
            ) AS "通关人数",

            round(
                count(
                    DISTINCT CASE
                        WHEN e.battle_result = 1
                            THEN p."#account_id"
                    END
                ) * 1.0000
                / nullif(
                    count(DISTINCT p."#account_id"),
                    0
                ),
                4
            ) AS "玩家通过占比",

            count(1) AS "挑战次数",

            sum(
                CASE
                    WHEN e.battle_result = 1 THEN 1
                    ELSE 0
                END
            ) AS "通关次数",

            round(
                sum(
                    CASE
                        WHEN e.battle_result = 1 THEN 1
                        ELSE 0
                    END
                ) * 1.0000
                / nullif(count(1), 0),
                4
            ) AS "挑战通过率_次数"

        FROM
        (
            SELECT
                u."新增日期",
                u."#account_id",
                d.day_n,

                CASE
                    WHEN coalesce(fp.first_day_pay, 0) = 0
                        THEN 'a_free'
                    WHEN coalesce(fp.first_day_pay, 0) > 0
                     AND coalesce(fp.first_day_pay, 0) <= 6
                        THEN 'b_(0,6]'
                    WHEN coalesce(fp.first_day_pay, 0) > 6
                     AND coalesce(fp.first_day_pay, 0) <= 30
                        THEN 'c_(6,30]'
                    WHEN coalesce(fp.first_day_pay, 0) > 30
                     AND coalesce(fp.first_day_pay, 0) <= 100
                        THEN 'd_(30,100]'
                    WHEN coalesce(fp.first_day_pay, 0) > 100
                     AND coalesce(fp.first_day_pay, 0) <= 300
                        THEN 'e_(100,300]'
                    WHEN coalesce(fp.first_day_pay, 0) > 300
                     AND coalesce(fp.first_day_pay, 0) <= 500
                        THEN 'f_(300,500]'
                    WHEN coalesce(fp.first_day_pay, 0) > 500
                     AND coalesce(fp.first_day_pay, 0) <= 1000
                        THEN 'g_(500,1000]'
                    WHEN coalesce(fp.first_day_pay, 0) > 1000
                        THEN 'h_(1000,+)'
                END AS pay_level,

                CASE
                    WHEN d.day_n = 1
                        THEN 'a_D1不判定'
                    WHEN coalesce(
                        cardinality(
                            filter(
                                dp.pay_date_array,
                                x -> x BETWEEN
                                    date_add(
                                        'day',
                                        1,
                                        date(u."新增日期")
                                    )
                                    AND date_add(
                                        'day',
                                        d.day_n - 1,
                                        date(u."新增日期")
                                    )
                            )
                        ),
                        0
                    ) = d.day_n - 1
                        THEN 'b_截至第N天每天均付费'
                    ELSE 'a_截至第N天未连续每天付费'
                END AS continue_pay_group,

                CASE
                    WHEN d.day_n = 1 THEN 0
                    WHEN coalesce(
                        cardinality(
                            filter(
                                dp.pay_date_array,
                                x -> x BETWEEN
                                    date_add(
                                        'day',
                                        1,
                                        date(u."新增日期")
                                    )
                                    AND date_add(
                                        'day',
                                        d.day_n - 1,
                                        date(u."新增日期")
                                    )
                            )
                        ),
                        0
                    ) = d.day_n - 1
                        THEN 2
                    ELSE 1
                END AS continue_pay_sort

            FROM
            (
                SELECT
                    u0."$part_date" AS "新增日期",
                    u0."#account_id"
                FROM
                (
                    SELECT
                        cast(
                            date("create_role_time") AS varchar
                        ) AS "$part_date",
                        cast(
                            "#account_id" AS varchar
                        ) AS "#account_id"
                    FROM ta.v_user_41
                    WHERE "domain" = 'release'
                      AND "#account_id" IS NOT NULL
                      AND "create_role_time" IS NOT NULL
                ) AS u0
                WHERE ${PartDate:date1}
            ) AS u

            CROSS JOIN UNNEST(
                sequence(1, 7)
            ) AS d(day_n)

            CROSS JOIN
            (
                SELECT
                    max(date("$part_date")) AS observation_end_date
                FROM ta.v_event_41
                WHERE ${PartDate:date}
            ) AS observation_range

            LEFT JOIN
            (
                SELECT
                    cast(
                        "#account_id" AS varchar
                    ) AS "#account_id",
                    "$part_date",
                    sum(
                        coalesce(
                            try_cast("payment" AS double),
                            0
                        ) / 100.0000
                    ) AS first_day_pay
                FROM ta.v_event_41
                WHERE "$part_event" = 'pay_log'
                  AND ${PartDate:date1}
                  AND coalesce(
                        try_cast("pay_result" AS double),
                        1
                      ) = 1
                  AND coalesce(
                        try_cast("payment" AS double),
                        0
                      ) > 0
                  AND "#account_id" IS NOT NULL
                GROUP BY
                    cast(
                        "#account_id" AS varchar
                    ),
                    "$part_date"
            ) AS fp
                ON u."#account_id" = fp."#account_id"
               AND u."新增日期" = fp."$part_date"

            LEFT JOIN
            (
                SELECT
                    cast(
                        "#account_id" AS varchar
                    ) AS "#account_id",
                    array_distinct(
                        array_agg(
                            date("$part_date")
                        )
                    ) AS pay_date_array
                FROM ta.v_event_41
                WHERE "$part_event" = 'pay_log'
                  AND ${PartDate:date}
                  AND coalesce(
                        try_cast("pay_result" AS double),
                        1
                      ) = 1
                  AND coalesce(
                        try_cast("payment" AS double),
                        0
                      ) > 0
                  AND "#account_id" IS NOT NULL
                GROUP BY
                    cast(
                        "#account_id" AS varchar
                    )
            ) AS dp
                ON u."#account_id" = dp."#account_id"

            WHERE date_add(
                    'day',
                    d.day_n - 1,
                    date(u."新增日期")
                  ) <= observation_range.observation_end_date
        ) AS p

        JOIN
        (
            SELECT
                cast(
                    "#account_id" AS varchar
                ) AS "#account_id",
                "$part_date",

                cast(
                    try_cast("map_id" AS double) AS bigint
                ) AS map_id,

                CASE
                    WHEN try_cast(
                        "battle_result" AS double
                    ) IN (1, 2)
                        THEN 1
                    ELSE 0
                END AS battle_result

            FROM ta.v_event_41
            WHERE "$part_event" = 'battle_result'
              AND ${PartDate:date}
              AND try_cast(
                    "battle_type" AS double
                  ) = 1
              AND "#account_id" IS NOT NULL
              AND try_cast(
                    "map_id" AS double
                  ) IS NOT NULL
        ) AS e
            ON p."#account_id" = e."#account_id"
           AND date_diff(
                'day',
                date(p."新增日期"),
                date(e."$part_date")
               ) BETWEEN 0 AND p.day_n - 1

        GROUP BY GROUPING SETS
        (
            (
                p."新增日期",
                p.day_n,
                p.pay_level,
                p.continue_pay_group,
                p.continue_pay_sort,
                e.map_id
            ),
            (
                p."新增日期",
                p.day_n,
                p.continue_pay_group,
                p.continue_pay_sort,
                e.map_id
            ),
            (
                p.day_n,
                p.pay_level,
                p.continue_pay_group,
                p.continue_pay_sort,
                e.map_id
            ),
            (
                p.day_n,
                p.continue_pay_group,
                p.continue_pay_sort,
                e.map_id
            )
        )
    ) AS q
) AS t
ORDER BY
    t."日期排序",
    try_cast(t."新增日期" AS date) DESC,
    t.day_n,
    t."分层排序",
    t."首日付费分层",
    t."持续付费排序",
    t."截至第N天是否持续付费",
    t."关卡ID";