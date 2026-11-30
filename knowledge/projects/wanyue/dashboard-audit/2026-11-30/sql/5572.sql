SELECT 
    row_number() OVER 
    ( 
        ORDER BY 
            t."日期排序", 
            try_cast(t."新增日期" AS date) DESC, 
            t.day_n, 
            t."分层排序", 
            t."首日付费分层", 
            t."关卡ID" 
    ) AS "序号", 

    CASE
        WHEN t."新增日期" = '汇总'
            THEN dr."新增日期范围"
        ELSE t."新增日期"
    END AS "新增日期",

    t."累计天数", 
    t."首日付费分层", 
    t."关卡ID", 
    t."挑战人数", 
    t."通关人数", 
    t."玩家通过占比", 
    t."挑战次数", 
    t."通关次数", 
    t."挑战通过率_次数",

    t."失败玩家数",
    t."失败玩家重复挑战人数",
    t."失败玩家重复挑战率",

    t."上层通关人数", 

    round( 
        t."挑战人数" * 1.0000 
        / nullif(t."上层通关人数", 0), 
        4 
    ) AS "上层通过到本层挑战转化率" 

FROM 
( 
    SELECT 
        q."新增日期", 
        q."日期排序", 
        q."累计天数", 
        q.day_n, 
        q."首日付费分层", 
        q."分层排序", 
        q."关卡ID", 
        q."挑战人数", 
        q."通关人数", 
        q."玩家通过占比", 
        q."挑战次数", 
        q."通关次数", 
        q."挑战通过率_次数",

        q."失败玩家数",
        q."失败玩家重复挑战人数",
        q."失败玩家重复挑战率",

        lag(q."通关人数") OVER 
        ( 
            PARTITION BY 
                q."新增日期", 
                q.day_n, 
                q."首日付费分层" 
            ORDER BY q."关卡ID" 
        ) AS "上层通关人数" 

    FROM 
    ( 
        SELECT 
            CASE 
                WHEN grouping(r."新增日期") = 1 THEN '汇总' 
                ELSE r."新增日期" 
            END AS "新增日期", 

            CASE 
                WHEN grouping(r."新增日期") = 1 THEN 0 
                ELSE 1 
            END AS "日期排序", 

            concat( 
                'D', 
                cast(r.day_n AS varchar), 
                '累计' 
            ) AS "累计天数", 

            r.day_n, 

            CASE 
                WHEN grouping(r.pay_level) = 1 THEN '汇总' 
                ELSE r.pay_level 
            END AS "首日付费分层", 

            CASE 
                WHEN grouping(r.pay_level) = 1 THEN 0 
                ELSE 1 
            END AS "分层排序", 

            r.map_id AS "关卡ID", 

            count(
                DISTINCT r."#account_id"
            ) AS "挑战人数", 

            count(
                DISTINCT CASE 
                    WHEN r.pass_flag = 1 
                    THEN r."#account_id" 
                END
            ) AS "通关人数", 

            round(
                count(
                    DISTINCT CASE 
                        WHEN r.pass_flag = 1 
                        THEN r."#account_id" 
                    END
                ) * 1.0000
                /
                nullif(
                    count(DISTINCT r."#account_id"),
                    0
                ),
                4
            ) AS "玩家通过占比", 

            sum(r.challenge_times) AS "挑战次数", 

            sum(r.pass_times) AS "通关次数", 

            round(
                sum(r.pass_times) * 1.0000
                /
                nullif(
                    sum(r.challenge_times),
                    0
                ),
                4
            ) AS "挑战通过率_次数",

            count(
                DISTINCT CASE
                    WHEN r.fail_flag = 1
                    THEN r."#account_id"
                END
            ) AS "失败玩家数",

            count(
                DISTINCT CASE
                    WHEN r.retry_flag = 1
                    THEN r."#account_id"
                END
            ) AS "失败玩家重复挑战人数",

            round(
                count(
                    DISTINCT CASE
                        WHEN r.retry_flag = 1
                        THEN r."#account_id"
                    END
                ) * 1.0000
                /
                nullif(
                    count(
                        DISTINCT CASE
                            WHEN r.fail_flag = 1
                            THEN r."#account_id"
                        END
                    ),
                    0
                ),
                4
            ) AS "失败玩家重复挑战率"

        FROM 
        ( 
            SELECT 
                m."新增日期", 
                m."#account_id", 
                m.day_n, 
                m.pay_level, 
                lv.map_id, 

                coalesce(
                    element_at(
                        m.challenge_map,
                        lv.map_id
                    ),
                    1
                ) AS challenge_times, 

                CASE 
                    WHEN lv.map_id < m.max_map_id 
                    THEN greatest(
                        coalesce(
                            element_at(
                                m.pass_map,
                                lv.map_id
                            ),
                            0
                        ),
                        1
                    )

                    ELSE coalesce(
                        element_at(
                            m.pass_map,
                            lv.map_id
                        ),
                        0
                    )
                END AS pass_times, 

                CASE 
                    WHEN lv.map_id < m.max_map_id 
                        THEN 1

                    WHEN coalesce(
                        element_at(
                            m.pass_map,
                            lv.map_id
                        ),
                        0
                    ) > 0
                        THEN 1

                    ELSE 0
                END AS pass_flag,

                /* 只看真实关卡记录：
                   挑战次数 > 通关次数 = 至少失败过一次 */
                coalesce(
                    element_at(
                        m.fail_map,
                        lv.map_id
                    ),
                    0
                ) AS fail_flag,

                /* 失败玩家中，同关真实挑战次数 >= 2 */
                coalesce(
                    element_at(
                        m.retry_map,
                        lv.map_id
                    ),
                    0
                ) AS retry_flag

            FROM 
            ( 
                SELECT 
                    a."新增日期", 
                    a."#account_id", 
                    a.day_n, 
                    a.pay_level, 

                    max(a.map_id) AS max_map_id, 

                    map_agg(
                        a.map_id,
                        a.challenge_cnt
                    ) AS challenge_map, 

                    map_agg(
                        a.map_id,
                        a.pass_cnt
                    ) AS pass_map,

                    map_agg(
                        a.map_id,
                        CASE
                            WHEN a.challenge_cnt > a.pass_cnt
                            THEN 1
                            ELSE 0
                        END
                    ) AS fail_map,

                    map_agg(
                        a.map_id,
                        CASE
                            WHEN a.challenge_cnt > a.pass_cnt
                             AND a.challenge_cnt >= 2
                            THEN 1
                            ELSE 0
                        END
                    ) AS retry_map

                FROM 
                ( 
                    SELECT 
                        p."新增日期", 
                        p."#account_id", 
                        p.day_n, 
                        p.pay_level, 
                        e.map_id, 

                        count(1) AS challenge_cnt, 

                        sum(
                            CASE 
                                WHEN e.battle_result = 1 
                                THEN 1 
                                ELSE 0 
                            END
                        ) AS pass_cnt 

                    FROM 
                    ( 
                        SELECT 
                            u."新增日期", 
                            u."#account_id", 
                            d.day_n, 

                            CASE 
                                WHEN coalesce(fp.first_day_pay, 0) = 0 
                                    THEN 'a_free' 

                                WHEN coalesce(fp.first_day_pay, 0) > 0 
                                 AND coalesce(fp.first_day_pay, 0) <= 6 
                                    THEN 'b_(0,6]' 

                                WHEN coalesce(fp.first_day_pay, 0) > 6 
                                 AND coalesce(fp.first_day_pay, 0) <= 30 
                                    THEN 'c_(6,30]' 

                                WHEN coalesce(fp.first_day_pay, 0) > 30 
                                 AND coalesce(fp.first_day_pay, 0) <= 100 
                                    THEN 'd_(30,100]' 

                                WHEN coalesce(fp.first_day_pay, 0) > 100 
                                 AND coalesce(fp.first_day_pay, 0) <= 300 
                                    THEN 'e_(100,300]' 

                                WHEN coalesce(fp.first_day_pay, 0) > 300 
                                 AND coalesce(fp.first_day_pay, 0) <= 500 
                                    THEN 'f_(300,500]' 

                                WHEN coalesce(fp.first_day_pay, 0) > 500 
                                 AND coalesce(fp.first_day_pay, 0) <= 1000 
                                    THEN 'g_(500,1000]' 

                                WHEN coalesce(fp.first_day_pay, 0) > 1000 
                                    THEN 'h_(1000,+)' 
                            END AS pay_level 

                        FROM 
                        ( 
                            SELECT 
                                u0."$part_date" AS "新增日期", 
                                u0."#account_id" 

                            FROM 
                            ( 
                                SELECT 
                                    cast(
                                        date(
                                            from_unixtime(
                                                try_cast(
                                                    "create_role_time" 
                                                    AS double
                                                )
                                            )
                                        )
                                        AS varchar
                                    ) AS "$part_date", 

                                    cast(
                                        "#account_id" 
                                        AS varchar
                                    ) AS "#account_id" 

                                FROM ta.v_user_44 

                                WHERE "domain" = 'release' 
                                  AND "#account_id" IS NOT NULL 
                                  AND "create_role_time" IS NOT NULL 
                            ) u0 

                            WHERE ${PartDate:date1} 

                        ) u 

                        CROSS JOIN UNNEST(
                            sequence(1, 7)
                        ) AS d(day_n) 

                        CROSS JOIN 
                        ( 
                            SELECT 
                                max(
                                    date("$part_date")
                                ) AS observation_end_date 

                            FROM ta.v_event_44 

                            WHERE ${PartDate:date} 
                        ) observation_range 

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
                                        try_cast(
                                            payment AS double
                                        ),
                                        0
                                    ) / 100.0000
                                ) AS first_day_pay 

                            FROM ta.v_event_44 

                            WHERE "$part_event" = 'pay_log' 
                              AND ${PartDate:date1} 
                              AND coalesce(
                                    try_cast(
                                        pay_result AS double
                                    ),
                                    1
                                  ) = 1 
                              AND coalesce(
                                    try_cast(
                                        payment AS double
                                    ),
                                    0
                                  ) > 0 
                              AND "#account_id" IS NOT NULL 

                            GROUP BY 
                                cast(
                                    "#account_id" 
                                    AS varchar
                                ), 
                                "$part_date" 

                        ) fp 

                            ON u."#account_id" = fp."#account_id" 
                           AND u."新增日期" = fp."$part_date" 

                        WHERE date_add(
                                'day', 
                                d.day_n - 1, 
                                date(u."新增日期")
                              ) <= observation_range.observation_end_date 

                    ) p 

                    JOIN 
                    ( 
                        SELECT 
                            cast(
                                "#account_id" 
                                AS varchar
                            ) AS "#account_id", 

                            "$part_date", 

                            cast(
                                try_cast(
                                    map_id AS double
                                ) 
                                AS bigint
                            ) AS map_id, 

                            CASE 
                                WHEN try_cast(
                                    battle_result AS double
                                ) = 1 
                                THEN 1 
                                ELSE 0 
                            END AS battle_result 

                        FROM ta.v_event_44 

                        WHERE "$part_event" = 'battle_result' 
                          AND ${PartDate:date} 
                          AND try_cast(
                                battle_type AS double
                              ) = 20 
                          AND "#account_id" IS NOT NULL 
                          AND try_cast(
                                map_id AS double
                              ) IS NOT NULL 

                    ) e 

                        ON p."#account_id" = e."#account_id" 

                       AND date_diff(
                            'day', 
                            date(p."新增日期"), 
                            date(e."$part_date")
                       ) BETWEEN 0 AND p.day_n - 1 

                    GROUP BY 
                        p."新增日期", 
                        p."#account_id", 
                        p.day_n, 
                        p.pay_level, 
                        e.map_id 

                ) a 

                GROUP BY 
                    a."新增日期", 
                    a."#account_id", 
                    a.day_n, 
                    a.pay_level 

            ) m 

            CROSS JOIN 
            ( 
                SELECT DISTINCT 
                    cast(
                        try_cast(
                            map_id AS double
                        )
                        AS bigint
                    ) AS map_id 

                FROM ta.v_event_44 

                WHERE "$part_event" = 'battle_result' 
                  AND ${PartDate:date} 
                  AND try_cast(
                        battle_type AS double
                      ) = 20 
                  AND try_cast(
                        map_id AS double
                      ) IS NOT NULL 

            ) lv 

            WHERE lv.map_id <= m.max_map_id 

        ) r 

        GROUP BY GROUPING SETS 
        ( 
            ( 
                r."新增日期", 
                r.day_n, 
                r.pay_level, 
                r.map_id 
            ), 
            ( 
                r."新增日期", 
                r.day_n, 
                r.map_id 
            ), 
            ( 
                r.day_n, 
                r.pay_level, 
                r.map_id 
            ), 
            ( 
                r.day_n, 
                r.map_id 
            ) 
        ) 

    ) q 

) t 

CROSS JOIN 
(
    SELECT 
        concat(
            cast(min(date("$part_date")) AS varchar),
            '~',
            cast(max(date("$part_date")) AS varchar)
        ) AS "新增日期范围"

    FROM
    (
        SELECT
            cast(
                date(
                    from_unixtime(
                        try_cast(
                            "create_role_time" AS double
                        )
                    )
                ) AS varchar
            ) AS "$part_date"

        FROM ta.v_user_44

        WHERE "domain" = 'release'
          AND "#account_id" IS NOT NULL
          AND "create_role_time" IS NOT NULL
    ) u0

    WHERE ${PartDate:date1}

) dr

ORDER BY 
    t."日期排序", 
    try_cast(t."新增日期" AS date) DESC, 
    t.day_n, 
    t."分层排序", 
    t."首日付费分层", 
    t."关卡ID"
;