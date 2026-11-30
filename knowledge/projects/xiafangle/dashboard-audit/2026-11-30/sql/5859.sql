SELECT
    row_number() OVER (
        ORDER BY q."区间起始"
    ) AS "序号",

    concat(
        cast(q."区间起始" AS varchar),
        '-',
        cast(q."区间起始" + 9 AS varchar)
    ) AS "累计能量电池消耗区间",

    q."抽取人数",
    q."大奖获取人数",

    round(
        q."大奖获取人数" * 1.0000
        / nullif(q."抽取人数", 0),
        4
    ) AS "人数大奖概率",

    q."累计抽取次数",
    q."大奖获取次数",

    round(
        q."大奖获取次数" * 1.0000
        / nullif(q."累计抽取次数", 0),
        4
    ) AS "次数大奖概率"

FROM
(
    SELECT
        p."区间起始",

        count(*) AS "抽取人数",

        sum(
            p."该区间是否获取大奖"
        ) AS "大奖获取人数",

        sum(
            p."截至该区间累计抽取次数"
        ) AS "累计抽取次数",

        sum(
            p."该区间大奖获取次数"
        ) AS "大奖获取次数"

    FROM
    (
        SELECT
            y."#account_id",
            y."区间起始",

            max(
                y."抽取序号"
            ) AS "截至该区间累计抽取次数",

            max(
                y."是否获取大奖"
            ) AS "该区间是否获取大奖",

            sum(
                y."大奖获取次数"
            ) AS "该区间大奖获取次数"

        FROM
        (
            SELECT
                z."#account_id",
                z."抽取序号",
                z."累计能量电池消耗",

                cast(
                    floor(
                        (
                            z."累计能量电池消耗" - 1
                        ) / 10.0
                    ) * 10 + 1
                    AS bigint
                ) AS "区间起始",

                z."是否获取大奖",
                z."大奖获取次数",

                min(
                    CASE
                        WHEN z."是否获取大奖" = 1
                            THEN z."抽取序号"
                    END
                ) OVER (
                    PARTITION BY
                        z."#account_id"
                ) AS "首次中大奖抽取序号"

            FROM
            (
                SELECT
                    draw."#account_id",
                    draw."抽取序号",
                    draw."抽取时间",
                    draw."下一次抽取时间",
                    draw."累计能量电池消耗",

                    CASE
                        WHEN count(
                            reward."#account_id"
                        ) > 0
                            THEN 1
                        ELSE 0
                    END AS "是否获取大奖",

                    CASE
                        WHEN count(
                            reward."#account_id"
                        ) > 0
                            THEN 1
                        ELSE 0
                    END AS "大奖获取次数"

                FROM
                (
                    SELECT
                        x."#account_id",
                        x."抽取时间",
                        x."单次能量电池消耗",

                        row_number() OVER (
                            PARTITION BY
                                x."#account_id"
                            ORDER BY
                                x."抽取时间"
                        ) AS "抽取序号",

                        sum(
                            x."单次能量电池消耗"
                        ) OVER (
                            PARTITION BY
                                x."#account_id"
                            ORDER BY
                                x."抽取时间"
                            ROWS BETWEEN UNBOUNDED PRECEDING
                                 AND CURRENT ROW
                        ) AS "累计能量电池消耗",

                        lead(
                            x."抽取时间"
                        ) OVER (
                            PARTITION BY
                                x."#account_id"
                            ORDER BY
                                x."抽取时间"
                        ) AS "下一次抽取时间"

                    FROM
                    (
                        SELECT
                            cast(
                                e."#account_id"
                                AS varchar
                            ) AS "#account_id",

                            cast(
                                e."#event_time"
                                AS timestamp
                            ) AS "抽取时间",

                            CASE
                                WHEN coalesce(
                                    try_cast(
                                        e."item_num"
                                        AS double
                                    ),
                                    0
                                ) < 0
                                    THEN 0 - coalesce(
                                        try_cast(
                                            e."item_num"
                                            AS double
                                        ),
                                        0
                                    )
                                ELSE coalesce(
                                    try_cast(
                                        e."item_num"
                                        AS double
                                    ),
                                    0
                                )
                            END AS "单次能量电池消耗"

                        FROM ta.v_event_41 e

                        INNER JOIN ta.v_user_41 u
                            ON cast(
                                e."#account_id"
                                AS varchar
                            )
                            =
                            cast(
                                u."#account_id"
                                AS varchar
                            )

                        WHERE ${PartDate:date2}
                          AND e."domain" = 'release'
                          AND u."domain" = 'release'
                          AND e."$part_event" = 'item_log'
                          AND e."#account_id" IS NOT NULL
                          AND u."server_open_time" IS NOT NULL

                          AND cast(
                                e."item_name"
                                AS varchar
                              ) = '能量电池'

                          AND try_cast(
                                e."change_type"
                                AS bigint
                              ) = 2

                          AND coalesce(
                                try_cast(
                                    e."item_num"
                                    AS double
                                ),
                                0
                              ) <> 0

                          AND
                          (
                              date_diff(
                                  'day',
                                  date(
                                      u."server_open_time"
                                  ),
                                  date(
                                      e."#event_time"
                                  )
                              ) + 1
                          ) ${Selector:selector2}
                    ) x
                ) draw

                LEFT JOIN
                (
                    SELECT
                        cast(
                            e."#account_id"
                            AS varchar
                        ) AS "#account_id",

                        cast(
                            e."#event_time"
                            AS timestamp
                        ) AS "获取时间"

                    FROM ta.v_event_41 e

                    INNER JOIN ta.v_user_41 u
                        ON cast(
                            e."#account_id"
                            AS varchar
                        )
                        =
                        cast(
                            u."#account_id"
                            AS varchar
                        )

                    WHERE ${PartDate:date2}
                      AND e."domain" = 'release'
                      AND u."domain" = 'release'
                      AND e."$part_event" = 'item_log'
                      AND e."#account_id" IS NOT NULL
                      AND u."server_open_time" IS NOT NULL

                      AND cast(
                            e."item_name"
                            AS varchar
                          ) = '夏日海滩'

                      AND try_cast(
                            e."change_type"
                            AS bigint
                          ) = 1

                      AND try_cast(
                            e."change_reason"
                            AS bigint
                          ) = 14817

                      AND
                      (
                          date_diff(
                              'day',
                              date(
                                  u."server_open_time"
                              ),
                              date(
                                  e."#event_time"
                              )
                          ) + 1
                      ) ${Selector:selector2}
                ) reward

                    ON draw."#account_id"
                     = reward."#account_id"

                   AND reward."获取时间"
                        >= draw."抽取时间"

                   AND
                   (
                       draw."下一次抽取时间" IS NULL

                       OR reward."获取时间"
                            < draw."下一次抽取时间"
                   )

                GROUP BY
                    draw."#account_id",
                    draw."抽取序号",
                    draw."抽取时间",
                    draw."下一次抽取时间",
                    draw."累计能量电池消耗"
            ) z
        ) y

        WHERE
            y."首次中大奖抽取序号" IS NULL

            OR y."抽取序号"
                <= y."首次中大奖抽取序号"

        GROUP BY
            y."#account_id",
            y."区间起始"
    ) p

    GROUP BY
        p."区间起始"
) q

ORDER BY
    q."区间起始";