WITH days(day_num) AS
(
    VALUES
        (1), (2), (3), (4), (5), (6), (7),
        (8), (9), (10), (11), (12), (13), (14)
),

cohort_base AS
(
    SELECT DISTINCT
        "#account_id",
        "$part_date",
        try_cast("$part_date" AS date) AS create_date
    FROM
    (
        SELECT
            "#account_id",
            cast(date(from_unixtime (create_role_time)) AS varchar) AS "$part_date"
        FROM ta.v_user_44
        WHERE "domain" = 'release'
            AND create_role_time IS NOT NULL
    ) user_src
    WHERE ${PartDate:date}
),

first_day_login_events AS
(
    SELECT DISTINCT
        "#account_id",
        "$part_date"
    FROM ta.v_event_44
    WHERE "$part_event" = 'in_out_log'
        AND ${PartDate:date}
),

cohort_filtered AS
(
    SELECT
        c."#account_id",
        c."$part_date",
        c.create_date
    FROM cohort_base c
    INNER JOIN first_day_login_events l
        ON c."#account_id" = l."#account_id"
        AND c."$part_date" = l."$part_date"
),

pay_events AS
(
    SELECT
        "#account_id",
        "$part_date",
        try_cast(payment AS double) / 100.0 AS payment
    FROM ta.v_event_44
    WHERE "$part_event" = 'pay_log'
        AND ${PartDate:date}
),

first_day_pay AS
(
    SELECT
        c."#account_id",
        sum(COALESCE(p.payment, 0)) AS first_day_pay
    FROM cohort_filtered c
    LEFT JOIN pay_events p
        ON c."#account_id" = p."#account_id"
        AND c."$part_date" = p."$part_date"
    GROUP BY
        c."#account_id"
),

cohort_with_r AS
(
    SELECT
        c."#account_id",
        c."$part_date",
        c.create_date,
        COALESCE(p.first_day_pay, 0) AS first_day_pay,

        CASE
            WHEN COALESCE(p.first_day_pay, 0) = 0
                THEN 'a_free'
            WHEN COALESCE(p.first_day_pay, 0) <= 6
                THEN 'b_(0,6]'
            WHEN COALESCE(p.first_day_pay, 0) <= 30
                THEN 'c_(6,30]'
            WHEN COALESCE(p.first_day_pay, 0) <= 100
                THEN 'd_(30,100]'
            WHEN COALESCE(p.first_day_pay, 0) <= 300
                THEN 'e_(100,300]'
            WHEN COALESCE(p.first_day_pay, 0) <= 500
                THEN 'f_(300,500]'
            WHEN COALESCE(p.first_day_pay, 0) <= 1000
                THEN 'g_(500,1000]'
            ELSE 'h_(1000,+)'
        END AS R

    FROM cohort_filtered c
    LEFT JOIN first_day_pay p
        ON c."#account_id" = p."#account_id"
),

event_date_range AS
(
    SELECT
        min(create_date) AS min_create_date,

        date_add(
            'day',
            13,
            max(create_date)
        ) AS max_event_date

    FROM cohort_filtered
),

active_events AS
(
    SELECT DISTINCT
        "#account_id",
        "$part_date"
    FROM ta.v_event_44
    WHERE "$part_event" = 'in_out_log'

        AND "$part_date" >= cast(
            (
                SELECT min_create_date
                FROM event_date_range
            ) AS varchar
        )

        AND "$part_date" <= cast(
            (
                SELECT max_event_date
                FROM event_date_range
            ) AS varchar
        )
),

active_player_day AS
(
    SELECT
        c.create_date,
        c."$part_date",
        c."#account_id",
        c.R,

        date_diff(
            'day',
            c.create_date,
            try_cast(a."$part_date" AS date)
        ) + 1 AS day_num

    FROM cohort_with_r c
    INNER JOIN active_events a
        ON c."#account_id" = a."#account_id"

    WHERE date_diff(
            'day',
            c.create_date,
            try_cast(a."$part_date" AS date)
        ) + 1 BETWEEN 1 AND 14
),

battle_events AS
(
    SELECT
        "#account_id",
        "$part_date"
    FROM ta.v_event_44
    WHERE "$part_event" = 'battle_star'

        AND "$part_date" >= cast(
            (
                SELECT min_create_date
                FROM event_date_range
            ) AS varchar
        )

        AND "$part_date" <= cast(
            (
                SELECT max_event_date
                FROM event_date_range
            ) AS varchar
        )

        AND try_cast(battle_type AS bigint) = 8
),

battle_player_day AS
(
    SELECT
        c.create_date,
        c."$part_date",
        c."#account_id",
        c.R,

        date_diff(
            'day',
            c.create_date,
            try_cast(b."$part_date" AS date)
        ) + 1 AS day_num,

        count(*) AS battle_times

    FROM cohort_with_r c
    INNER JOIN battle_events b
        ON c."#account_id" = b."#account_id"

    WHERE date_diff(
            'day',
            c.create_date,
            try_cast(b."$part_date" AS date)
        ) + 1 BETWEEN 1 AND 14

    GROUP BY
        c.create_date,
        c."$part_date",
        c."#account_id",
        c.R,
        date_diff(
            'day',
            c.create_date,
            try_cast(b."$part_date" AS date)
        ) + 1
),

hide_events AS
(
    SELECT
        "#account_id",
        "$part_date",

        try_cast(
            "#duration" AS double
        ) / 60.0 AS online_minutes

    FROM ta.v_event_44
    WHERE "$part_event" = 'ta_mg_hide'

        AND "$part_date" >= cast(
            (
                SELECT min_create_date
                FROM event_date_range
            ) AS varchar
        )

        AND "$part_date" <= cast(
            (
                SELECT max_event_date
                FROM event_date_range
            ) AS varchar
        )

        AND COALESCE(
            try_cast("#duration" AS double),
            0
        ) <> 86400
),

hide_player_day AS
(
    SELECT
        c.create_date,
        c."$part_date",
        c."#account_id",
        c.R,

        date_diff(
            'day',
            c.create_date,
            try_cast(h."$part_date" AS date)
        ) + 1 AS day_num,

        sum(
            COALESCE(h.online_minutes, 0)
        ) AS online_minutes

    FROM cohort_with_r c
    INNER JOIN hide_events h
        ON c."#account_id" = h."#account_id"

    WHERE date_diff(
            'day',
            c.create_date,
            try_cast(h."$part_date" AS date)
        ) + 1 BETWEEN 1 AND 14

    GROUP BY
        c.create_date,
        c."$part_date",
        c."#account_id",
        c.R,
        date_diff(
            'day',
            c.create_date,
            try_cast(h."$part_date" AS date)
        ) + 1
),

cohort_player_day AS
(
    SELECT
        c.create_date,
        c."$part_date",
        c."#account_id",
        c.R,
        d.day_num
    FROM cohort_with_r c
    CROSS JOIN days d
)

SELECT
    "新增日期",
    "新增首日付费分层",
    "新增第N天",
    "新增玩家数",
    "当天活跃玩家数",
    "合作试练人均次数",
    "合作试练玩家最大次数",
    "合作试练玩家最小次数",
    "人均在线时长_分钟",
    "玩家最大在线时长_分钟",
    "玩家最小在线时长_分钟"
FROM
(
    SELECT
        CASE
            WHEN GROUPING(c.create_date) = 1
                THEN '日期汇总'
            ELSE cast(c.create_date AS varchar)
        END AS "新增日期",

        CASE
            WHEN GROUPING(c.create_date) = 1 THEN 0
            ELSE 1
        END AS "日期排序",

        CASE
            WHEN GROUPING(c.R) = 1 THEN '汇总'
            ELSE c.R
        END AS "新增首日付费分层",

        CASE
            WHEN GROUPING(c.R) = 1 THEN 0
            ELSE 1
        END AS "分层排序",

        c.day_num AS "新增第N天",

        count(
            DISTINCT c."#account_id"
        ) AS "新增玩家数",

        count(
            DISTINCT CASE
                WHEN a."#account_id" IS NOT NULL
                    THEN c."#account_id"
            END
        ) AS "当天活跃玩家数",

        CAST(
            round(
                sum(
                    CASE
                        WHEN a."#account_id" IS NOT NULL
                            THEN COALESCE(b.battle_times, 0)
                        ELSE 0
                    END
                ) * 1.0000
                / NULLIF(
                    count(
                        DISTINCT CASE
                            WHEN a."#account_id" IS NOT NULL
                                THEN c."#account_id"
                        END
                    ),
                    0
                ),
                2
            ) AS decimal(18, 2)
        ) AS "合作试练人均次数",

        CAST(
            round(
                max(
                    CASE
                        WHEN a."#account_id" IS NOT NULL
                            THEN COALESCE(b.battle_times, 0)
                    END
                ) * 1.0000,
                2
            ) AS decimal(18, 2)
        ) AS "合作试练玩家最大次数",

        CAST(
            round(
                min(
                    CASE
                        WHEN a."#account_id" IS NOT NULL
                            THEN COALESCE(b.battle_times, 0)
                    END
                ) * 1.0000,
                2
            ) AS decimal(18, 2)
        ) AS "合作试练玩家最小次数",

        CAST(
            round(
                sum(
                    CASE
                        WHEN a."#account_id" IS NOT NULL
                            THEN COALESCE(h.online_minutes, 0)
                        ELSE 0
                    END
                ) * 1.0000
                / NULLIF(
                    count(
                        DISTINCT CASE
                            WHEN a."#account_id" IS NOT NULL
                                THEN c."#account_id"
                        END
                    ),
                    0
                ),
                2
            ) AS decimal(18, 2)
        ) AS "人均在线时长_分钟",

        CAST(
            round(
                max(
                    CASE
                        WHEN a."#account_id" IS NOT NULL
                            THEN COALESCE(h.online_minutes, 0)
                    END
                ),
                2
            ) AS decimal(18, 2)
        ) AS "玩家最大在线时长_分钟",

        CAST(
            round(
                min(
                    CASE
                        WHEN a."#account_id" IS NOT NULL
                            THEN COALESCE(h.online_minutes, 0)
                    END
                ),
                2
            ) AS decimal(18, 2)
        ) AS "玩家最小在线时长_分钟"

    FROM cohort_player_day c

    LEFT JOIN active_player_day a
        ON c."$part_date" = a."$part_date"
        AND c."#account_id" = a."#account_id"
        AND c.R = a.R
        AND c.day_num = a.day_num

    LEFT JOIN battle_player_day b
        ON c."$part_date" = b."$part_date"
        AND c."#account_id" = b."#account_id"
        AND c.R = b.R
        AND c.day_num = b.day_num

    LEFT JOIN hide_player_day h
        ON c."$part_date" = h."$part_date"
        AND c."#account_id" = h."#account_id"
        AND c.R = h.R
        AND c.day_num = h.day_num

    GROUP BY GROUPING SETS
    (
        (
            c.create_date,
            c.R,
            c.day_num
        ),
        (
            c.create_date,
            c.day_num
        ),
        (
            c.R,
            c.day_num
        ),
        (
            c.day_num
        )
    )
)
ORDER BY
    "日期排序",
    try_cast("新增日期" AS date) DESC,
    "分层排序",
    "新增首日付费分层",
    "新增第N天"
;