SELECT
    q."新增日期",
    q."媒体平台",
    q."首日付费分层",
    count(DISTINCT q."nb_open_id") "付费人数",
    round(
        sum(q."首日付费次数") * 1.00
        / nullif(
            count(DISTINCT q."nb_open_id"),
            0
        ),
        2
    ) AS "人均付费次数",

    round(
        sum(q."首日付费金额") * 1.00
        / nullif(
            sum(q."首日付费次数"),
            0
        ),
        2
    ) AS "均次付费金额"

FROM
(
    SELECT
        t."nb_open_id",
        t."新增日期",
        t."媒体平台",
        t."首日付费次数",
        t."首日付费金额",

        CASE
            WHEN t."首日付费金额" = 0 THEN 'a_R0_免费'
            WHEN t."首日付费金额" <= 6 THEN 'b_(0,6]'
            WHEN t."首日付费金额" <= 30 THEN 'c_(6,30]'
            WHEN t."首日付费金额" <= 100 THEN 'd_(30,100]'
            WHEN t."首日付费金额" <= 300 THEN 'e_(100,300]'
            WHEN t."首日付费金额" <= 500 THEN 'f_(300,500]'
            WHEN t."首日付费金额" <= 1000 THEN 'g_(500,1000]'
            ELSE 'h_1000+'
        END AS "首日付费分层"

    FROM
    (
        SELECT
            u."nb_open_id",
            u."新增日期",
            u."媒体平台",

            count(p."#event_time") AS "首日付费次数",

            sum(
                coalesce(
                    try_cast(p.payment AS double),
                    0
                )
            ) / 100.0 AS "首日付费金额"

        FROM
        (
            SELECT
                x."nb_open_id",
                x."新增日期",
                x."媒体平台"

            FROM
            (
                SELECT
                    a."nb_open_id",
                    date(a."账号首次创角时间") AS "新增日期",
                    a."媒体平台",

                    cast(
                        date(a."账号首次创角时间")
                        AS varchar
                    ) AS "$part_date"

                FROM
                (
                    SELECT
                        vu.nb_open_id AS "nb_open_id",

                        min(
                            vu.create_role_time
                        ) AS "账号首次创角时间",

                        min_by(
                            coalesce(
                                nullif(
                                    trim(
                                        cast(
                                            vu.ad_platform AS varchar
                                        )
                                    ),
                                    ''
                                ),
                                '自然量'
                            ),
                            vu.create_role_time
                        ) AS "媒体平台"

                    FROM ta.v_user_41 vu

                    WHERE vu.domain = 'release'
                      AND vu.nb_open_id IS NOT NULL
                      AND trim(
                            cast(vu.nb_open_id AS varchar)
                          ) <> ''
                      AND vu.create_role_time IS NOT NULL

                    GROUP BY
                        vu.nb_open_id
                ) a
            ) x

            WHERE ${PartDate:date}
        ) u

        LEFT JOIN ta.v_event_41 p
          ON p.nb_open_id = u."nb_open_id"
         AND p.domain = 'release'
         AND p."$part_event" = 'pay_log'
         AND p."$part_date" = cast(
                u."新增日期" AS varchar
             )
         AND coalesce(
                try_cast(p.payment AS double),
                0
             ) > 0

        GROUP BY
            u."nb_open_id",
            u."新增日期",
            u."媒体平台"
    ) t
) q

GROUP BY
    q."新增日期",
    q."媒体平台",
    q."首日付费分层"

ORDER BY
    q."新增日期",
    q."媒体平台",
    q."首日付费分层";