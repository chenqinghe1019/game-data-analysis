SELECT
    t.reg_date AS "新增时间",
    t.ad_platform AS "媒体平台",

    CASE
        WHEN t.node_id = -2 THEN '新增'
        WHEN t.node_id = -1 THEN '进入1-1'
        WHEN t.node_id = -3 THEN '最终通关'
        ELSE concat(
            '肉鸽',
            cast(t.node_id AS varchar),
            '次'
        )
    END AS "节点名称",

    t.user_count AS "节点人数",

    CASE
        WHEN t.node_id = -2 THEN NULL
        WHEN t.node_id = -3 THEN t.start_users
        ELSE t.prev_users
    END AS "上一节点人数",

    cast(
        round(
            t.user_count * 1.0000
            / nullif(
                CASE
                    WHEN t.node_id = -2 THEN NULL
                    WHEN t.node_id = -3 THEN t.start_users
                    ELSE t.prev_users
                END,
                0
            ),
            4
        ) AS decimal(18, 4)
    ) AS "节点转化率",

    cast(
        round(
            t.user_count * 1.0000
            / nullif(t.new_users, 0),
            4
        ) AS decimal(18, 4)
    ) AS "整体转化率",

    t.pass_users AS "最终通关人数",

    cast(
        round(
            t.pass_users * 1.0000
            / nullif(
                CASE
                    WHEN t.node_id = -3 THEN t.start_users
                    ELSE t.user_count
                END,
                0
            ),
            4
        ) AS decimal(18, 4)
    ) AS "最终通关率"

FROM (
    SELECT
        s.*,

        max(
            CASE
                WHEN s.node_id = -2
                THEN s.user_count
            END
        ) OVER (
            PARTITION BY
                s.reg_date,
                s.is_total,
                s.ad_platform
        ) AS new_users,

        max(
            CASE
                WHEN s.node_id = -1
                THEN s.user_count
            END
        ) OVER (
            PARTITION BY
                s.reg_date,
                s.is_total,
                s.ad_platform
        ) AS start_users,

        lag(s.user_count) OVER (
            PARTITION BY
                s.reg_date,
                s.is_total,
                s.ad_platform
            ORDER BY
                s.node_sort
        ) AS prev_users

    FROM (
        SELECT
            g.reg_date,

            CASE
                WHEN grouping(g.ad_platform) = 1
                THEN '汇总'
                ELSE g.ad_platform
            END AS ad_platform,

            grouping(g.ad_platform) AS is_total,

            g.node_id,

            CASE
                WHEN g.node_id = -3 THEN 999999999
                ELSE g.node_id
            END AS node_sort,

            count_if(
                g.node_hit = 1
            ) AS user_count,

            count_if(
                g.node_hit = 1
                AND g.is_start = 1
                AND g.is_pass = 1
            ) AS pass_users

        FROM (
            -- 1. 生成累计转化节点
            SELECT
                p.reg_date,
                p.ad_platform,
                p."nb_open_id",
                p.is_start,
                p.is_pass,
                n.node_id,

                CASE
                    WHEN n.node_id = -2
                    THEN 1

                    WHEN n.node_id = -1
                     AND p.is_start = 1
                    THEN 1

                    WHEN n.node_id = -3
                     AND p.is_start = 1
                     AND p.is_pass = 1
                    THEN 1

                    WHEN n.node_id >= 0
                     AND p.is_start = 1
                     AND p.max_rogue_count >= n.node_id
                    THEN 1

                    ELSE 0
                END AS node_hit

            FROM (
                SELECT
                    a.*,

                    max(
                        a.max_rogue_count
                    ) OVER (
                        PARTITION BY a.reg_date
                    ) AS max_count

                FROM (
                    -- 2. 玩家维度聚合
                    SELECT
                        u.reg_date,
                        u.ad_platform,
                        u."nb_open_id",

                        max(
                            coalesce(e.is_login, 0)
                        ) AS is_login,

                        max(
                            coalesce(e.is_start, 0)
                        ) AS is_start,

                        max(
                            coalesce(e.is_pass, 0)
                        ) AS is_pass,

                        -- 玩家首日单场最大肉鸽次数
                        coalesce(
                            max(
                                CASE
                                    WHEN e.is_start = 1
                                     AND e.battle_uid IS NOT NULL
                                    THEN e.rogue_count
                                END
                            ),
                            0
                        ) AS max_rogue_count

                    FROM (
                        -- 3. 首次创角及媒体归属
                        SELECT DISTINCT
                            f."#account_id",
                            f."nb_open_id",
                            f.reg_date,
                            f.ad_platform

                        FROM (
                            SELECT
                                cast(
                                    "#account_id" AS varchar
                                ) AS "#account_id",

                                cast(
                                    "nb_open_id" AS varchar
                                ) AS "nb_open_id",

                                date(
                                    min(
                                        from_unixtime(
                                            "create_role_time"
                                        )
                                    ) OVER (
                                        PARTITION BY "nb_open_id"
                                    )
                                ) AS reg_date,

                                first_value(
                                    coalesce(
                                        nullif(
                                            trim(
                                                cast(
                                                    "ad_platform"
                                                    AS varchar
                                                )
                                            ),
                                            ''
                                        ),
                                        '自然量'
                                    )
                                ) OVER (
                                    PARTITION BY "nb_open_id"
                                    ORDER BY
                                        "create_role_time",
                                        "#account_id"
                                ) AS ad_platform

                            FROM ta.v_user_44

                            WHERE "domain" = 'release'
                              AND "nb_open_id" IS NOT NULL
                              AND "#account_id" IS NOT NULL
                              AND "create_role_time" IS NOT NULL
                        ) f

                        WHERE f.reg_date ${Time:time2}

                          AND cast(
                                f.ad_platform AS varchar
                              ) ${Text:text3}

                          AND f.reg_date < current_date
                    ) u

                    LEFT JOIN (
                        -- 4. 单场战斗聚合
                        SELECT
                            cast(
                                "#account_id" AS varchar
                            ) AS "#account_id",

                            date(
                                "$part_date"
                            ) AS event_date,

                            nullif(
                                trim(
                                    cast(
                                        "battle_uid" AS varchar
                                    )
                                ),
                                ''
                            ) AS battle_uid,

                            -- 登录行为
                            max(
                                CASE
                                    WHEN "$part_event" IN (
                                        'ta_app_start',
                                        'ta_app_end',
                                        'active_log',
                                        'in_out_log'
                                    )
                                    THEN 1
                                    ELSE 0
                                END
                            ) AS is_login,

                            -- 进入1-1
                            max(
                                CASE
                                    WHEN "$part_event" = 'battle_start'
                                     AND try_cast(
                                            "map_id" AS bigint
                                         ) = 10001
                                    THEN 1
                                    ELSE 0
                                END
                            ) AS is_start,

                            -- 1-1成功通关
                            -- 修正：当前实际结果为win
                            max(
                                CASE
                                    WHEN "$part_event" = 'battle_result'
                                     AND try_cast(
                                            "map_id" AS bigint
                                         ) = 10001

                                     AND lower(
                                            trim(
                                                cast(
                                                    "battle_result"
                                                    AS varchar
                                                )
                                            )
                                         ) = 'win'

                                    THEN 1
                                    ELSE 0
                                END
                            ) AS is_pass,

                            -- 单场肉鸽弹出次数
                            count(
                                DISTINCT CASE
                                    WHEN "$part_event" = 'rogue_skill_show'
                                     AND try_cast(
                                            "map_id" AS bigint
                                         ) = 10001
                                    THEN "#event_time"
                                END
                            ) AS rogue_count

                        FROM ta.v_event_44

                        WHERE "$part_event" IN (
                                'ta_app_start',
                                'ta_app_end',
                                'active_log',
                                'in_out_log',
                                'battle_start',
                                'battle_result',
                                'rogue_skill_show'
                              )

                          AND "#account_id" IS NOT NULL

                          AND date(
                                "$part_date"
                              ) ${Time:time1}

                          AND (
                                "$part_event" IN (
                                    'ta_app_start',
                                    'ta_app_end',
                                    'active_log',
                                    'in_out_log'
                                )

                                OR try_cast(
                                    "map_id" AS bigint
                                ) = 10001
                              )

                        GROUP BY 1, 2, 3
                    ) e

                        ON u."#account_id" = e."#account_id"

                       AND u.reg_date = e.event_date

                    GROUP BY
                        u.reg_date,
                        u.ad_platform,
                        u."nb_open_id"
                ) a

                WHERE a.is_login = 1
            ) p

            CROSS JOIN UNNEST(
                concat(
                    ARRAY[
                        cast(-2 AS bigint),
                        cast(-1 AS bigint)
                    ],

                    sequence(
                        cast(0 AS bigint),
                        p.max_count
                    ),

                    ARRAY[
                        cast(-3 AS bigint)
                    ]
                )
            ) AS n(node_id)
        ) g

        -- 5. 媒体明细及媒体汇总
        GROUP BY GROUPING SETS (
            (
                g.reg_date,
                g.ad_platform,
                g.node_id
            ),
            (
                g.reg_date,
                g.node_id
            )
        )
    ) s
) t

ORDER BY
    t.reg_date DESC,
    t.is_total DESC,
    t.ad_platform,
    t.node_sort