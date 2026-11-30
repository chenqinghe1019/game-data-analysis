SELECT
    row_number() OVER (
        ORDER BY
            r."新增后第N天",
            r."分层排序",
            r."阵容排名"
    ) AS "序号",

    r."新增后第N天",
    r."累计付费分层",
    r."阵容排名",
    r."最终主线阵容ID",
    r."最终主线阵容",
    r."阵容人数",
    r."分层主线人数",

    round(
        r."阵容人数" * 1.0000
        / nullif(r."分层主线人数", 0),
        4
    ) AS "阵容占比"

FROM
(
    SELECT
        q."新增后第N天",
        q."累计付费分层",
        q."分层排序",
        q."最终主线阵容ID",
        q."最终主线阵容",
        q."阵容人数",
        q."分层主线人数",

        row_number() OVER (
            PARTITION BY
                q."新增后第N天",
                q."累计付费分层"

            ORDER BY
                q."阵容人数" DESC,
                q."最终主线阵容ID"
        ) AS "阵容排名"

    FROM
    (
        SELECT
            t."新增后第N天",
            t."累计付费分层",
            t."分层排序",
            t."最终主线阵容ID",
            t."最终主线阵容",

            count(
                DISTINCT t."#account_id"
            ) AS "阵容人数",

            sum(
                count(
                    DISTINCT t."#account_id"
                )
            ) OVER (
                PARTITION BY
                    t."新增后第N天",
                    t."累计付费分层"
            ) AS "分层主线人数"

        FROM
        (
            SELECT
                p."#account_id",
                p."新增后第N天",
                p."最终主线阵容ID",
                p."最终主线阵容",

                CASE
                    WHEN p."累计付费金额" = 0
                        THEN 'a_free'

                    WHEN p."累计付费金额" <= 6
                        THEN 'b_(0,6]'

                    WHEN p."累计付费金额" <= 30
                        THEN 'c_(6,30]'

                    WHEN p."累计付费金额" <= 100
                        THEN 'd_(30,100]'

                    WHEN p."累计付费金额" <= 300
                        THEN 'e_(100,300]'

                    WHEN p."累计付费金额" <= 500
                        THEN 'f_(300,500]'

                    WHEN p."累计付费金额" <= 1000
                        THEN 'g_(500,1000]'

                    ELSE 'h_(1000,+)'
                END AS "累计付费分层",

                CASE
                    WHEN p."累计付费金额" = 0 THEN 1
                    WHEN p."累计付费金额" <= 6 THEN 2
                    WHEN p."累计付费金额" <= 30 THEN 3
                    WHEN p."累计付费金额" <= 100 THEN 4
                    WHEN p."累计付费金额" <= 300 THEN 5
                    WHEN p."累计付费金额" <= 500 THEN 6
                    WHEN p."累计付费金额" <= 1000 THEN 7
                    ELSE 8
                END AS "分层排序"

            FROM
            (
                SELECT
                    lineup."#account_id",
                    lineup."创角日期",
                    lineup."新增后第N天",
                    lineup."最终主线阵容ID",
                    lineup."最终主线阵容",

                    coalesce(
                        sum(
                            CASE
                                WHEN pay."#account_id" IS NOT NULL
                                    THEN coalesce(
                                        try_cast(
                                            pay."payment"
                                            AS double
                                        ),
                                        0
                                    )
                                ELSE 0
                            END
                        ),
                        0
                    ) / 100.0000 AS "累计付费金额"

                FROM
                (
                    SELECT
                        hero_lineup."#account_id",
                        hero_lineup."创角日期",
                        hero_lineup."新增后第N天",

                        array_join(
                            transform(
                                array_sort(
                                    array_agg(
                                        hero_lineup."roleid"
                                    )
                                ),
                                x -> cast(
                                    x AS varchar
                                )
                            ),
                            ','
                        ) AS "最终主线阵容ID",

                        array_join(
                            array_agg(
                                CASE
                                    WHEN hero_lineup."roleid" = 5031
                                        THEN '萱萱'

                                    WHEN hero_lineup."roleid" = 4031
                                        THEN '雅典娜'

                                    ELSE coalesce(
                                        hero."heroname",
                                        cast(
                                            hero_lineup."roleid"
                                            AS varchar
                                        )
                                    )
                                END
                                ORDER BY
                                    hero_lineup."roleid"
                            ),
                            ','
                        ) AS "最终主线阵容"

                    FROM
                    (
                        SELECT
                            final_battle."#account_id",
                            final_battle."创角日期",
                            final_battle."新增后第N天",
                            t."roleid"

                        FROM
                        (
                            SELECT
                                battle."#account_id",
                                battle."创角日期",
                                battle."新增后第N天",

                                max_by(
                                    battle."battle_array",
                                    battle."#event_time"
                                ) AS "最终主线阵容数组"

                            FROM
                            (
                                SELECT
                                    cast(
                                        e."#account_id"
                                        AS varchar
                                    ) AS "#account_id",

                                    date(
                                        u."create_role_time"
                                    ) AS "创角日期",

                                    date_diff(
                                        'day',
                                        date(
                                            u."create_role_time"
                                        ),
                                        date(
                                            e."#event_time"
                                        )
                                    ) + 1 AS "新增后第N天",

                                    e."battle_array",
                                    e."#event_time"

                                FROM ta.v_event_41 e

                                INNER JOIN
                                (
                                    SELECT DISTINCT
                                        cast(
                                            e0."#account_id"
                                            AS varchar
                                        ) AS "#account_id",

                                        u0."create_role_time"

                                    FROM ta.v_event_41 e0

                                    INNER JOIN ta.v_user_41 u0
                                        ON cast(
                                            e0."#account_id"
                                            AS varchar
                                        ) = cast(
                                            u0."#account_id"
                                            AS varchar
                                        )

                                    WHERE ${PartDate:date}

                                      AND e0."domain"
                                            = 'release'

                                      AND u0."domain"
                                            = 'release'

                                      AND e0."$part_event"
                                            = 'in_out_log'

                                      AND e0."#account_id"
                                            IS NOT NULL

                                      AND u0."create_role_time"
                                            IS NOT NULL

                                      AND date(
                                            e0."#event_time"
                                          ) = date(
                                            u0."create_role_time"
                                          )
                                ) u

                                    ON cast(
                                        e."#account_id"
                                        AS varchar
                                    ) = u."#account_id"

                                WHERE e."$part_event"
                                        = 'battle_star'

                                  AND e."domain"
                                        = 'release'

                                  AND try_cast(
                                        e."battle_type"
                                        AS bigint
                                      ) = 1

                                  AND e."battle_uid"
                                        IS NOT NULL

                                  AND e."battle_array"
                                        IS NOT NULL

                                  AND date(
                                        e."$part_date"
                                      ) >= date '2025-12-19'

                                  AND e."#event_time"
                                        >= timestamp '2025-12-19 11:53:00'

                                  AND date(
                                        e."#event_time"
                                      ) >= date(
                                        u."create_role_time"
                                      )

                                  AND date_diff(
                                        'day',
                                        date(
                                            u."create_role_time"
                                        ),
                                        date(
                                            e."#event_time"
                                        )
                                      ) + 1
                                        BETWEEN 1
                                        AND coalesce(
                                            try_cast(
                                                nullif(
                                                    '${Number:number}',
                                                    ''
                                                )
                                                AS bigint
                                            ),
                                            7
                                        )
                            ) battle

                            GROUP BY
                                battle."#account_id",
                                battle."创角日期",
                                battle."新增后第N天"
                        ) final_battle

                        CROSS JOIN UNNEST(
                            transform(
                                final_battle."最终主线阵容数组",
                                x -> cast(
                                    row(
                                        x.roleid
                                    )
                                    AS row(
                                        roleid bigint
                                    )
                                )
                            )
                        ) AS t(
                            "roleid"
                        )

                        WHERE t."roleid"
                                IS NOT NULL
                    ) hero_lineup

                    LEFT JOIN
                    (
                        SELECT
                            try_cast(
                                "heroid"
                                AS bigint
                            ) AS "heroid",

                            max(
                                cast(
                                    "heroname"
                                    AS varchar
                                )
                            ) AS "heroname"

                        FROM ta_ext.heroid_41

                        WHERE "heroid"
                                IS NOT NULL

                        GROUP BY 1
                    ) hero

                        ON hero_lineup."roleid"
                         = hero."heroid"

                    GROUP BY
                        hero_lineup."#account_id",
                        hero_lineup."创角日期",
                        hero_lineup."新增后第N天"

                    HAVING count(*) >= 5
                ) lineup

                LEFT JOIN ta.v_event_41 pay

                    ON cast(
                        pay."#account_id"
                        AS varchar
                    ) = lineup."#account_id"

                   AND pay."$part_event"
                        = 'pay_log'

                   AND pay."domain"
                        = 'release'

                   AND pay."#account_id"
                        IS NOT NULL

                   AND coalesce(
                        try_cast(
                            pay."payment"
                            AS double
                        ),
                        0
                       ) > 0

                   AND date(
                        pay."#event_time"
                       ) >= lineup."创角日期"

                   AND date(
                        pay."#event_time"
                       ) <= date_add(
                            'day',
                            lineup."新增后第N天" - 1,
                            lineup."创角日期"
                        )

                   AND pay."$part_date"
                        >= cast(
                            lineup."创角日期"
                            AS varchar
                        )

                   AND pay."$part_date"
                        <= cast(
                            date_add(
                                'day',
                                lineup."新增后第N天" - 1,
                                lineup."创角日期"
                            )
                            AS varchar
                        )

                GROUP BY
                    lineup."#account_id",
                    lineup."创角日期",
                    lineup."新增后第N天",
                    lineup."最终主线阵容ID",
                    lineup."最终主线阵容"
            ) p
        ) t

        GROUP BY
            t."新增后第N天",
            t."累计付费分层",
            t."分层排序",
            t."最终主线阵容ID",
            t."最终主线阵容"
    ) q
) r

WHERE r."阵容排名" <= 5

ORDER BY
    r."新增后第N天",
    r."分层排序",
    r."阵容排名";