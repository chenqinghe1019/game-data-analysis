SELECT
    row_number() OVER
    (
        ORDER BY
            t."日期排序",
            try_cast(t."新增日期" AS date) DESC,
            t.day_n,
            t."分层排序",
            t."关卡排序"
    ) AS "序号",

    t."新增日期",

    concat(
        'D',
        cast(t.day_n AS varchar)
    ) AS "新增第N天",

    t."首日付费分层",
    t."关卡ID",

    t."挑战人数",
    t."首次挑战通关人数",
    t."总通关人数",
    t."跳关人数",

    cast(
        round(
            t."首次挑战通关人数" * 1.0000
            / nullif(t."挑战人数", 0),
            4
        )
        AS decimal(18,4)
    ) AS "首次挑战通关率",

    cast(
        round(
            t."总通关人数" * 1.0000
            / nullif(t."挑战人数", 0),
            4
        )
        AS decimal(18,4)
    ) AS "人数通关率",

    cast(
        round(
            t."跳关人数" * 1.0000
            / nullif(t."挑战人数", 0),
            4
        )
        AS decimal(18,4)
    ) AS "人数跳关率",

    cast(
        round(
            t."跳关人数" * 1.0000
            / nullif(t."总通关人数", 0),
            4
        )
        AS decimal(18,4)
    ) AS "跳关人数占通关比",

    t."挑战次数",
    t."总通关次数",
    t."失败次数",
    t."跳关次数",
    t."中途退出次数",

    cast(
        round(
            t."总通关次数" * 1.0000
            / nullif(t."挑战次数", 0),
            4
        )
        AS decimal(18,4)
    ) AS "次数通关率",

    t."P0通关战力",
    t."P25通关战力",
    t."P50通关战力",
    t."P75通关战力",
    t."P100通关战力"

FROM
(
    SELECT
        CASE
            WHEN grouping(p."新增日期") = 1
                THEN concat(
                    '新增区间 ',
                    cast(
                        min(
                            min(
                                try_cast(
                                    p."新增日期" AS date
                                )
                            )
                        ) OVER ()
                        AS varchar
                    ),
                    '至',
                    cast(
                        max(
                            max(
                                try_cast(
                                    p."新增日期" AS date
                                )
                            )
                        ) OVER ()
                        AS varchar
                    )
                )
            ELSE p."新增日期"
        END AS "新增日期",

        CASE
            WHEN grouping(p."新增日期") = 1 THEN 0
            ELSE 1
        END AS "日期排序",

        p.day_n,

        CASE
            WHEN grouping(p.pay_level) = 1 THEN '汇总'
            ELSE p.pay_level
        END AS "首日付费分层",

        CASE
            WHEN grouping(p.pay_level) = 1 THEN 0
            ELSE p.pay_sort
        END AS "分层排序",

        cast(p.map_id AS varchar) AS "关卡ID",
        p.map_id AS "关卡排序",

        count(
            DISTINCT p."#account_id"
        ) AS "挑战人数",

        count(
            DISTINCT CASE
                WHEN p.is_first_pass = 1
                    THEN p."#account_id"
            END
        ) AS "首次挑战通关人数",

        count(
            DISTINCT CASE
                WHEN p.is_total_pass = 1
                    THEN p."#account_id"
            END
        ) AS "总通关人数",

        count(
            DISTINCT CASE
                WHEN p.is_skip = 1
                    THEN p."#account_id"
            END
        ) AS "跳关人数",

        sum(
            p.challenge_battle_count
        ) AS "挑战次数",

        sum(
            p.total_pass_battle_count
        ) AS "总通关次数",

        sum(p.fail_battle_count) AS "失败次数",
        sum(p.skip_battle_count) AS "跳关次数",
        sum(p.exit_battle_count) AS "中途退出次数",

        round(
            min(p.first_pass_power),
            2
        ) AS "P0通关战力",

        round(
            approx_percentile(
                p.first_pass_power,
                0.25
            ),
            2
        ) AS "P25通关战力",

        round(
            approx_percentile(
                p.first_pass_power,
                0.50
            ),
            2
        ) AS "P50通关战力",

        round(
            approx_percentile(
                p.first_pass_power,
                0.75
            ),
            2
        ) AS "P75通关战力",

        round(
            max(p.first_pass_power),
            2
        ) AS "P100通关战力"

    FROM
    (
        SELECT
            s."新增日期",
            s."#account_id",
            s.day_n,
            s.pay_level,
            s.pay_sort,
            s.map_id,

            min_by(
                s.pass_power,
                s.battle_time
            ) FILTER (
                WHERE s.pass_power IS NOT NULL
            ) AS first_pass_power,

            max(
                s.is_first_pass
            ) AS is_first_pass,

            max(
                s.is_total_pass
            ) AS is_total_pass,

            max(
                s.is_skip
            ) AS is_skip,

            count(*) AS challenge_battle_count,

            sum(
                s.is_total_pass
            ) AS total_pass_battle_count,

            sum(s.is_fail) AS fail_battle_count,
            sum(s.is_skip) AS skip_battle_count,
            sum(s.is_exit) AS exit_battle_count

        FROM
        (
            SELECT
                r."新增日期",
                r."#account_id",
                r.day_n,
                r.pay_level,
                r.pay_sort,
                r.map_id,
                r.battle_key,
                r.battle_time,

                CASE
                    WHEN r.has_result = 1
                     AND r.raw_normal_pass = 1
                     AND r.raw_skip = 0
                        THEN r.raw_pass_power
                    ELSE NULL
                END AS pass_power,

                CASE
                    WHEN r.challenge_rank = 1
                     AND r.has_result = 1
                     AND
                     (
                         r.raw_normal_pass = 1
                         OR r.raw_skip = 1
                     )
                        THEN 1
                    ELSE 0
                END AS is_first_pass,

                CASE
                    WHEN r.has_result = 1
                     AND
                     (
                         r.raw_normal_pass = 1
                         OR r.raw_skip = 1
                     )
                        THEN 1
                    ELSE 0
                END AS is_total_pass,

                CASE
                    WHEN r.has_result = 1
                     AND r.raw_skip = 1
                        THEN 1
                    ELSE 0
                END AS is_skip,

                CASE
                    WHEN r.has_result = 1
                     AND r.raw_fail = 1
                        THEN 1
                    ELSE 0
                END AS is_fail,

                CASE
                    WHEN r.has_start = 1
                     AND r.has_result = 0
                        THEN 1
                    ELSE 0
                END AS is_exit

            FROM
            (
                SELECT
                    r0.*,

                    row_number() OVER
                    (
                        PARTITION BY
                            r0."新增日期",
                            r0."#account_id",
                            r0.day_n,
                            r0.map_id
                        ORDER BY
                            r0.battle_time,
                            r0.battle_key
                    ) AS challenge_rank

                FROM
                (
                    SELECT
                        c."新增日期",
                        c."#account_id",

                        date_diff(
                            'day',
                            date(c."新增日期"),
                            date(e."$part_date")
                        ) + 1 AS day_n,

                        c.pay_level,
                        c.pay_sort,

                        cast(
                            try_cast(
                                e."map_id"
                                AS double
                            )
                            AS bigint
                        ) AS map_id,

                        coalesce(
                            nullif(
                                trim(
                                    cast(
                                        e."battle_uid"
                                        AS varchar
                                    )
                                ),
                                ''
                            ),
                            '__缺失UID__'
                        ) AS battle_key,

                        min(
                            e."#event_time"
                        ) AS battle_time,

                        max(
                            CASE
                                WHEN e."$part_event" = 'battle_star'
                                    THEN 1
                                ELSE 0
                            END
                        ) AS has_start,

                        max(
                            CASE
                                WHEN e."$part_event" = 'battle_result'
                                    THEN 1
                                ELSE 0
                            END
                        ) AS has_result,

                        max(
                            CASE
                                WHEN e."$part_event" = 'battle_result'
                                 AND try_cast(
                                        e."battle_result"
                                        AS double
                                     ) = 1
                                 AND
                                 (
                                     try_cast(
                                         e."duration"
                                         AS double
                                     ) IS NULL
                                     OR try_cast(
                                         e."duration"
                                         AS double
                                     ) <> 0
                                 )
                                    THEN 1
                                ELSE 0
                            END
                        ) AS raw_normal_pass,

                        max(
                            CASE
                                WHEN e."$part_event" = 'battle_result'
                                 AND
                                 (
                                     try_cast(
                                         e."battle_result"
                                         AS double
                                     ) = 2

                                     OR
                                     (
                                         try_cast(
                                             e."battle_result"
                                             AS double
                                         ) = 1
                                         AND try_cast(
                                             e."duration"
                                             AS double
                                         ) = 0
                                     )
                                 )
                                    THEN 1
                                ELSE 0
                            END
                        ) AS raw_skip,

                        max(
                            CASE
                                WHEN e."$part_event" = 'battle_result'
                                 AND try_cast(e."battle_result" AS double) = 0
                                    THEN 1
                                ELSE 0
                            END
                        ) AS raw_fail,

                        max(
                            CASE
                                WHEN e."$part_event" = 'battle_result'
                                 AND try_cast(
                                        e."battle_result"
                                        AS double
                                     ) = 1
                                 AND
                                 (
                                     try_cast(
                                         e."duration"
                                         AS double
                                     ) IS NULL
                                     OR try_cast(
                                         e."duration"
                                         AS double
                                     ) <> 0
                                 )
                                    THEN try_cast(
                                        e."power"
                                        AS double
                                    )
                                ELSE NULL
                            END
                        ) AS raw_pass_power

                    FROM
                    (
                        SELECT
                            u."新增日期",
                            u."#account_id",

                            CASE
                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) = 0
                                    THEN 'a_free'

                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) <= 6
                                    THEN 'b_(0,6]'

                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) <= 30
                                    THEN 'c_(6,30]'

                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) <= 100
                                    THEN 'd_(30,100]'

                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) <= 300
                                    THEN 'e_(100,300]'

                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) <= 500
                                    THEN 'f_(300,500]'

                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) <= 1000
                                    THEN 'g_(500,1000]'

                                ELSE 'h_(1000,+)'
                            END AS pay_level,

                            CASE
                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) = 0
                                    THEN 1

                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) <= 6
                                    THEN 2

                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) <= 30
                                    THEN 3

                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) <= 100
                                    THEN 4

                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) <= 300
                                    THEN 5

                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) <= 500
                                    THEN 6

                                WHEN coalesce(
                                        fp.first_day_pay,
                                        0
                                     ) <= 1000
                                    THEN 7

                                ELSE 8
                            END AS pay_sort

                        FROM
                        (
                            SELECT DISTINCT
                                user_raw."$part_date" AS "新增日期",
                                user_raw."#account_id"

                            FROM
                            (
                                SELECT DISTINCT
                                    cast(
                                        date(
                                            v."create_role_time"
                                        )
                                        AS varchar
                                    ) AS "$part_date",

                                    cast(
                                        v."#account_id"
                                        AS varchar
                                    ) AS "#account_id"

                                FROM ta.v_user_41 v

                                WHERE v."domain" = 'release'
                                  AND v."#account_id" IS NOT NULL
                                  AND v."create_role_time" IS NOT NULL
                            ) user_raw

                            WHERE user_raw.${PartDate:date1}
                        ) u

                        LEFT JOIN
                        (
                            SELECT
                                cast(
                                    pay_e."#account_id"
                                    AS varchar
                                ) AS "#account_id",

                                pay_e."$part_date",

                                sum(
                                    coalesce(
                                        try_cast(
                                            pay_e."payment"
                                            AS double
                                        ),
                                        0
                                    )
                                ) / 100.0 AS first_day_pay

                            FROM ta.v_event_41 pay_e

                            WHERE pay_e."$part_event" = 'pay_log'
                              AND pay_e.${PartDate:date1}
                              AND pay_e."domain" = 'release'
                              AND pay_e."#account_id" IS NOT NULL
                              AND coalesce(
                                    try_cast(
                                        pay_e."payment"
                                        AS double
                                    ),
                                    0
                                  ) > 0

                            GROUP BY
                                cast(
                                    pay_e."#account_id"
                                    AS varchar
                                ),
                                pay_e."$part_date"
                        ) fp
                            ON u."#account_id" = fp."#account_id"
                           AND u."新增日期" = fp."$part_date"
                    ) c

                    INNER JOIN ta.v_event_41 e
                        ON c."#account_id"
                         = cast(
                             e."#account_id"
                             AS varchar
                           )

                       AND date_diff(
                            'day',
                            date(c."新增日期"),
                            date(e."$part_date")
                           ) BETWEEN 0 AND 6

                    WHERE e."$part_event" IN
                          (
                              'battle_star',
                              'battle_result'
                          )

                      AND e."domain" = 'release'

                      AND e."#account_id" IS NOT NULL

                      AND try_cast(
                            e."battle_type"
                            AS double
                          ) ${Selector:selector1}

                      AND try_cast(
                            e."map_id"
                            AS double
                          ) IS NOT NULL

                      AND date(e."$part_date")
                          <= date_add(
                              'day',
                              -1,
                              current_date
                          )

                    GROUP BY
                        c."新增日期",
                        c."#account_id",

                        date_diff(
                            'day',
                            date(c."新增日期"),
                            date(e."$part_date")
                        ) + 1,

                        c.pay_level,
                        c.pay_sort,

                        cast(
                            try_cast(
                                e."map_id"
                                AS double
                            )
                            AS bigint
                        ),

                        coalesce(
                            nullif(
                                trim(
                                    cast(
                                        e."battle_uid"
                                        AS varchar
                                    )
                                ),
                                ''
                            ),
                            '__缺失UID__'
                        )
                ) r0

                WHERE r0.has_start = 1
                   OR r0.has_result = 1
            ) r
        ) s

        GROUP BY
            s."新增日期",
            s."#account_id",
            s.day_n,
            s.pay_level,
            s.pay_sort,
            s.map_id
    ) p

    GROUP BY GROUPING SETS
    (
        (
            p."新增日期",
            p.day_n,
            p.pay_level,
            p.pay_sort,
            p.map_id
        ),
        (
            p."新增日期",
            p.day_n,
            p.map_id
        ),
        (
            p.day_n,
            p.pay_level,
            p.pay_sort,
            p.map_id
        ),
        (
            p.day_n,
            p.map_id
        )
    )
) t

ORDER BY
    t."日期排序",
    try_cast(
        t."新增日期"
        AS date
    ) DESC,
    t.day_n,
    t."分层排序",
    t."关卡排序";