SELECT
    CASE
        WHEN q."赛季" = -1 THEN '未获取'
        ELSE concat('S', cast(q."赛季" AS varchar))
    END AS "赛季",

    q."VIP等级分层",

    q."roleid" AS "英雄ID",

    CASE
        WHEN q."roleid" = 5031 THEN '萱萱'
        WHEN q."roleid" = 4031 THEN '雅典娜'
        ELSE coalesce(
            hero."heroname",
            cast(q."roleid" AS varchar)
        )
    END AS "英雄名称",

    q."上阵场次",
    total_battle."总战斗场次",
    q."角色数",

    q."上阵场次" * 1.0000
    / nullif(
        total_battle."总战斗场次",
        0
    ) AS "上阵率"

FROM
(
    SELECT
        coalesce(
            user_info."season",
            -1
        ) AS "赛季",

        CASE
            WHEN coalesce(vip."VIP等级", 0) BETWEEN 0 AND 3
                THEN 'a.V0-V3'
            WHEN coalesce(vip."VIP等级", 0) BETWEEN 4 AND 6
                THEN 'b.V4-V6'
            WHEN coalesce(vip."VIP等级", 0) BETWEEN 7 AND 9
                THEN 'c.V7-V9'
            ELSE 'd.V10+'
        END AS "VIP等级分层",

        battle."roleid",

        count(
            DISTINCT row(
                cast(
                    battle."#account_id"
                    AS varchar
                ),
                cast(
                    battle."battle_uid"
                    AS varchar
                )
            )
        ) AS "上阵场次",

        count(
            DISTINCT battle."#account_id"
        ) AS "角色数"

    FROM
    (
        SELECT
            a."#account_id",
            a."$part_date",
            a."#event_time",
            a."battle_uid",

            t."roleid"

        FROM ta.v_event_41 a

        CROSS JOIN UNNEST(
            transform(
                a."battle_array",
                x -> cast(
                    row(
                        x.roleid
                    )
                    AS row(
                        roleid bigint
                    )
                )
            )
        ) WITH ORDINALITY
        AS t(
            "roleid",
            "hero_index"
        )

        WHERE a."$part_event" = 'battle_star'

          AND a."battle_type" <> 8

          AND a."battle_uid" IS NOT NULL

          AND date(
                a."$part_date"
              ) >= date '2025-12-19'

          AND a."#event_time"
                >= timestamp '2025-12-19 11:53:00'

          AND ${PartDate:date1}
    ) battle

    LEFT JOIN
    (
        SELECT
            cast(
                u."#account_id"
                AS varchar
            ) AS "#account_id",

            try_cast(
                u."season"
                AS bigint
            ) AS "season"

        FROM ta.v_user_41 u

        WHERE u."domain" = 'release'
    ) user_info

        ON cast(
            battle."#account_id"
            AS varchar
        ) = user_info."#account_id"

    LEFT JOIN
    (
        SELECT
            battle_day."#account_id",
            battle_day."战斗日期",

            coalesce(
                max_by(
                    try_cast(
                        vip_event."after"
                        AS bigint
                    ),
                    vip_event."#event_time"
                ),
                0
            ) AS "VIP等级"

        FROM
        (
            SELECT DISTINCT
                cast(
                    e."#account_id"
                    AS varchar
                ) AS "#account_id",

                date(
                    e."$part_date"
                ) AS "战斗日期"

            FROM ta.v_event_41 e

            WHERE e."$part_event" = 'battle_star'

              AND e."battle_type" <> 8

              AND e."battle_uid" IS NOT NULL

              AND date(
                    e."$part_date"
                  ) >= date '2025-12-19'

              AND e."#event_time"
                    >= timestamp '2025-12-19 11:53:00'

              AND ${PartDate:date1}

              AND e."#account_id" IS NOT NULL
        ) battle_day

        LEFT JOIN
        (
            SELECT
                cast(
                    v."#account_id"
                    AS varchar
                ) AS "#account_id",

                v."#event_time",
                v."after"

            FROM ta.v_event_41 v

            WHERE v."$part_event" = 'vip_change_log'

              AND v."domain" = 'release'

              AND v."$part_date" >= '2023-10-01'

              AND v."$part_date"
                    <= cast(
                        current_date
                        AS varchar
                    )

              AND v."#account_id" IS NOT NULL

              AND try_cast(
                    v."after"
                    AS bigint
                  ) IS NOT NULL
        ) vip_event

            ON battle_day."#account_id"
                = vip_event."#account_id"

           AND vip_event."#event_time"
                < cast(
                    date_add(
                        'day',
                        1,
                        battle_day."战斗日期"
                    )
                    AS timestamp
                )

        GROUP BY
            1,
            2
    ) vip

        ON cast(
            battle."#account_id"
            AS varchar
        ) = vip."#account_id"

       AND date(
            battle."$part_date"
           ) = vip."战斗日期"

    GROUP BY
        coalesce(
            user_info."season",
            -1
        ),

        CASE
            WHEN coalesce(vip."VIP等级", 0) BETWEEN 0 AND 3
                THEN 'a.V0-V3'
            WHEN coalesce(vip."VIP等级", 0) BETWEEN 4 AND 6
                THEN 'b.V4-V6'
            WHEN coalesce(vip."VIP等级", 0) BETWEEN 7 AND 9
                THEN 'c.V7-V9'
            ELSE 'd.V10+'
        END,

        battle."roleid"
) q

LEFT JOIN
(
    SELECT
        coalesce(
            user_info."season",
            -1
        ) AS "赛季",

        CASE
            WHEN coalesce(vip."VIP等级", 0) BETWEEN 0 AND 3
                THEN 'a.V0-V3'
            WHEN coalesce(vip."VIP等级", 0) BETWEEN 4 AND 6
                THEN 'b.V4-V6'
            WHEN coalesce(vip."VIP等级", 0) BETWEEN 7 AND 9
                THEN 'c.V7-V9'
            ELSE 'd.V10+'
        END AS "VIP等级分层",

        count(
            DISTINCT row(
                cast(
                    battle."#account_id"
                    AS varchar
                ),
                cast(
                    battle."battle_uid"
                    AS varchar
                )
            )
        ) AS "总战斗场次"

    FROM
    (
        SELECT
            a."#account_id",
            a."$part_date",
            a."#event_time",
            a."battle_uid"

        FROM ta.v_event_41 a

        WHERE a."$part_event" = 'battle_star'

          AND a."battle_type" <> 8

          AND a."battle_uid" IS NOT NULL

          AND date(
                a."$part_date"
              ) >= date '2025-12-19'

          AND a."#event_time"
                >= timestamp '2025-12-19 11:53:00'

          AND ${PartDate:date1}

          AND a."#account_id" IS NOT NULL
    ) battle

    LEFT JOIN
    (
        SELECT
            cast(
                u."#account_id"
                AS varchar
            ) AS "#account_id",

            try_cast(
                u."season"
                AS bigint
            ) AS "season"

        FROM ta.v_user_41 u

        WHERE u."domain" = 'release'
    ) user_info

        ON cast(
            battle."#account_id"
            AS varchar
        ) = user_info."#account_id"

    LEFT JOIN
    (
        SELECT
            battle_day."#account_id",
            battle_day."战斗日期",

            coalesce(
                max_by(
                    try_cast(
                        vip_event."after"
                        AS bigint
                    ),
                    vip_event."#event_time"
                ),
                0
            ) AS "VIP等级"

        FROM
        (
            SELECT DISTINCT
                cast(
                    e."#account_id"
                    AS varchar
                ) AS "#account_id",

                date(
                    e."$part_date"
                ) AS "战斗日期"

            FROM ta.v_event_41 e

            WHERE e."$part_event" = 'battle_star'

              AND e."battle_type" <> 8

              AND e."battle_uid" IS NOT NULL

              AND date(
                    e."$part_date"
                  ) >= date '2025-12-19'

              AND e."#event_time"
                    >= timestamp '2025-12-19 11:53:00'

              AND ${PartDate:date1}

              AND e."#account_id" IS NOT NULL
        ) battle_day

        LEFT JOIN
        (
            SELECT
                cast(
                    v."#account_id"
                    AS varchar
                ) AS "#account_id",

                v."#event_time",
                v."after"

            FROM ta.v_event_41 v

            WHERE v."$part_event" = 'vip_change_log'

              AND v."domain" = 'release'

              AND v."$part_date" >= '2023-10-01'

              AND v."$part_date"
                    <= cast(
                        current_date
                        AS varchar
                    )

              AND v."#account_id" IS NOT NULL

              AND try_cast(
                    v."after"
                    AS bigint
                  ) IS NOT NULL
        ) vip_event

            ON battle_day."#account_id"
                = vip_event."#account_id"

           AND vip_event."#event_time"
                < cast(
                    date_add(
                        'day',
                        1,
                        battle_day."战斗日期"
                    )
                    AS timestamp
                )

        GROUP BY
            1,
            2
    ) vip

        ON cast(
            battle."#account_id"
            AS varchar
        ) = vip."#account_id"

       AND date(
            battle."$part_date"
           ) = vip."战斗日期"

    GROUP BY
        coalesce(
            user_info."season",
            -1
        ),

        CASE
            WHEN coalesce(vip."VIP等级", 0) BETWEEN 0 AND 3
                THEN 'a.V0-V3'
            WHEN coalesce(vip."VIP等级", 0) BETWEEN 4 AND 6
                THEN 'b.V4-V6'
            WHEN coalesce(vip."VIP等级", 0) BETWEEN 7 AND 9
                THEN 'c.V7-V9'
            ELSE 'd.V10+'
        END
) total_battle

    ON q."赛季"
        = total_battle."赛季"

   AND q."VIP等级分层"
        = total_battle."VIP等级分层"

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

    WHERE "heroid" IS NOT NULL

    GROUP BY 1
) hero

    ON q."roleid"
        = hero."heroid"

ORDER BY
    q."赛季",
    q."VIP等级分层",
    q."上阵场次" DESC,
    q."roleid"