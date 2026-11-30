SELECT
    q."新增日期",
    q."nb_open_id",
    q."媒体平台",

    CASE
        WHEN q."首日付费金额" = 0 THEN 'a_R0_免费'
        WHEN q."首日付费金额" <= 6 THEN 'b_(0,6]'
        WHEN q."首日付费金额" <= 30 THEN 'c_(6,30]'
        WHEN q."首日付费金额" <= 100 THEN 'd_(30,100]'
        WHEN q."首日付费金额" <= 300 THEN 'e_(100,300]'
        WHEN q."首日付费金额" <= 500 THEN 'f_(300,500]'
        WHEN q."首日付费金额" <= 1000 THEN 'g_(500,1000]'
        ELSE 'h_1000+'
    END AS "首日付费分层",

    q."付费次数",
    q."付费项目序列"

FROM
(
    SELECT
        t."nb_open_id",
        t."新增日期",
        t."媒体平台",

        count(t."付费序号") AS "付费次数",

        round(
            sum(
                coalesce(t."付费金额_分", 0)
            ) / 100.0,
            2
        ) AS "首日付费金额",

        coalesce(
            array_join(
                array_agg(
                    concat(
                        '第',
                        cast(t."付费序号" AS varchar),
                        '次：',
                        coalesce(
                            nullif(
                                trim(
                                    cast(t."付费项目" AS varchar)
                                ),
                                ''
                            ),
                            '未知商品'
                        ),
                        '（',
                        format(
                            '%.2f',
                            coalesce(t."付费金额_分", 0) / 100.0
                        ),
                        '元）'
                    )
                    ORDER BY t."付费序号"
                ) FILTER (
                    WHERE t."付费序号" IS NOT NULL
                ),
                '；'
            ),
            '无付费'
        ) AS "付费项目序列"

    FROM
    (
        SELECT
            u."nb_open_id",
            u."新增日期",
            u."媒体平台",

            p.product_name AS "付费项目",
            try_cast(p.payment AS double) AS "付费金额_分",

            CASE
                WHEN p."#account_id" IS NOT NULL
                THEN row_number() OVER (
                    PARTITION BY
                        u."nb_open_id",
                        u."新增日期"
                    ORDER BY
                        p."#event_time",
                        coalesce(
                            cast(p."#account_id" AS varchar),
                            ''
                        ),
                        coalesce(
                            cast(p.order_id AS varchar),
                            ''
                        ),
                        coalesce(
                            cast(p.product_id AS varchar),
                            ''
                        ),
                        coalesce(
                            cast(p.product_name AS varchar),
                            ''
                        ),
                        coalesce(
                            try_cast(p.payment AS double),
                            0
                        )
                )
            END AS "付费序号"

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
                    date(a."首次创角时间") AS "新增日期",
                    a."媒体平台",

                    cast(
                        date(a."首次创角时间")
                        AS varchar
                    ) AS "$part_date"

                FROM
                (
                    SELECT
                        vu.nb_open_id AS "nb_open_id",

                        min(
                            vu.create_role_time
                        ) AS "首次创角时间",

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

        LEFT JOIN
        (
            SELECT DISTINCT
                vu.nb_open_id,
                vu."#account_id"

            FROM ta.v_user_41 vu

            WHERE vu.domain = 'release'
              AND vu.nb_open_id IS NOT NULL
              AND trim(
                    cast(vu.nb_open_id AS varchar)
                  ) <> ''
              AND vu."#account_id" IS NOT NULL
        ) r
          ON r.nb_open_id = u."nb_open_id"

        LEFT JOIN ta.v_event_41 p
          ON p."#account_id" = r."#account_id"
         AND p.domain = 'release'
         AND p."$part_event" = 'pay_log'
         AND p."$part_date" = cast(
                u."新增日期" AS varchar
             )
         AND coalesce(
                try_cast(p.payment AS double),
                0
             ) > 0
    ) t

    GROUP BY
        t."nb_open_id",
        t."新增日期",
        t."媒体平台"
) q

WHERE q."媒体平台" ${Text:text1}

ORDER BY
    q."新增日期",
    q."首日付费金额" DESC,
    q."nb_open_id";