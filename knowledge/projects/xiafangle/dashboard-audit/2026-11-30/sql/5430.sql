SELECT 
    row_number() OVER ( 
        ORDER BY q."分层排序" 
    ) AS "序号", 
 
    q."VIP层级（活动开始前）", 
    q."活动活跃人数", 
    q."活动参与人数", 
 
    round( 
        q."活动参与人数" * 1.0000 
        / nullif(q."活动活跃人数", 0), 
        4 
    ) AS "活动参与率", 
 
    q."活动付费人数", 
 
    round( 
        q."活动付费人数" * 1.0000 
        / nullif(q."活动参与人数", 0), 
        4 
    ) AS "活动付费率", 
 
    round( 
        q."活动付费金额", 
        2 
    ) AS "活动付费金额", 
 
    round( 
        q."活动付费金额" * 1.0000 
        / nullif(q."活动活跃人数", 0), 
        2 
    ) AS "活动ARPU", 
 
    round( 
        q."活动付费金额" * 1.0000 
        / nullif(q."活动付费人数", 0), 
        2 
    ) AS "活动ARPPU" 
 
FROM 
( 
    SELECT 
        CASE 
            WHEN grouping(p."VIP层级") = 1 
                THEN '汇总' 
            ELSE p."VIP层级" 
        END AS "VIP层级（活动开始前）", 
 
        CASE 
            WHEN grouping(p."VIP层级") = 1 
                THEN 0 
            ELSE p."分层排序" 
        END AS "分层排序", 
 
        count(*) AS "活动活跃人数", 
 
        sum( 
            CASE 
                WHEN p."是否参与活动" = 1 
                    THEN 1 
                ELSE 0 
            END 
        ) AS "活动参与人数", 
 
        sum( 
            CASE 
                WHEN p."是否参与活动" = 1 
                 AND p."活动付费金额" > 0 
                    THEN 1 
                ELSE 0 
            END 
        ) AS "活动付费人数", 
 
        sum( 
            CASE 
                WHEN p."是否参与活动" = 1 
                    THEN p."活动付费金额" 
                ELSE 0 
            END 
        ) AS "活动付费金额" 
 
    FROM 
    ( 
        SELECT 
            y."#account_id", 
 
            CASE 
                WHEN coalesce(
                    y."活动开始前VIP等级", 
                    0
                ) BETWEEN 0 AND 3 
                    THEN 'a.V0-V3' 
 
                WHEN coalesce(
                    y."活动开始前VIP等级", 
                    0
                ) BETWEEN 4 AND 6 
                    THEN 'b.V4-V6' 
 
                WHEN coalesce(
                    y."活动开始前VIP等级", 
                    0
                ) BETWEEN 7 AND 9 
                    THEN 'c.V7-V9' 
 
                ELSE 'd.V10+' 
            END AS "VIP层级", 
 
            CASE 
                WHEN coalesce(
                    y."活动开始前VIP等级", 
                    0
                ) BETWEEN 0 AND 3 
                    THEN 1 
 
                WHEN coalesce(
                    y."活动开始前VIP等级", 
                    0
                ) BETWEEN 4 AND 6 
                    THEN 2 
 
                WHEN coalesce(
                    y."活动开始前VIP等级", 
                    0
                ) BETWEEN 7 AND 9 
                    THEN 3 
 
                ELSE 4 
            END AS "分层排序", 
 
            y."是否参与活动", 
            y."活动付费金额" 
 
        FROM 
        ( 
            SELECT 
                x."#account_id", 
                x."是否参与活动", 
                x."活动付费金额", 
 
                max( 
                    try_cast( 
                        vip_e."after" 
                        AS bigint 
                    ) 
                ) AS "活动开始前VIP等级" 
 
            FROM 
            ( 
                SELECT 
                    active_user."#account_id", 
                    active_user."开服日期", 
                    active_user."活动开始时间", 
 
                    max( 
                        CASE 
                            WHEN e."$part_event" = 'item_log'
                             AND regexp_like(
                                    coalesce(
                                        cast(
                                            e."item_name"
                                            AS varchar
                                        ),
                                        ''
                                    ),
                                    '${Selector:selector4}'
                                 )
                                THEN 1 
                            ELSE 0 
                        END 
                    ) AS "是否参与活动", 
 
                    sum( 
                        CASE 
                            WHEN e."$part_event" = 'pay_log' 
                             AND product_cfg."product_id" IS NOT NULL 
                                THEN 
                                ( 
                                    coalesce( 
                                        try_cast(
                                            e."payment" 
                                            AS double
                                        ), 
                                        0 
                                    ) 
                                    + 
                                    coalesce( 
                                        try_cast(
                                            e."token_payment" 
                                            AS double
                                        ), 
                                        0 
                                    ) 
                                ) / 100.0000 
                            ELSE 0 
                        END 
                    ) AS "活动付费金额" 
 
                FROM 
                ( 
                    SELECT DISTINCT 
                        cast(
                            a."#account_id" 
                            AS varchar
                        ) AS "#account_id", 
 
                        date(
                            u."server_open_time"
                        ) AS "开服日期", 
 
                        cast( 
                            date_add( 
                                'day', 
                                activity_param."活动开始天数" - 1, 
                                season_start."赛季开始日期"
                            ) AS timestamp 
                        ) AS "活动开始时间", 
 
                        cast( 
                            date_add( 
                                'day', 
                                activity_param."活动结束天数", 
                                season_start."赛季开始日期"
                            ) AS timestamp 
                        ) AS "活动结束时间" 
 
                    FROM 
                    ( 
                        SELECT 
                            "#account_id", 
                            "#event_time", 
 
                            try_cast(
                                "region_id" 
                                AS bigint
                            ) AS "region_id", 
 
                            try_cast(
                                "season" 
                                AS bigint
                            ) AS "season" 
 
                        FROM ta.v_event_41 

                        CROSS JOIN
                        (
                            SELECT
                                transform(
                                    regexp_extract_all(
                                        '${Selector:selector3}',
                                        '[0-9]+'
                                    ),
                                    x -> try_cast(
                                        x 
                                        AS bigint
                                    )
                                ) AS "赛季列表"
                        ) season_param
 
                        WHERE ${PartDate:date2} 
 
                          AND "domain" = 'release' 
 
                          AND "$part_event" = 'in_out_log' 
 
                          AND "#account_id" IS NOT NULL 
 
                          AND "region_id" IS NOT NULL 
 
                          AND "season" IS NOT NULL 
 
                          AND contains(
                                season_param."赛季列表",
                                try_cast(
                                    "season"
                                    AS bigint
                                )
                              )
                    ) a 
 
                    INNER JOIN ta.v_user_41 u 
 
                        ON cast(
                            a."#account_id" 
                            AS varchar
                           )
                           =
                           cast(
                            u."#account_id" 
                            AS varchar
                           ) 
 
                    INNER JOIN 
                    ( 
                        SELECT 
                            try_cast(
                                s0."region_id" 
                                AS bigint
                            ) AS "region_id", 
 
                            try_cast(
                                s0."season" 
                                AS bigint
                            ) AS "season", 
 
                            min(
                                date(
                                    s0."#event_time"
                                )
                            ) AS "赛季开始日期" 
 
                        FROM ta.v_event_41 s0 
 
                        CROSS JOIN 
                        ( 
                            SELECT 
                                max(
                                    cast(
                                        d0."$part_date" 
                                        AS date
                                    )
                                ) AS "统计结束日期" 
 
                            FROM 
                            ( 
                                SELECT 
                                    "$part_date" 
 
                                FROM ta.v_event_41 
 
                                WHERE ${PartDate:date2} 
                            ) d0 
                        ) season_stats 

                        CROSS JOIN
                        (
                            SELECT
                                transform(
                                    regexp_extract_all(
                                        '${Selector:selector3}',
                                        '[0-9]+'
                                    ),
                                    x -> try_cast(
                                        x 
                                        AS bigint
                                    )
                                ) AS "赛季列表"
                        ) season_param
 
                        WHERE s0."$part_date" 
                                  <= cast(
                                      season_stats."统计结束日期" 
                                      AS varchar
                                  ) 
 
                          AND s0."domain" = 'release' 
 
                          AND s0."$part_event" = 'in_out_log' 
 
                          AND s0."region_id" IS NOT NULL 
 
                          AND s0."season" IS NOT NULL 
 
                          AND contains(
                                season_param."赛季列表",
                                try_cast(
                                    s0."season"
                                    AS bigint
                                )
                              )
 
                        GROUP BY 
                            1, 
                            2 
                    ) season_start 
 
                        ON a."region_id" 
                            = season_start."region_id" 
 
                       AND a."season" 
                            = season_start."season" 
 
                    CROSS JOIN 
                    ( 
                        SELECT 
                            try_cast(
                                regexp_extract(
                                    '${Selector:selector2}',
                                    '(?i)between *([0-9]+) *and *([0-9]+)',
                                    1
                                )
                                AS bigint
                            ) AS "活动开始天数",

                            try_cast(
                                regexp_extract(
                                    '${Selector:selector2}',
                                    '(?i)between *([0-9]+) *and *([0-9]+)',
                                    2
                                )
                                AS bigint
                            ) AS "活动结束天数"
                    ) activity_param 
 
                    CROSS JOIN 
                    ( 
                        SELECT 
                            min(
                                cast(
                                    d."$part_date" 
                                    AS date
                                )
                            ) AS "统计开始日期", 
 
                            max(
                                cast(
                                    d."$part_date" 
                                    AS date
                                )
                            ) AS "统计结束日期" 
 
                        FROM 
                        ( 
                            SELECT 
                                "$part_date" 
 
                            FROM ta.v_event_41 
 
                            WHERE ${PartDate:date2} 
                        ) d 
                    ) stats_period 
 
                    WHERE u."domain" = 'release' 
 
                      AND u."server_open_time" IS NOT NULL 
 
                      AND activity_param."活动开始天数" 
                            IS NOT NULL

                      AND activity_param."活动结束天数" 
                            IS NOT NULL
 
                      AND date_add( 
                            'day', 
                            activity_param."活动开始天数" - 1, 
                            season_start."赛季开始日期"
                          ) >= stats_period."统计开始日期" 
 
                      AND date_add( 
                            'day', 
                            activity_param."活动结束天数" - 1, 
                            season_start."赛季开始日期"
                          ) <= stats_period."统计结束日期" 
 
                      AND date_diff( 
                            'day', 
                            season_start."赛季开始日期", 
                            date(
                                a."#event_time"
                            )
                          ) + 1
                          BETWEEN activity_param."活动开始天数"
                              AND activity_param."活动结束天数"
 
                ) active_user 
 
                LEFT JOIN 
                ( 
                    SELECT 
                        cast(
                            e0."#account_id" 
                            AS varchar
                        ) AS "#account_id", 
 
                        e0."$part_event", 
                        e0."#event_time",
                        e0."item_name", 
                        e0."product_id", 
                        e0."product_name", 
                        e0."payment", 
                        e0."token_payment" 
 
                    FROM ta.v_event_41 e0 
 
                    WHERE ${PartDate:date2} 
 
                      AND e0."domain" = 'release' 
 
                      AND e0."#account_id" IS NOT NULL 
 
                      AND 
                      ( 
                          ( 
                              e0."$part_event" = 'item_log'

                              AND regexp_like(
                                    coalesce(
                                        cast(
                                            e0."item_name"
                                            AS varchar
                                        ),
                                        ''
                                    ),
                                    '${Selector:selector4}'
                                  )
                          ) 
 
                          OR 
 
                          ( 
                              e0."$part_event" = 'pay_log' 
 
                              AND 
                              ( 
                                  coalesce( 
                                      try_cast(
                                          e0."payment" 
                                          AS double
                                      ), 
                                      0 
                                  ) > 0 
 
                                  OR 
 
                                  coalesce( 
                                      try_cast(
                                          e0."token_payment" 
                                          AS double
                                      ), 
                                      0 
                                  ) > 0 
                              ) 
                          ) 
                      ) 
 
                ) e 
 
                    ON e."#account_id" 
                        = active_user."#account_id" 
 
                   AND e."#event_time" 
                        >= active_user."活动开始时间" 
 
                   AND e."#event_time" 
                        < active_user."活动结束时间" 
 
                LEFT JOIN 
                ( 
                    SELECT 
                        try_cast(
                            "product_id" 
                            AS bigint
                        ) AS "product_id", 
 
                        cast(
                            "product_name" 
                            AS varchar
                        ) AS "product_name" 
 
                    FROM ta_ext.product_id_name_41 
 
                    WHERE "product_id" IS NOT NULL 
 
                      AND "product_name" IS NOT NULL 
 
                      AND regexp_like( 
                            coalesce( 
                                cast(
                                    "product_type_two" 
                                    AS varchar
                                ), 
                                '' 
                            ), 
                            '${Selector:selector1}' 
                      ) 
 
                    GROUP BY 
                        1, 
                        2 
 
                ) product_cfg 
 
                    ON e."$part_event" = 'pay_log' 
 
                   AND try_cast( 
                        e."product_id" 
                        AS bigint 
                       ) = product_cfg."product_id" 
 
                   AND cast( 
                        e."product_name" 
                        AS varchar 
                       ) = product_cfg."product_name" 
 
                GROUP BY 
                    1, 
                    2, 
                    3 
 
            ) x 
 
            LEFT JOIN ta.v_event_41 vip_e 
 
                ON cast(
                    vip_e."#account_id" 
                    AS varchar
                   ) = x."#account_id" 
 
               AND vip_e."$part_event" = 'vip_change_log' 
 
               AND vip_e."domain" = 'release' 
 
               AND vip_e."#event_time" 
                    < x."活动开始时间" 
 
               AND vip_e."$part_date" 
                    BETWEEN cast( 
                        x."开服日期" 
                        AS varchar 
                    ) 
                    AND cast( 
                        date_add( 
                            'day', 
                            -1, 
                            date(
                                x."活动开始时间"
                            ) 
                        ) AS varchar 
                    ) 
 
            GROUP BY 
                1, 
                2, 
                3 
 
        ) y 
 
    ) p 
 
    GROUP BY GROUPING SETS 
    ( 
        ( 
            p."VIP层级", 
            p."分层排序" 
        ), 
        () 
    ) 
 
) q 
 
ORDER BY 
    q."分层排序"