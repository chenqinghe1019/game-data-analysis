SELECT
    x."活跃时间",
    x."DAU",

    CASE
        WHEN date_add('day', 1, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(
            if(
                x."DAU" = 0,
                0,
                round(x."2留人数" * 100.00 / x."DAU", 2)
            ) AS varchar
        ) || '%'
    END "2留",

    CASE
        WHEN date_add('day', 2, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."3留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "3留",

    CASE
        WHEN date_add('day', 3, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."4留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "4留",

    CASE
        WHEN date_add('day', 4, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."5留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "5留",

    CASE
        WHEN date_add('day', 5, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."6留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "6留",

    CASE
        WHEN date_add('day', 6, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."7留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "7留",

    CASE
        WHEN date_add('day', 7, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."8留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "8留",

    CASE
        WHEN date_add('day', 8, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."9留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "9留",

    CASE
        WHEN date_add('day', 9, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."10留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "10留",

    CASE
        WHEN date_add('day', 10, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."11留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "11留",

    CASE
        WHEN date_add('day', 11, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."12留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "12留",

    CASE
        WHEN date_add('day', 12, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."13留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "13留",

    CASE
        WHEN date_add('day', 13, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."14留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "14留",

    CASE
        WHEN date_add('day', 20, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."21留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "21留",

    CASE
        WHEN date_add('day', 29, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."30留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "30留",

    CASE
        WHEN date_add('day', 44, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."45留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "45留",

    CASE
        WHEN date_add('day', 59, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."60留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "60留",

    CASE
        WHEN date_add('day', 74, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."75留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "75留",

    CASE
        WHEN date_add('day', 89, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."90留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "90留",

    CASE
        WHEN date_add('day', 104, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."105留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "105留",

    CASE
        WHEN date_add('day', 119, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."120留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "120留",

    CASE
        WHEN date_add('day', 134, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."135留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "135留",

    CASE
        WHEN date_add('day', 149, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."150留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "150留",

    CASE
        WHEN date_add('day', 179, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."180留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "180留",

    CASE
        WHEN date_add('day', 364, x."活跃时间") <= date_add('day', -1, current_date)
        THEN cast(if(x."DAU" = 0, 0, round(x."365留人数" * 100.00 / x."DAU", 2)) AS varchar) || '%'
    END "365留"

FROM
(
    SELECT
        date(logindate_1) "活跃时间",

        count(
            DISTINCT if(
                days = 1,
                player_identity,
                NULL
            )
        ) "DAU",

        count(DISTINCT if(days = 2, player_identity, NULL)) "2留人数",
        count(DISTINCT if(days = 3, player_identity, NULL)) "3留人数",
        count(DISTINCT if(days = 4, player_identity, NULL)) "4留人数",
        count(DISTINCT if(days = 5, player_identity, NULL)) "5留人数",
        count(DISTINCT if(days = 6, player_identity, NULL)) "6留人数",
        count(DISTINCT if(days = 7, player_identity, NULL)) "7留人数",
        count(DISTINCT if(days = 8, player_identity, NULL)) "8留人数",
        count(DISTINCT if(days = 9, player_identity, NULL)) "9留人数",
        count(DISTINCT if(days = 10, player_identity, NULL)) "10留人数",
        count(DISTINCT if(days = 11, player_identity, NULL)) "11留人数",
        count(DISTINCT if(days = 12, player_identity, NULL)) "12留人数",
        count(DISTINCT if(days = 13, player_identity, NULL)) "13留人数",
        count(DISTINCT if(days = 14, player_identity, NULL)) "14留人数",
        count(DISTINCT if(days = 21, player_identity, NULL)) "21留人数",
        count(DISTINCT if(days = 30, player_identity, NULL)) "30留人数",
        count(DISTINCT if(days = 45, player_identity, NULL)) "45留人数",
        count(DISTINCT if(days = 60, player_identity, NULL)) "60留人数",
        count(DISTINCT if(days = 75, player_identity, NULL)) "75留人数",
        count(DISTINCT if(days = 90, player_identity, NULL)) "90留人数",
        count(DISTINCT if(days = 105, player_identity, NULL)) "105留人数",
        count(DISTINCT if(days = 120, player_identity, NULL)) "120留人数",
        count(DISTINCT if(days = 135, player_identity, NULL)) "135留人数",
        count(DISTINCT if(days = 150, player_identity, NULL)) "150留人数",
        count(DISTINCT if(days = 180, player_identity, NULL)) "180留人数",
        count(DISTINCT if(days = 365, player_identity, NULL)) "365留人数"

    FROM
    (
        SELECT
            a.player_identity,
            a.logindate logindate_1,
            b.logindate logindate_2,

            date_diff(
                'day',
                date(a.logindate),
                date(b.logindate)
            ) + 1 days

        FROM
        (
            /* =========================================================
               起始活跃日 cohort

               只在这里使用 ${PartDate:date7}
               ========================================================= */
            SELECT
                u.player_identity,
                u.active_channel,
                u."ad_platform",
                e.logindate

            FROM
            (
                SELECT
                    "#account_id",
                    "$part_date" logindate

                FROM ta.v_event_41

                WHERE
                    "$part_event" = 'in_out_log'

                    AND ${PartDate:date7}

                    AND "domain" = 'release'

                    AND "#account_id" IS NOT NULL

                GROUP BY
                    "#account_id",
                    "$part_date"

            ) e

            INNER JOIN
            (
                /* =====================================================
                   角色 → 玩家身份 + 玩家最早来源属性

                   下方了跨角色身份：
                   nb_open_id

                   nb_open_id 为空时回退 #account_id，
                   避免 NULL 玩家被整体丢失
                   ===================================================== */
                SELECT
                    m."#account_id",
                    m.player_identity,
                    d.active_channel,
                    d."ad_platform"

                FROM
                (
                    SELECT
                        "#account_id",

                        coalesce(
                            nullif(
                                trim(
                                    cast(
                                        "nb_open_id" AS varchar
                                    )
                                ),
                                ''
                            ),
                            cast(
                                "#account_id" AS varchar
                            )
                        ) player_identity

                    FROM ta.v_user_41

                    WHERE
                        "domain" = 'release'

                        AND "#account_id" IS NOT NULL

                ) m

                INNER JOIN
                (
                    SELECT
                        player_identity,

                        min_by(
                            cast(
                                "channel_id" AS varchar
                            ),
                            "create_role_time"
                        ) active_channel,

                        min_by(
                            coalesce(
                                nullif(
                                    trim(
                                        cast(
                                            "ad_platform" AS varchar
                                        )
                                    ),
                                    ''
                                ),
                                '自然量'
                            ),
                            "create_role_time"
                        ) "ad_platform"

                    FROM
                    (
                        SELECT
                            coalesce(
                                nullif(
                                    trim(
                                        cast(
                                            "nb_open_id" AS varchar
                                        )
                                    ),
                                    ''
                                ),
                                cast(
                                    "#account_id" AS varchar
                                )
                            ) player_identity,

                            "create_role_time",
                            "channel_id",
                            "ad_platform"

                        FROM ta.v_user_41

                        WHERE
                            "domain" = 'release'

                            AND "#account_id" IS NOT NULL

                            AND "create_role_time" IS NOT NULL

                    ) u0

                    GROUP BY
                        player_identity

                ) d

                    ON m.player_identity = d.player_identity

            ) u

                ON e."#account_id" = u."#account_id"

            WHERE
                u."ad_platform"${Text:text6}

                AND u.active_channel${Text:text5}

            GROUP BY
                u.player_identity,
                u.active_channel,
                u."ad_platform",
                e.logindate

        ) a

        LEFT JOIN
        (
            /* =========================================================
               后续实际活跃

               这里不能继续套 ${PartDate:date7}，
               否则长期留存会被起始日期筛选截断。

               从下方了正式数据起点持续扫描到昨天。
               ========================================================= */
            SELECT
                u.player_identity,
                e.logindate

            FROM
            (
                SELECT
                    "#account_id",
                    "$part_date" logindate

                FROM ta.v_event_41

                WHERE
                    "$part_event" = 'in_out_log'

                    AND "$part_date" >= '2025-10-16'

                    AND date("$part_date")
                        <= date_add(
                            'day',
                            -1,
                            current_date
                        )

                    AND "domain" = 'release'

                    AND "#account_id" IS NOT NULL

                GROUP BY
                    "#account_id",
                    "$part_date"

            ) e

            INNER JOIN
            (
                SELECT
                    "#account_id",

                    coalesce(
                        nullif(
                            trim(
                                cast(
                                    "nb_open_id" AS varchar
                                )
                            ),
                            ''
                        ),
                        cast(
                            "#account_id" AS varchar
                        )
                    ) player_identity

                FROM ta.v_user_41

                WHERE
                    "domain" = 'release'

                    AND "#account_id" IS NOT NULL

            ) u

                ON e."#account_id" = u."#account_id"

            GROUP BY
                u.player_identity,
                e.logindate

        ) b

            ON a.player_identity = b.player_identity

            AND date_diff(
                'day',
                date(a.logindate),
                date(b.logindate)
            ) BETWEEN 0 AND 364

    )

    GROUP BY
        date(logindate_1)

) x

ORDER BY
    x."活跃时间" DESC
;