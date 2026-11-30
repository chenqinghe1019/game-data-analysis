SELECT
    row_number() OVER
    (
        ORDER BY
            t."对比组排序",
            t."分层排序",
            t."关卡排序"
    ) AS "序号",

    t."新增区间",
    t."首日付费分层",
    t."关卡ID",

    sum(t."停留人数") OVER
    (
        PARTITION BY
            t."新增区间",
            t."首日付费分层"
    ) AS "分层新增人数",

    t."停留人数",

    round(
        t."停留人数" * 1.0000
        / nullif(
            sum(t."停留人数") OVER
            (
                PARTITION BY
                    t."新增区间",
                    t."首日付费分层"
            ),
            0
        ),
        4
    ) AS "停留占比",

    CASE
        WHEN t."次日数据未完整" = 1
            THEN '-'
        ELSE cast(t."次留人数" AS varchar)
    END AS "次留人数",

    CASE
        WHEN t."次日数据未完整" = 1
            THEN '-'
        ELSE cast(
            round(
                t."次留人数" * 1.0000
                / nullif(t."停留人数", 0),
                4
            )
            AS varchar
        )
    END AS "次留率"

FROM
(
    SELECT
        p."新增区间",
        p."对比组排序",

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

        CASE
            WHEN p.stop_map_id IS NULL
                THEN '未进入主线'
            ELSE cast(p.stop_map_id AS varchar)
        END AS "关卡ID",

        coalesce(p.stop_map_id, -1) AS "关卡排序",

        count(DISTINCT p."#account_id") AS "停留人数",

        count(
            DISTINCT CASE
                WHEN p.is_d2_active = 1
                    THEN p."#account_id"
            END
        ) AS "次留人数",

        max(p.is_d2_incomplete) AS "次日数据未完整"

    FROM
    (
        SELECT
            user_base."新增区间",
            user_base."对比组排序",
            user_base."新增日期",
            user_base."#account_id",
            user_base.pay_level,
            user_base.pay_sort,
            d1_stop.stop_map_id,

            CASE
                WHEN d2_active."#account_id" IS NOT NULL
                    THEN 1
                ELSE 0
            END AS is_d2_active,

            CASE
                /* 注册次日为今天或未来时，次留数据尚未完整 */
                WHEN date_add(
                        'day',
                        1,
                        date(user_base."新增日期")
                     ) >= current_date
                    THEN 1
                ELSE 0
            END AS is_d2_incomplete

        FROM
        (
            SELECT
                selected_base."新增区间",
                selected_base."对比组排序",
                selected_base."新增日期",
                selected_base."#account_id",

                CASE
                    WHEN coalesce(first_pay.first_day_pay, 0) = 0
                        THEN 'a_free'
                    WHEN coalesce(first_pay.first_day_pay, 0) <= 6
                        THEN 'b_(0,6]'
                    WHEN coalesce(first_pay.first_day_pay, 0) <= 30
                        THEN 'c_(6,30]'
                    WHEN coalesce(first_pay.first_day_pay, 0) <= 100
                        THEN 'd_(30,100]'
                    WHEN coalesce(first_pay.first_day_pay, 0) <= 300
                        THEN 'e_(100,300]'
                    WHEN coalesce(first_pay.first_day_pay, 0) <= 500
                        THEN 'f_(300,500]'
                    WHEN coalesce(first_pay.first_day_pay, 0) <= 1000
                        THEN 'g_(500,1000]'
                    ELSE 'h_(1000,+)'
                END AS pay_level,

                CASE
                    WHEN coalesce(first_pay.first_day_pay, 0) = 0
                        THEN 1
                    WHEN coalesce(first_pay.first_day_pay, 0) <= 6
                        THEN 2
                    WHEN coalesce(first_pay.first_day_pay, 0) <= 30
                        THEN 3
                    WHEN coalesce(first_pay.first_day_pay, 0) <= 100
                        THEN 4
                    WHEN coalesce(first_pay.first_day_pay, 0) <= 300
                        THEN 5
                    WHEN coalesce(first_pay.first_day_pay, 0) <= 500
                        THEN 6
                    WHEN coalesce(first_pay.first_day_pay, 0) <= 1000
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

                    /* 手动选择新增日期或新增日期区间 */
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
            ) selected_base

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
            ) first_pay
                ON selected_base."#account_id"
                 = first_pay."#account_id"
               AND selected_base."新增日期"
                 = first_pay."$part_date"
        ) user_base

        LEFT JOIN
        (
            /*
             * D1首日最终主线关卡：
             * battle_star或battle_result任一存在即表示到达；
             * 取注册当天最大map_id作为首日最终停留关卡。
             */
            SELECT
                cast(
                    battle_e."#account_id"
                    AS varchar
                ) AS "#account_id",

                battle_e."$part_date",

                max(
                    cast(
                        try_cast(
                            battle_e."map_id"
                            AS double
                        )
                        AS bigint
                    )
                ) AS stop_map_id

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

            GROUP BY
                cast(
                    battle_e."#account_id"
                    AS varchar
                ),
                battle_e."$part_date"
        ) d1_stop
            ON user_base."#account_id"
             = d1_stop."#account_id"
           AND user_base."新增日期"
             = d1_stop."$part_date"

        LEFT JOIN
        (
            /*
             * 次留判断：
             * 注册次日存在in_out_log即视为D2活跃；
             * 先按玩家、自然日去重，避免事件明细重复。
             */
            SELECT DISTINCT
                cast(
                    active_e."#account_id"
                    AS varchar
                ) AS "#account_id",

                active_e."$part_date"

            FROM ta.v_event_41 active_e

            WHERE active_e."$part_event" = 'in_out_log'
              AND active_e."domain" = 'release'
              AND active_e."#account_id" IS NOT NULL
        ) d2_active
            ON user_base."#account_id"
             = d2_active."#account_id"
           AND date(d2_active."$part_date") = date_add(
                'day',
                1,
                date(user_base."新增日期")
           )
    ) p

    GROUP BY GROUPING SETS
    (
        (
            p."新增区间",
            p."对比组排序",
            p.pay_level,
            p.pay_sort,
            p.stop_map_id
        ),
        (
            p."新增区间",
            p."对比组排序",
            p.stop_map_id
        )
    )
) t

ORDER BY
    t."对比组排序",
    t."分层排序",
    t."关卡排序";