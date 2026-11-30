SELECT
    row_number() OVER (
        ORDER BY
            r.is_total DESC,
            coalesce(cfg."name", r.product_id),
            r.product_id
    ) AS "序号",

    CASE
        WHEN r.is_total = 1 THEN '汇总'
        ELSE r.product_id
    END AS "礼包ID",

    CASE
        WHEN r.is_total = 1 THEN '汇总'
        ELSE coalesce(
            cfg."name",
            concat('未配置礼包_', r.product_id)
        )
    END AS "礼包名称",

    r.ltv[1]  AS "D1",
    r.ltv[2]  AS "D2",
    r.ltv[3]  AS "D3",
    r.ltv[4]  AS "D4",
    r.ltv[5]  AS "D5",
    r.ltv[6]  AS "D6",
    r.ltv[7]  AS "D7",
    r.ltv[8]  AS "D8",
    r.ltv[9]  AS "D9",
    r.ltv[10] AS "D10",
    r.ltv[11] AS "D11",
    r.ltv[12] AS "D12",
    r.ltv[13] AS "D13",
    r.ltv[14] AS "D14",
    r.ltv[15] AS "D15",
    r.ltv[16] AS "D16",
    r.ltv[17] AS "D17",
    r.ltv[18] AS "D18",
    r.ltv[19] AS "D19",
    r.ltv[20] AS "D20",
    r.ltv[21] AS "D21",
    r.ltv[22] AS "D22",
    r.ltv[23] AS "D23",
    r.ltv[24] AS "D24",
    r.ltv[25] AS "D25",
    r.ltv[26] AS "D26",
    r.ltv[27] AS "D27",
    r.ltv[28] AS "D28",
    r.ltv[29] AS "D29",
    r.ltv[30] AS "D30",
    r.ltv[31] AS "D31",
    r.ltv[32] AS "D32",
    r.ltv[33] AS "D33",
    r.ltv[34] AS "D34",
    r.ltv[35] AS "D35",
    r.ltv[36] AS "D36",
    r.ltv[37] AS "D37",
    r.ltv[38] AS "D38",
    r.ltv[39] AS "D39",
    r.ltv[40] AS "D40",
    r.ltv[41] AS "D41",
    r.ltv[42] AS "D42",
    r.ltv[43] AS "D43",
    r.ltv[44] AS "D44",
    r.ltv[45] AS "D45",
    r.ltv[46] AS "D46",
    r.ltv[47] AS "D47",
    r.ltv[48] AS "D48",
    r.ltv[49] AS "D49",
    r.ltv[50] AS "D50",
    r.ltv[51] AS "D51",
    r.ltv[52] AS "D52",
    r.ltv[53] AS "D53",
    r.ltv[54] AS "D54",
    r.ltv[55] AS "D55",
    r.ltv[56] AS "D56",
    r.ltv[57] AS "D57",
    r.ltv[58] AS "D58",
    r.ltv[59] AS "D59",
    r.ltv[60] AS "D60"

FROM (
    SELECT
        m.is_total,
        m.product_id,

        -- 已成熟但礼包无付费，补0
        -- 未成熟或未选择的新增天数，保留NULL
        transform(
            sequence(1, 60),
            n -> CASE
                WHEN element_at(m.total_map, n) IS NOT NULL
                THEN cast(
                    round(
                        coalesce(
                            element_at(m.ltv_map, n),
                            0.0
                        ),
                        4
                    ) AS decimal(18, 4)
                )
                ELSE cast(NULL AS decimal(18, 4))
            END
        ) AS ltv

    FROM (
        SELECT
            a.*,

            max_by(
                a.ltv_map,
                a.is_total
            ) OVER () AS total_map

        FROM (
            SELECT
                x.is_total,
                x.product_id,

                map_agg(
                    x.days,
                    x.cumulative_pay * 1.0000
                    / nullif(x.mature_users, 0)
                ) AS ltv_map

            FROM (
                SELECT
                    g.*,

                    -- 每个新增天数的全体成熟新增人数
                    max(
                        CASE
                            WHEN g.is_total = 1
                            THEN g.user_count
                        END
                    ) OVER (
                        PARTITION BY g.days
                    ) AS mature_users

                FROM (
                    SELECT
                        ud.days,

                        grouping(
                            p.product_id
                        ) AS is_total,

                        p.product_id,

                        count(
                            DISTINCT ud."#account_id"
                        ) AS user_count,

                        sum(
                            coalesce(p.pay_amount, 0)
                        ) AS cumulative_pay

                    FROM (
                        -- 1. 正式服新增角色及成熟新增天数
                        SELECT
                            c."#account_id",
                            c.create_date,
                            n.days,

                            date_add(
                                'day',
                                n.days - 1,
                                c.create_date
                            ) AS target_date

                        FROM (
                            SELECT
                                u."#account_id",
                                u.create_date

                            FROM (
                                SELECT
                                    f.*,

                                    cast(
                                        f.create_date
                                        AS varchar
                                    ) AS "$part_date"

                                FROM (
                                    SELECT
                                        cast(
                                            "#account_id"
                                            AS varchar
                                        ) AS "#account_id",

                                        min(create_date)
                                            AS create_date,

                                        min_by(
                                            ad_platform,
                                            create_date
                                        ) AS ad_platform

                                    FROM (
                                        SELECT
                                            "#account_id",

                                            coalesce(
                                                date(
                                                    try_cast(
                                                        cast(
                                                            "create_role_time"
                                                            AS varchar
                                                        )
                                                        AS timestamp
                                                    )
                                                ),
                                                date(
                                                    from_unixtime(
                                                        try_cast(
                                                            cast(
                                                                "create_role_time"
                                                                AS varchar
                                                            )
                                                            AS double
                                                        )
                                                    )
                                                )
                                            ) AS create_date,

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
                                            ) AS ad_platform

                                        FROM ta.v_user_44

                                        WHERE "domain" = 'release'
                                          AND "#account_id" IS NOT NULL
                                          AND "create_role_time" IS NOT NULL
                                    ) raw_user

                                    WHERE create_date IS NOT NULL

                                    GROUP BY 1
                                ) f
                            ) u

                            WHERE ${PartDate:date}
                              AND cast(
                                    u.ad_platform AS varchar
                                  ) ${Text:text}
                        ) c

                        CROSS JOIN UNNEST(
                            sequence(1, 60)
                        ) AS n(days)

                        WHERE n.days ${Number:number6}

                          AND date_add(
                                'day',
                                n.days - 1,
                                c.create_date
                              ) < current_date
                    ) ud

                    LEFT JOIN (
                        -- 2. 角色、日期、礼包粒度的付费金额
                        SELECT
                            cast(
                                e."#account_id"
                                AS varchar
                            ) AS "#account_id",

                            date(
                                e."#event_time"
                            ) AS event_date,

                            date(
                                e."$part_date"
                            ) AS part_date,

                            coalesce(
                                cast(
                                    try_cast(
                                        e."product_id"
                                        AS bigint
                                    )
                                    AS varchar
                                ),
                                nullif(
                                    trim(
                                        cast(
                                            e."product_id"
                                            AS varchar
                                        )
                                    ),
                                    ''
                                ),
                                '未获取ID'
                            ) AS product_id,

                            sum(
                                coalesce(
                                    try_cast(
                                        e."payment"
                                        AS double
                                    ),
                                    0
                                )
                            ) / 100.0000 AS pay_amount

                        FROM ta.v_event_44 e

                        CROSS JOIN (
                            -- 3. 根据新增日期延展事件扫描范围
                            SELECT
                                min(d.create_date)
                                    AS min_create_date,

                                least(
                                    date_add(
                                        'day',
                                        59,
                                        max(d.create_date)
                                    ),
                                    date_add(
                                        'day',
                                        -1,
                                        current_date
                                    )
                                ) AS max_event_date

                            FROM (
                                SELECT
                                    v.create_date,

                                    cast(
                                        v.create_date
                                        AS varchar
                                    ) AS "$part_date"

                                FROM (
                                    SELECT
                                        coalesce(
                                            date(
                                                try_cast(
                                                    cast(
                                                        "create_role_time"
                                                        AS varchar
                                                    )
                                                    AS timestamp
                                                )
                                            ),
                                            date(
                                                from_unixtime(
                                                    try_cast(
                                                        cast(
                                                            "create_role_time"
                                                            AS varchar
                                                        )
                                                        AS double
                                                    )
                                                )
                                            )
                                        ) AS create_date

                                    FROM ta.v_user_44

                                    WHERE "domain" = 'release'
                                      AND "#account_id" IS NOT NULL
                                      AND "create_role_time" IS NOT NULL
                                ) v

                                WHERE v.create_date IS NOT NULL
                            ) d

                            WHERE ${PartDate:date}
                        ) event_range

                        WHERE e."$part_event" = 'pay_log'
                          AND e."#account_id" IS NOT NULL
                          AND e."#event_time" IS NOT NULL
                          AND e."$part_date" IS NOT NULL

                          AND e."$part_date" BETWEEN
                                cast(
                                    event_range.min_create_date
                                    AS varchar
                                )
                                AND
                                cast(
                                    event_range.max_event_date
                                    AS varchar
                                )

                          AND date(
                                e."#event_time"
                              ) BETWEEN
                                event_range.min_create_date
                                AND
                                event_range.max_event_date

                          AND coalesce(
                                try_cast(
                                    e."payment"
                                    AS double
                                ),
                                0
                              ) > 0

                        GROUP BY 1, 2, 3, 4
                    ) p

                        ON p."#account_id" = ud."#account_id"

                       AND p.event_date BETWEEN
                            ud.create_date
                            AND ud.target_date

                       AND p.part_date BETWEEN
                            ud.create_date
                            AND least(
                                date_add(
                                    'day',
                                    59,
                                    ud.create_date
                                ),
                                date_add(
                                    'day',
                                    -1,
                                    current_date
                                )
                            )

                    -- 4. 各礼包累计流水及整体汇总
                    GROUP BY GROUPING SETS (
                        (
                            ud.days,
                            p.product_id
                        ),
                        (
                            ud.days
                        )
                    )
                ) g
            ) x

            WHERE x.is_total = 1
               OR x.product_id IS NOT NULL

            GROUP BY
                x.is_total,
                x.product_id
        ) a
    ) m
) r

-- 5. 关联弯月礼包配置
LEFT JOIN (
    SELECT
        coalesce(
            cast(
                try_cast(
                    "product_id"
                    AS bigint
                )
                AS varchar
            ),
            trim(
                cast(
                    "product_id"
                    AS varchar
                )
            )
        ) AS product_id,

        max(
            nullif(
                trim(
                    cast("name" AS varchar)
                ),
                ''
            )
        ) AS "name"

    FROM ta_ext.product_id_44

    WHERE "product_id" IS NOT NULL

    GROUP BY 1
) cfg

    ON r.product_id = cfg.product_id
   AND r.is_total = 0

ORDER BY
    r.is_total DESC,
    coalesce(cfg."name", r.product_id),
    r.product_id