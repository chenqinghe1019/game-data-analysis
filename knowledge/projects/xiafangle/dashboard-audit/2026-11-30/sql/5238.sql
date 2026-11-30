SELECT
    row_number() OVER
    (
        ORDER BY
            t."对比组排序",
            t.day_n,
            t."分层排序",
            t."关卡排序"
    ) AS "序号",

    t."新增区间",

    concat(
        'D',
        cast(t.day_n AS varchar)
    ) AS "新增第N天",

    t."首日付费分层",
    t."关卡ID",

    t."挑战人数",
    t."挑战人数" AS "到达人数",

    sum(t."当天总关卡人数拆分") OVER
    (
        PARTITION BY
            t."新增区间",
            t.day_n,
            t."首日付费分层"
    ) AS "当天总关卡人数",

    round(
        t."挑战人数" * 1.0000
        / nullif(
            sum(t."当天总关卡人数拆分") OVER
            (
                PARTITION BY
                    t."新增区间",
                    t.day_n,
                    t."首日付费分层"
            ),
            0
        ),
        4
    ) AS "到达率",

    t."结算人数",
    t."正常通关人数",
    t."跳关人数",
    t."总通关人数",

    round(
        t."结算人数" * 1.0000
        / nullif(t."挑战人数", 0),
        4
    ) AS "人数结算率",

    round(
        t."正常通关人数" * 1.0000
        / nullif(t."挑战人数", 0),
        4
    ) AS "人数正常通关率",

    round(
        t."跳关人数" * 1.0000
        / nullif(t."挑战人数", 0),
        4
    ) AS "人数跳关率",

    round(
        t."总通关人数" * 1.0000
        / nullif(t."挑战人数", 0),
        4
    ) AS "人数总通关率",

    round(
        t."跳关人数" * 1.0000
        / nullif(t."总通关人数", 0),
        4
    ) AS "人数通关中跳关占比",

    t."挑战次数",
    t."结算次数",
    t."正常通关次数",
    t."跳关次数",
    t."总通关次数",

    round(
        t."结算次数" * 1.0000
        / nullif(t."挑战次数", 0),
        4
    ) AS "次数结算率",

    round(
        t."正常通关次数" * 1.0000
        / nullif(t."挑战次数", 0),
        4
    ) AS "次数正常通关率",

    round(
        t."跳关次数" * 1.0000
        / nullif(t."挑战次数", 0),
        4
    ) AS "次数跳关率",

    round(
        t."总通关次数" * 1.0000
        / nullif(t."挑战次数", 0),
        4
    ) AS "次数总通关率",

    round(
        t."跳关次数" * 1.0000
        / nullif(t."总通关次数", 0),
        4
    ) AS "次数通关中跳关占比"

FROM
(
    SELECT
        p."新增区间",
        p."对比组排序",
        p.day_n,

        CASE
            WHEN grouping(p.pay_level) = 1
                THEN '汇总'
            ELSE p.pay_level
        END AS "首日付费分层",

        CASE
            WHEN grouping(p.pay_level) = 1
                THEN 0
            ELSE p.pay_sort
        END AS "分层排序",

        cast(p.map_id AS varchar) AS "关卡ID",
        p.map_id AS "关卡排序",

        sum(p.is_challenge_player) AS "挑战人数",
        sum(p.is_result_player) AS "结算人数",
        sum(p.is_normal_pass_player) AS "正常通关人数",
        sum(p.is_skip_player) AS "跳关人数",
        sum(p.is_total_pass_player) AS "总通关人数",

        sum(p.challenge_battle_count) AS "挑战次数",
        sum(p.result_battle_count) AS "结算次数",
        sum(p.normal_pass_battle_count) AS "正常通关次数",
        sum(p.skip_battle_count) AS "跳关次数",
        sum(p.total_pass_battle_count) AS "总通关次数",

        sum(p.is_day_total_player) AS "当天总关卡人数拆分"

    FROM
    (
        SELECT
            s."新增区间",
            s."对比组排序",
            s."#account_id",
            s.day_n,
            s.pay_level,
            s.pay_sort,
            s.map_id,

            1 AS is_challenge_player,

            max(s.is_result) AS is_result_player,

            CASE
                WHEN max(s.is_skip) = 0
                 AND max(s.is_normal_pass) = 1
                    THEN 1
                ELSE 0
            END AS is_normal_pass_player,

            max(s.is_skip) AS is_skip_player,
            max(s.is_total_pass) AS is_total_pass_player,

            count(*) AS challenge_battle_count,
            sum(s.is_result) AS result_battle_count,
            sum(s.is_normal_pass) AS normal_pass_battle_count,
            sum(s.is_skip) AS skip_battle_count,
            sum(s.is_total_pass) AS total_pass_battle_count,

            CASE
                WHEN row_number() OVER
                (
                    PARTITION BY
                        s."新增区间",
                        s."对比组排序",
                        s."#account_id",
                        s.day_n
                    ORDER BY
                        s.map_id
                ) = 1
                    THEN 1
                ELSE 0
            END AS is_day_total_player

        FROM
        (
            SELECT
                r."新增区间",
                r."对比组排序",
                r."#account_id",
                r.day_n,
                r.pay_level,
                r.pay_sort,
                r.map_id,
                r.battle_key,

                r.has_result AS is_result,

                CASE
                    WHEN r.raw_skip = 0
                     AND r.raw_normal_pass = 1
                        THEN 1
                    ELSE 0
                END AS is_normal_pass,

                r.raw_skip AS is_skip,

                CASE
                    WHEN r.raw_skip = 1
                      OR r.raw_normal_pass = 1
                        THEN 1
                    ELSE 0
                END AS is_total_pass

            FROM
            (
                SELECT
                    c."新增区间",
                    c."对比组排序",
                    c."#account_id",
                    c.day_n,
                    c.pay_level,
                    c.pay_sort,
                    e.map_id,
                    e.battle_key,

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
                             AND e.battle_result = 1
                             AND
                             (
                                 e.duration IS NULL
                                 OR e.duration <> 0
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
                                 e.battle_result = 2
                                 OR
                                 (
                                     e.battle_result = 1
                                     AND e.duration = 0
                                 )
                             )
                                THEN 1
                            ELSE 0
                        END
                    ) AS raw_skip

                FROM
                (
                    SELECT
                        u."新增区间",
                        u."对比组排序",
                        u."新增日期",
                        u."#account_id",
                        d.day_n,

                        CASE
                            WHEN coalesce(fp.first_day_pay, 0) = 0
                                THEN 'a_free'
                            WHEN coalesce(fp.first_day_pay, 0) <= 6
                                THEN 'b_(0,6]'
                            WHEN coalesce(fp.first_day_pay, 0) <= 30
                                THEN 'c_(6,30]'
                            WHEN coalesce(fp.first_day_pay, 0) <= 100
                                THEN 'd_(30,100]'
                            WHEN coalesce(fp.first_day_pay, 0) <= 300
                                THEN 'e_(100,300]'
                            WHEN coalesce(fp.first_day_pay, 0) <= 500
                                THEN 'f_(300,500]'
                            WHEN coalesce(fp.first_day_pay, 0) <= 1000
                                THEN 'g_(500,1000]'
                            ELSE 'h_(1000,+)'
                        END AS pay_level,

                        CASE
                            WHEN coalesce(fp.first_day_pay, 0) = 0
                                THEN 1
                            WHEN coalesce(fp.first_day_pay, 0) <= 6
                                THEN 2
                            WHEN coalesce(fp.first_day_pay, 0) <= 30
                                THEN 3
                            WHEN coalesce(fp.first_day_pay, 0) <= 100
                                THEN 4
                            WHEN coalesce(fp.first_day_pay, 0) <= 300
                                THEN 5
                            WHEN coalesce(fp.first_day_pay, 0) <= 500
                                THEN 6
                            WHEN coalesce(fp.first_day_pay, 0) <= 1000
                                THEN 7
                            ELSE 8
                        END AS pay_sort

                    FROM
                    (
                        SELECT DISTINCT
                            selected_user."新增区间",
                            selected_user."对比组排序",
                            selected_user."新增日期",
                            selected_user."#account_id"

                        FROM
                        (
                            /* 阶段区间一 */
                            SELECT
                                '阶段一：2026-07-07 至 2026-07-08'
                                    AS "新增区间",

                                1 AS "对比组排序",

                                cast(
                                    date(v."create_role_time")
                                    AS varchar
                                ) AS "新增日期",

                                v."#user_id" AS "#user_id",

                                cast(
                                    v."#account_id"
                                    AS varchar
                                ) AS "#account_id"

                            FROM ta.v_user_41 v

                            WHERE v."domain" = 'release'
                              AND v."#account_id" IS NOT NULL
                              AND v."create_role_time" IS NOT NULL
                              AND date(v."create_role_time")
                                  BETWEEN date '2026-07-07'
                                      AND date '2026-07-08'

                            UNION ALL

                            /* 阶段区间二 */
                            SELECT
                                '阶段二：2026-07-22 至 2026-07-30'
                                    AS "新增区间",

                                2 AS "对比组排序",

                                cast(
                                    date(v."create_role_time")
                                    AS varchar
                                ) AS "新增日期",

                                v."#user_id" AS "#user_id",

                                cast(
                                    v."#account_id"
                                    AS varchar
                                ) AS "#account_id"

                            FROM ta.v_user_41 v

                            WHERE v."domain" = 'release'
                              AND v."#account_id" IS NOT NULL
                              AND v."create_role_time" IS NOT NULL
                              AND date(v."create_role_time")
                                  BETWEEN date '2026-07-22'
                                      AND date '2026-07-30'

                            UNION ALL

                            /* 单独选择的新增日期或新增日期区间 */
                            SELECT
                                CASE
                                    WHEN min(
                                            try_cast(
                                                user_filter."$part_date"
                                                AS date
                                            )
                                         ) OVER ()
                                         =
                                         max(
                                            try_cast(
                                                user_filter."$part_date"
                                                AS date
                                            )
                                         ) OVER ()
                                        THEN concat(
                                            '新增日期：',
                                            cast(
                                                min(
                                                    try_cast(
                                                        user_filter."$part_date"
                                                        AS date
                                                    )
                                                ) OVER ()
                                                AS varchar
                                            )
                                        )
                                    ELSE concat(
                                        '新增日期：',
                                        cast(
                                            min(
                                                try_cast(
                                                    user_filter."$part_date"
                                                    AS date
                                                )
                                            ) OVER ()
                                            AS varchar
                                        ),
                                        ' 至 ',
                                        cast(
                                            max(
                                                try_cast(
                                                    user_filter."$part_date"
                                                    AS date
                                                )
                                            ) OVER ()
                                            AS varchar
                                        )
                                    )
                                END AS "新增区间",

                                3 AS "对比组排序",

                                user_filter."$part_date"
                                    AS "新增日期",

                                user_filter."#user_id",
                                user_filter."#account_id"

                            FROM
                            (
                                SELECT
                                    cast(
                                        date(v."create_role_time")
                                        AS varchar
                                    ) AS "$part_date",

                                    v."#user_id" AS "#user_id",

                                    cast(
                                        v."#account_id"
                                        AS varchar
                                    ) AS "#account_id"

                                FROM ta.v_user_41 v

                                WHERE v."domain" = 'release'
                                  AND v."#account_id" IS NOT NULL
                                  AND v."create_role_time" IS NOT NULL
                            ) user_filter

                            WHERE ${PartDate:date1}
                        ) selected_user

                        LEFT JOIN
                        (
                            SELECT DISTINCT
                                "#user_id"

                            FROM ta.user_result_cluster_41

                            WHERE cluster_name = 'cohort_20260705_114557'
                              AND "#user_id" IS NOT NULL
                        ) internal_user
                            ON internal_user."#user_id"
                             = selected_user."#user_id"

                        WHERE internal_user."#user_id" IS NULL
                    ) u

                    CROSS JOIN
                    (
                        SELECT
                            day_n

                        FROM unnest(
                            sequence(1, 365)
                        ) AS day_list(day_n)

                        WHERE day_n ${Number:number1}
                    ) d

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
                            ) / 100.0000 AS first_day_pay

                        FROM ta.v_event_41 pay_e

                        WHERE pay_e."$part_event" = 'pay_log'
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

                INNER JOIN
                (
                    SELECT
                        cast(
                            battle_e."#account_id"
                            AS varchar
                        ) AS "#account_id",

                        battle_e."$part_date",
                        battle_e."$part_event",

                        cast(
                            try_cast(
                                battle_e."map_id"
                                AS double
                            )
                            AS bigint
                        ) AS map_id,

                        try_cast(
                            battle_e."battle_result"
                            AS bigint
                        ) AS battle_result,

                        try_cast(
                            battle_e."duration"
                            AS double
                        ) AS duration,

                        coalesce(
                            nullif(
                                trim(
                                    cast(
                                        battle_e."battle_uid"
                                        AS varchar
                                    )
                                ),
                                ''
                            ),
                            concat(
                                '__缺失UID__',
                                cast(
                                    battle_e."#account_id"
                                    AS varchar
                                ),
                                '_',
                                battle_e."$part_date",
                                '_',
                                cast(
                                    cast(
                                        try_cast(
                                            battle_e."map_id"
                                            AS double
                                        )
                                        AS bigint
                                    )
                                    AS varchar
                                ),
                                '_',
                                battle_e."$part_event",
                                '_',
                                cast(
                                    battle_e."#event_time"
                                    AS varchar
                                )
                            )
                        ) AS battle_key

                    FROM ta.v_event_41 battle_e

                    WHERE battle_e."$part_event" IN
                          (
                              'battle_star',
                              'battle_result'
                          )
                      AND battle_e."domain" = 'release'
                      AND battle_e."#account_id" IS NOT NULL
                      AND try_cast(
                            battle_e."battle_type"
                            AS double
                          ) = 1
                      AND try_cast(
                            battle_e."map_id"
                            AS double
                          ) IS NOT NULL
                ) e
                    ON c."#account_id" = e."#account_id"
                   AND date(e."$part_date") = date_add(
                        'day',
                        c.day_n - 1,
                        date(c."新增日期")
                   )

                GROUP BY
                    c."新增区间",
                    c."对比组排序",
                    c."新增日期",
                    c."#account_id",
                    c.day_n,
                    c.pay_level,
                    c.pay_sort,
                    e.map_id,
                    e.battle_key
            ) r
        ) s

        GROUP BY
            s."新增区间",
            s."对比组排序",
            s."#account_id",
            s.day_n,
            s.pay_level,
            s.pay_sort,
            s.map_id
    ) p

    GROUP BY GROUPING SETS
    (
        (
            p."新增区间",
            p."对比组排序",
            p.day_n,
            p.pay_level,
            p.pay_sort,
            p.map_id
        ),
        (
            p."新增区间",
            p."对比组排序",
            p.day_n,
            p.map_id
        )
    )
) t

ORDER BY
    t."对比组排序",
    t.day_n,
    t."分层排序",
    t."关卡排序";