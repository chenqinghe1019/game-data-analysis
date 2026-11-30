SELECT
    row_number() OVER
    (
        ORDER BY
            q."首日付费分层",
            q."最终停留主线关卡ID",
            q."状态排序"
    ) AS "序号",

    q."关卡观察日",
    q."流失日",
    q."首日付费分层",
    q."最终停留主线关卡ID",
    q."最终停留关卡是否通过",
    q."流失人数",

    round(
        q."流失人数" * 1.0000
        / nullif(
            sum(q."流失人数") OVER
            (
                PARTITION BY q."首日付费分层"
            ),
            0
        ),
        4
    ) AS "付费分层内占比",

    round(
        q."流失人数" * 1.0000
        / nullif(
            sum(q."流失人数") OVER(),
            0
        ),
        4
    ) AS "整体占比"

FROM
(
    SELECT
        t.day_num AS "关卡观察日",
        t.day_num + 1 AS "流失日",
        t.pay_level AS "首日付费分层",

        cast(
            coalesce(t.max_mainline_map_id, 0)
            AS bigint
        ) AS "最终停留主线关卡ID",

        t.pass_name AS "最终停留关卡是否通过",
        t.pass_sort AS "状态排序",

        count(DISTINCT t."#account_id") AS "流失人数"

    FROM
    (
        SELECT
            s."#account_id",
            s.day_num,
            s.pay_level,
            s.max_mainline_map_id,

            CASE
                WHEN s.max_mainline_map_id IS NULL
                    THEN '无主线记录'

                WHEN count(br."#account_id") = 0
                    THEN '已通过'

                WHEN max(br.is_pass) = 1
                    THEN '已通过'

                ELSE '未通过'
            END AS pass_name,

            CASE
                WHEN s.max_mainline_map_id IS NULL
                    THEN 0

                WHEN count(br."#account_id") = 0
                    THEN 2

                WHEN max(br.is_pass) = 1
                    THEN 2

                ELSE 1
            END AS pass_sort

        FROM
        (
            SELECT
                p."#account_id",
                p."新增日期",
                p.day_num,
                p.pay_level,
                max(m.map_id) AS max_mainline_map_id

            FROM
            (
                SELECT
                    u."#account_id",
                    u."$part_date" AS "新增日期",
                    d.day_num,

                    CASE
                        WHEN coalesce(pay.first_day_pay, 0) = 0
                            THEN 'a_free'

                        WHEN coalesce(pay.first_day_pay, 0) > 0
                         AND coalesce(pay.first_day_pay, 0) <= 6
                            THEN 'b_(0,6]'

                        WHEN coalesce(pay.first_day_pay, 0) > 6
                         AND coalesce(pay.first_day_pay, 0) <= 30
                            THEN 'c_(6,30]'

                        WHEN coalesce(pay.first_day_pay, 0) > 30
                         AND coalesce(pay.first_day_pay, 0) <= 100
                            THEN 'd_(30,100]'

                        WHEN coalesce(pay.first_day_pay, 0) > 100
                         AND coalesce(pay.first_day_pay, 0) <= 300
                            THEN 'e_(100,300]'

                        WHEN coalesce(pay.first_day_pay, 0) > 300
                         AND coalesce(pay.first_day_pay, 0) <= 500
                            THEN 'f_(300,500]'

                        WHEN coalesce(pay.first_day_pay, 0) > 500
                         AND coalesce(pay.first_day_pay, 0) <= 1000
                            THEN 'g_(500,1000]'

                        WHEN coalesce(pay.first_day_pay, 0) > 1000
                            THEN 'h_(1000,+)'
                    END AS pay_level

                FROM
                (
                    SELECT
                        "$part_date",
                        "#account_id"

                    FROM
                    (
                        SELECT DISTINCT
                            cast(
                                date("create_role_time")
                                AS varchar
                            ) AS "$part_date",

                            cast(
                                "#account_id"
                                AS varchar
                            ) AS "#account_id"

                        FROM ta.v_user_41

                        WHERE "domain" = 'release'
                          AND "#account_id" IS NOT NULL
                          AND "create_role_time" IS NOT NULL
                    ) user_raw

                    WHERE ${PartDate:date}
                ) u

                CROSS JOIN
                (
                    SELECT
                        day_num

                    FROM unnest(
                        sequence(1, 365)
                    ) AS day_list(day_num)

                    WHERE day_num ${Number:number1}
                ) d

                LEFT JOIN
                (
                    SELECT
                        cast(
                            "#account_id"
                            AS varchar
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
                      AND "domain" = 'release'
                      AND "#account_id" IS NOT NULL

                    GROUP BY
                        cast("#account_id" AS varchar),
                        "$part_date"
                ) pay
                    ON u."#account_id" = pay."#account_id"
                   AND u."$part_date" = pay."$part_date"

                INNER JOIN
                (
                    SELECT
                        cast(
                            "#account_id"
                            AS varchar
                        ) AS "#account_id",

                        "$part_date"

                    FROM ta.v_event_41

                    WHERE "$part_event" = 'in_out_log'
                      AND "domain" = 'release'
                      AND "#account_id" IS NOT NULL

                    GROUP BY
                        cast("#account_id" AS varchar),
                        "$part_date"
                ) active_day
                    ON u."#account_id" = active_day."#account_id"
                   AND date(active_day."$part_date") = date_add(
                        'day',
                        d.day_num - 1,
                        date(u."$part_date")
                   )

                LEFT JOIN
                (
                    SELECT
                        cast(
                            "#account_id"
                            AS varchar
                        ) AS "#account_id",

                        "$part_date"

                    FROM ta.v_event_41

                    WHERE "$part_event" = 'in_out_log'
                      AND "domain" = 'release'
                      AND "#account_id" IS NOT NULL

                    GROUP BY
                        cast("#account_id" AS varchar),
                        "$part_date"
                ) lost_day
                    ON u."#account_id" = lost_day."#account_id"
                   AND date(lost_day."$part_date") = date_add(
                        'day',
                        d.day_num,
                        date(u."$part_date")
                   )

                WHERE lost_day."#account_id" IS NULL

                  AND date_add(
                        'day',
                        d.day_num,
                        date(u."$part_date")
                      ) < current_date
            ) p

            LEFT JOIN
            (
                SELECT
                    cast(
                        "#account_id"
                        AS varchar
                    ) AS "#account_id",

                    "$part_date",

                    try_cast(
                        "map_id"
                        AS bigint
                    ) AS map_id

                FROM ta.v_event_41

                WHERE "$part_event" = 'battle_star'
                  AND "domain" = 'release'
                  AND try_cast("battle_type" AS bigint) = 1
                  AND try_cast("map_id" AS bigint) IS NOT NULL
                  AND "#account_id" IS NOT NULL

                UNION ALL

                SELECT
                    cast(
                        "#account_id"
                        AS varchar
                    ) AS "#account_id",

                    "$part_date",

                    try_cast(
                        "map_id"
                        AS bigint
                    ) AS map_id

                FROM ta.v_event_41

                WHERE "$part_event" = 'battle_result'
                  AND "domain" = 'release'
                  AND try_cast("battle_type" AS bigint) = 1
                  AND try_cast("map_id" AS bigint) IS NOT NULL
                  AND "#account_id" IS NOT NULL
            ) m
                ON p."#account_id" = m."#account_id"

               AND date(m."$part_date") = date_add(
                    'day',
                    p.day_num - 1,
                    date(p."新增日期")
               )

            GROUP BY
                p."#account_id",
                p."新增日期",
                p.day_num,
                p.pay_level
        ) s

        LEFT JOIN
        (
            SELECT
                cast(
                    "#account_id"
                    AS varchar
                ) AS "#account_id",

                "$part_date",

                try_cast(
                    "map_id"
                    AS bigint
                ) AS map_id,

                max(
                    CASE
                        WHEN try_cast("battle_result" AS bigint) IN (1, 2)
                            THEN 1
                        ELSE 0
                    END
                ) AS is_pass

            FROM ta.v_event_41

            WHERE "$part_event" = 'battle_result'
              AND "domain" = 'release'
              AND try_cast("battle_type" AS bigint) = 1
              AND try_cast("map_id" AS bigint) IS NOT NULL
              AND "#account_id" IS NOT NULL

            GROUP BY
                cast("#account_id" AS varchar),
                "$part_date",
                try_cast("map_id" AS bigint)
        ) br
            ON s."#account_id" = br."#account_id"
           AND s.max_mainline_map_id = br.map_id

           AND date(br."$part_date") = date_add(
                'day',
                s.day_num - 1,
                date(s."新增日期")
           )

        GROUP BY
            s."#account_id",
            s.day_num,
            s.pay_level,
            s.max_mainline_map_id
    ) t

    GROUP BY
        t.day_num,
        t.pay_level,
        cast(
            coalesce(t.max_mainline_map_id, 0)
            AS bigint
        ),
        t.pass_name,
        t.pass_sort
) q

ORDER BY
    q."首日付费分层",
    q."最终停留主线关卡ID",
    q."状态排序"