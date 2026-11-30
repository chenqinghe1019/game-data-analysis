SELECT
    x."媒体平台",
    x."创角渠道",
    x."角色id",
    x."角色名",

    round(
        x.role_payment_real,
        2
    ) AS "角色历史累充",

    round(
        x.openid_payment_real,
        2
    ) AS "账号历史累充",

    round(
        x."角色最近一次充值金额",
        2
    ) AS "角色最近一次充值金额",

    x."角色最近一次充值时间",

    x."服务器ID",
    x."是否滚服",
    x."流失天数",
    x."战力",

    round(
        x."首日角色充值金额",
        2
    ) AS "首日角色充值金额",

    x."首日战力",
    x."赛季",

    x."最近7天最常登录IP城市",
    x."最近一次IP城市",

    x."创角时间",
    x."创角最后时间",

    x."账号首次出现时间",
    x."账号最后时间",

    x."星云聚合openid",
    x."渠道openid"

FROM
(
    SELECT
        b.*,

        CASE
            WHEN b.nb_open_id_raw IS NULL
              OR trim(cast(b.nb_open_id_raw AS varchar)) = ''
            THEN b.role_payment_real

            ELSE sum(b.role_payment_real) OVER
            (
                PARTITION BY b.nb_open_id_raw
            )
        END AS openid_payment_real

    FROM
    (
        SELECT

            /*================ 媒体平台 =================*/
            coalesce(
                nullif(
                    trim(cast(a1."ad_platform" AS varchar)),
                    ''
                ),
                '自然量'
            ) AS "媒体平台",


            /*================ 角色信息 =================*/
            coalesce(
                nullif(
                    trim(cast(a1."#account_id" AS varchar)),
                    ''
                ),
                '未获取'
            ) AS "角色id",

            coalesce(
                nullif(
                    trim(cast(a1."nick_name" AS varchar)),
                    ''
                ),
                '未获取'
            ) AS "角色名",


            /*================ 角色付费 =================*/
            coalesce(
                a2.total_payment_real,
                cast(0 AS double)
            ) AS role_payment_real,

            coalesce(
                a2.latest_payment_real,
                cast(0 AS double)
            ) AS "角色最近一次充值金额",

            a2.latest_payment_time AS "角色最近一次充值时间",


            /*================ 区服 =================*/
            coalesce(
                try_cast(a1."region_id" AS bigint),
                cast(-1 AS bigint)
            ) AS "服务器ID",

            CASE
                WHEN try_cast(a1."region_id" AS bigint) IS NULL
                  OR try_cast(a1.active_region_id AS bigint) IS NULL
                THEN '未获取'

                WHEN try_cast(a1.active_region_id AS bigint)
                   = try_cast(a1."region_id" AS bigint)
                THEN '纯新'

                ELSE '滚服'
            END AS "是否滚服",


            /*================ 流失 =================*/
            date_diff(
                'day',
                date(
                    coalesce(
                        a1."latest_online_time",
                        a1.create_time
                    )
                ),
                current_date
            ) AS "流失天数",


            /*================ 战力 =================*/
            coalesce(
                try_cast(a1."fighting_power" AS double),
                cast(0 AS double)
            ) AS "战力",

            coalesce(
                a2.first_day_payment_real,
                cast(0 AS double)
            ) AS "首日角色充值金额",

            coalesce(
                a3.first_day_fighting_power,
                cast(0 AS double)
            ) AS "首日战力",


            /*================ 赛季 =================*/
            coalesce(
                nullif(
                    trim(cast(a1."season" AS varchar)),
                    ''
                ),
                '未获取'
            ) AS "赛季",


            /*================ IP城市 =================*/
            coalesce(
                nullif(
                    trim(cast(a4.frequent_city_7d AS varchar)),
                    ''
                ),
                '未获取'
            ) AS "最近7天最常登录IP城市",

            coalesce(
                nullif(
                    trim(cast(a5.latest_city AS varchar)),
                    ''
                ),
                '未获取'
            ) AS "最近一次IP城市",


            /*================ 创角 =================*/
            a1.create_time AS "创角时间",

            coalesce(
                a1."latest_online_time",
                a1.create_time
            ) AS "创角最后时间",

            coalesce(
                try_cast(a1.reg_channel AS bigint),
                cast(-1 AS bigint)
            ) AS "创角渠道",


            /*================ 账号时间 =================*/
            a1.openid_create_role AS "账号首次出现时间",

            coalesce(
                a1.openid_latest_online_time,
                a1.openid_create_role
            ) AS "账号最后时间",


            /*================ OPENID =================*/
            coalesce(
                nullif(
                    trim(cast(a1."nb_open_id" AS varchar)),
                    ''
                ),
                '未聚合'
            ) AS "星云聚合openid",

            coalesce(
                nullif(
                    trim(cast(a1."open_id" AS varchar)),
                    ''
                ),
                '未获取'
            ) AS "渠道openid",

            if(
                a1."nb_open_id" IS NOT NULL
                AND trim(cast(a1."nb_open_id" AS varchar)) <> '',
                '是',
                '否'
            ) AS "是否聚合nb_open_id",

            /* 原始 nb_open_id，仅用于账号累充计算 */
            a1."nb_open_id" AS nb_open_id_raw

        FROM
        (
            SELECT
                "#account_id",
                "nick_name",
                "region_id",

                /*================ 首次区服 =================*/
                CASE
                    WHEN "nb_open_id" IS NULL
                      OR trim(cast("nb_open_id" AS varchar)) = ''
                    THEN "region_id"

                    ELSE first_value("region_id") OVER
                    (
                        PARTITION BY "nb_open_id"
                        ORDER BY
                            "create_role_time",
                            "#account_id"
                    )
                END AS active_region_id,

                "season",
                "fighting_power",
                "nb_open_id",
                "open_id",

                CASE
                    WHEN "ad_platform" IS NULL
                      OR trim(cast("ad_platform" AS varchar)) = ''
                    THEN '自然量'

                    ELSE cast("ad_platform" AS varchar)
                END AS "ad_platform",

                "create_role_time" AS create_time,
                "latest_online_time",

                /*================ 账号首次出现时间 =================*/
                CASE
                    WHEN "nb_open_id" IS NULL
                      OR trim(cast("nb_open_id" AS varchar)) = ''
                    THEN "create_role_time"

                    ELSE min("create_role_time") OVER
                    (
                        PARTITION BY "nb_open_id"
                    )
                END AS openid_create_role,

                "channel_id" AS reg_channel,

                /*================ 账号最后在线时间 =================*/
                CASE
                    WHEN "nb_open_id" IS NULL
                      OR trim(cast("nb_open_id" AS varchar)) = ''
                    THEN coalesce(
                        "latest_online_time",
                        "create_role_time"
                    )

                    ELSE max(
                        coalesce(
                            "latest_online_time",
                            "create_role_time"
                        )
                    ) OVER
                    (
                        PARTITION BY "nb_open_id"
                    )
                END AS openid_latest_online_time

            FROM ta.v_user_41

            WHERE "domain" = 'release'
              AND date("create_role_time") >= date('2025-12-01')
        ) a1


        /*================ 角色付费 =================*/
        LEFT JOIN
        (
            SELECT
                e."#account_id",

                sum(
                    try_cast(e."payment" AS double) / 100
                ) AS total_payment_real,

                sum(
                    CASE
                        WHEN date(e."#event_time") = date(u.create_role_time)
                        THEN try_cast(e."payment" AS double) / 100
                        ELSE 0
                    END
                ) AS first_day_payment_real,

                max_by(
                    try_cast(e."payment" AS double) / 100,
                    e."#event_time"
                ) AS latest_payment_real,

                max(
                    e."#event_time"
                ) AS latest_payment_time

            FROM ta.v_event_41 e

            INNER JOIN
            (
                SELECT
                    "#account_id",
                    min("create_role_time") AS create_role_time

                FROM ta.v_user_41

                WHERE "domain" = 'release'
                  AND date("create_role_time") >= date('2025-12-01')

                GROUP BY
                    "#account_id"
            ) u
                ON e."#account_id" = u."#account_id"

            WHERE e."$part_date" >= '2025-12-01'
              AND e."$part_event" = 'pay_log'
              AND e."domain" = 'release'
              AND try_cast(e."payment" AS double) > 0

            GROUP BY
                e."#account_id"
        ) a2
            ON a1."#account_id" = a2."#account_id"


        /*================ 首日战力 =================*/
        LEFT JOIN
        (
            SELECT
                e."#account_id",

                max(
                    try_cast(e."after" AS double)
                ) AS first_day_fighting_power

            FROM ta.v_event_41 e

            INNER JOIN
            (
                SELECT
                    "#account_id",
                    min("create_role_time") AS create_role_time

                FROM ta.v_user_41

                WHERE "domain" = 'release'
                  AND date("create_role_time") >= date('2025-12-01')

                GROUP BY
                    "#account_id"
            ) u
                ON e."#account_id" = u."#account_id"

            WHERE e."$part_date" >= '2025-12-01'
              AND e."$part_event" = 'change_power_log'
              AND e."domain" = 'release'
              AND date(e."#event_time") = date(u.create_role_time)
              AND try_cast(e."after" AS double) IS NOT NULL

            GROUP BY
                e."#account_id"
        ) a3
            ON a1."#account_id" = a3."#account_id"


        /*================ 最近7天最常登录城市 =================*/
        LEFT JOIN
        (
            SELECT
                t."#account_id",
                t."#city" AS frequent_city_7d

            FROM
            (
                SELECT
                    s."#account_id",
                    s."#city",
                    s.city_count,
                    s.latest_city_time,

                    row_number() OVER
                    (
                        PARTITION BY s."#account_id"

                        ORDER BY
                            s.city_count DESC,
                            s.latest_city_time DESC,
                            s."#city"
                    ) AS city_rank

                FROM
                (
                    SELECT
                        e."#account_id",
                        e."#city",

                        count(*) AS city_count,

                        max(
                            e."#event_time"
                        ) AS latest_city_time

                    FROM ta.v_event_41 e

                    WHERE e."$part_date" BETWEEN
                          cast(
                              date_add(
                                  'day',
                                  -6,
                                  current_date
                              )
                              AS varchar
                          )
                          AND cast(
                              current_date
                              AS varchar
                          )

                      AND e."$part_event" IN
                      (
                          'ta_mg_show',
                          'ta_mg_hide'
                      )

                      AND e."domain" = 'release'

                      AND e."#city" IS NOT NULL
                      AND trim(cast(e."#city" AS varchar)) <> ''

                    GROUP BY
                        e."#account_id",
                        e."#city"
                ) s
            ) t

            WHERE t.city_rank = 1
        ) a4
            ON a1."#account_id" = a4."#account_id"


        /*================ 最近一次城市 =================*/
        LEFT JOIN
        (
            SELECT
                e."#account_id",

                max_by(
                    e."#city",
                    e."#event_time"
                ) AS latest_city

            FROM ta.v_event_41 e

            WHERE e."$part_date" >= '2025-12-01'

              AND e."$part_event" IN
              (
                  'ta_mg_show',
                  'ta_mg_hide'
              )

              AND e."domain" = 'release'

              AND e."#city" IS NOT NULL
              AND trim(cast(e."#city" AS varchar)) <> ''

            GROUP BY
                e."#account_id"
        ) a5
            ON a1."#account_id" = a5."#account_id"

    ) b
) x


WHERE x."角色id"${Text:text1}

  AND x."创角渠道"${Number:number2}

  AND x."服务器ID"${Number:number3}

  AND date(x."创角时间")${Time:time4}

  AND x."渠道openid"${Text:text5}

  AND x."是否聚合nb_open_id"${Text:text6}

  AND x."角色名"${Text:text7}

  AND x.role_payment_real${Number:number8}

  AND x.openid_payment_real${Number:number9}

  AND x."媒体平台"${Text:text10}


ORDER BY
    x."服务器ID" DESC,
    x.role_payment_real DESC