SELECT
    CASE
        WHEN t.is_total = 1 THEN '汇总'
        ELSE cast(t.reg_date AS varchar)
    END AS "新增日期",

    CASE
        WHEN t.is_month_card = 1 THEN '购买月卡'
        ELSE '未购买月卡'
    END AS "付费类型",

    max(t.pay_users) AS "首日付费人数",

    max(CASE WHEN t.days = 2 THEN t.retention_rate END) AS "D2留存率",
    max(CASE WHEN t.days = 3 THEN t.retention_rate END) AS "D3留存率",
    max(CASE WHEN t.days = 4 THEN t.retention_rate END) AS "D4留存率",
    max(CASE WHEN t.days = 5 THEN t.retention_rate END) AS "D5留存率",
    max(CASE WHEN t.days = 6 THEN t.retention_rate END) AS "D6留存率",
    max(CASE WHEN t.days = 7 THEN t.retention_rate END) AS "D7留存率",
    max(CASE WHEN t.days = 8 THEN t.retention_rate END) AS "D8留存率",
    max(CASE WHEN t.days = 9 THEN t.retention_rate END) AS "D9留存率",
    max(CASE WHEN t.days = 10 THEN t.retention_rate END) AS "D10留存率",
    max(CASE WHEN t.days = 11 THEN t.retention_rate END) AS "D11留存率",
    max(CASE WHEN t.days = 12 THEN t.retention_rate END) AS "D12留存率",
    max(CASE WHEN t.days = 13 THEN t.retention_rate END) AS "D13留存率",
    max(CASE WHEN t.days = 14 THEN t.retention_rate END) AS "D14留存率",
    max(CASE WHEN t.days = 15 THEN t.retention_rate END) AS "D15留存率",
    max(CASE WHEN t.days = 16 THEN t.retention_rate END) AS "D16留存率",
    max(CASE WHEN t.days = 17 THEN t.retention_rate END) AS "D17留存率",
    max(CASE WHEN t.days = 18 THEN t.retention_rate END) AS "D18留存率",
    max(CASE WHEN t.days = 19 THEN t.retention_rate END) AS "D19留存率",
    max(CASE WHEN t.days = 20 THEN t.retention_rate END) AS "D20留存率",
    max(CASE WHEN t.days = 21 THEN t.retention_rate END) AS "D21留存率",
    max(CASE WHEN t.days = 22 THEN t.retention_rate END) AS "D22留存率",
    max(CASE WHEN t.days = 23 THEN t.retention_rate END) AS "D23留存率",
    max(CASE WHEN t.days = 24 THEN t.retention_rate END) AS "D24留存率",
    max(CASE WHEN t.days = 25 THEN t.retention_rate END) AS "D25留存率",
    max(CASE WHEN t.days = 26 THEN t.retention_rate END) AS "D26留存率",
    max(CASE WHEN t.days = 27 THEN t.retention_rate END) AS "D27留存率",
    max(CASE WHEN t.days = 28 THEN t.retention_rate END) AS "D28留存率",
    max(CASE WHEN t.days = 29 THEN t.retention_rate END) AS "D29留存率",
    max(CASE WHEN t.days = 30 THEN t.retention_rate END) AS "D30留存率"

FROM (
    -- 1. 计算各新增日期及汇总的留存率
    SELECT
        g.reg_date,
        g.is_total,
        g.is_month_card,
        g.days,
        g.pay_users,

        cast(
            round(
                g.active_users * 1.0000
                / nullif(g.mature_users, 0),
                4
            ) AS decimal(18, 4)
        ) AS retention_rate

    FROM (
        SELECT
            p.reg_date,

            grouping(p.reg_date) AS is_total,

            p.is_month_card,
            n.days,

            -- 首日付费人数，不受留存成熟度影响
            count(*) AS pay_users,

            -- 对应新增天数的成熟首日付费人数
            count_if(
                date_add(
                    'day',
                    n.days - 1,
                    p.reg_date
                ) < current_date
            ) AS mature_users,

            -- 对应新增天数的留存人数
            count_if(
                date_add(
                    'day',
                    n.days - 1,
                    p.reg_date
                ) < current_date

                AND contains(
                    p.active_days,
                    n.days
                )
            ) AS active_users

        FROM (
            -- 2. 仅保留首日付费玩家
            SELECT
                a."nb_open_id",
                a.reg_date,
                a.is_month_card,

                coalesce(
                    a.active_days,
                    cast(ARRAY[] AS ARRAY(bigint))
                ) AS active_days

            FROM (
                -- 3. 聚合至nb_open_id维度
                SELECT
                    u."nb_open_id",
                    u.reg_date,

                    -- 首日是否付费
                    max(
                        CASE
                            WHEN e.event_date = u.reg_date
                             AND e.is_pay = 1
                            THEN 1
                            ELSE 0
                        END
                    ) AS is_first_day_pay,

                    -- 首日是否购买月卡
                    max(
                        CASE
                            WHEN e.event_date = u.reg_date
                             AND e.is_month_card = 1
                            THEN 1
                            ELSE 0
                        END
                    ) AS is_month_card,

                    -- 玩家活跃新增天数集合
                    array_agg(
                        DISTINCT date_diff(
                            'day',
                            u.reg_date,
                            e.event_date
                        ) + 1
                    ) FILTER (
                        WHERE e.is_active = 1
                    ) AS active_days

                FROM (
                    -- 4. 全历史首次创角
                    SELECT DISTINCT
                        f."#account_id",
                        f."nb_open_id",
                        f.reg_date

                    FROM (
                        SELECT
                            r.*,

                            cast(
                                r.reg_date AS varchar
                            ) AS "$part_date"

                        FROM (
                            SELECT
                                cast(
                                    "#account_id" AS varchar
                                ) AS "#account_id",

                                cast(
                                    "nb_open_id" AS varchar
                                ) AS "nb_open_id",

                                min(
                                    date(
                                        from_unixtime(
                                            "create_role_time"
                                        )
                                    )
                                ) OVER (
                                    PARTITION BY "nb_open_id"
                                ) AS reg_date

                            FROM ta.v_user_44

                            WHERE "domain" = 'release'
                              AND "#account_id" IS NOT NULL
                              AND "nb_open_id" IS NOT NULL
                              AND "create_role_time" IS NOT NULL
                        ) r
                    ) f

                    -- 新增日期筛选
                    WHERE ${PartDate:date1}

                      AND f.reg_date < current_date
                ) u

                INNER JOIN (
                    -- 5. 角色每日付费及活跃行为
                    SELECT
                        cast(
                            e."#account_id" AS varchar
                        ) AS "#account_id",

                        e."$part_date",

                        date(
                            e."$part_date"
                        ) AS event_date,

                        -- 是否付费
                        max(
                            CASE
                                WHEN e."$part_event" = 'pay_log'
                                 AND try_cast(
                                        e."payment" AS double
                                     ) > 0
                                THEN 1
                                ELSE 0
                            END
                        ) AS is_pay,

                        -- 是否购买月卡
                        max(
                            CASE
                                WHEN e."$part_event" = 'pay_log'

                                 AND try_cast(
                                        e."payment" AS double
                                     ) > 0

                                 AND try_cast(
                                        e."product_id" AS bigint
                                     ) = 36

                                THEN 1
                                ELSE 0
                            END
                        ) AS is_month_card,

                        -- 是否活跃
                        max(
                            CASE
                                WHEN e."$part_event" = 'in_out_log'
                                THEN 1
                                ELSE 0
                            END
                        ) AS is_active

                    FROM ta.v_event_44 e

                    WHERE e."$part_event" IN (
                            'pay_log',
                            'in_out_log'
                          )

                      AND e."#account_id" IS NOT NULL
                      AND e."$part_date" IS NOT NULL

                      AND e."$part_date" <
                          cast(current_date AS varchar)

                    GROUP BY 1, 2, 3
                ) e

                    ON u."#account_id" = e."#account_id"

                   -- 自动延展至新增后30天
                   AND e."$part_date" BETWEEN
                        cast(u.reg_date AS varchar)

                        AND cast(
                            least(
                                date_add(
                                    'day',
                                    29,
                                    u.reg_date
                                ),
                                date_add(
                                    'day',
                                    -1,
                                    current_date
                                )
                            ) AS varchar
                        )

                GROUP BY
                    u."nb_open_id",
                    u.reg_date
            ) a

            WHERE a.is_first_day_pay = 1
        ) p

        -- 6. 展开D2-D30，仅用于内部计算
        CROSS JOIN UNNEST(
            sequence(
                cast(2 AS bigint),
                cast(30 AS bigint)
            )
        ) AS n(days)

        -- 7. 新增日期明细及新增日期汇总
        GROUP BY GROUPING SETS (
            (
                p.reg_date,
                p.is_month_card,
                n.days
            ),
            (
                p.is_month_card,
                n.days
            )
        )
    ) g
) t

GROUP BY
    t.reg_date,
    t.is_total,
    t.is_month_card

ORDER BY
    t.is_total DESC,
    t.reg_date DESC,
    t.is_month_card DESC