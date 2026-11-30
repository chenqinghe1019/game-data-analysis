SELECT
    "$part_date",
    activedays_lv,
    count(DISTINCT "#account_id") DAU,
    round(
        sum(
            coalesce(payment, 0)
        ),
        2
    ) payment

FROM
(
    SELECT
        a."#account_id",
        a."$part_date",

        coalesce(
            p.payment,
            0
        ) payment,

        date_diff(
            'day',
            date(b.openid_create_role),
            date(a."$part_date")
        ) + 1 login_days,

        CASE
            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 = 1
                THEN 'a_新增玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 2 AND 7
                THEN 'b_活跃2~7天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 8 AND 14
                THEN 'c_活跃8~14天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 15 AND 21
                THEN 'd_活跃15~21天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 22 AND 30
                THEN 'e_活跃22~30天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 31 AND 45
                THEN 'f_活跃31~45天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 46 AND 60
                THEN 'g_活跃46~60天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 61 AND 90
                THEN 'h_活跃61~90天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 91 AND 120
                THEN 'i_活跃91~120天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 121 AND 150
                THEN 'j_活跃121~150天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 151 AND 180
                THEN 'k_活跃151~180天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 181 AND 210
                THEN 'l_活跃181~210天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 211 AND 240
                THEN 'm_活跃211~240天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 241 AND 270
                THEN 'n_活跃241~270天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 271 AND 300
                THEN 'o_活跃271~300天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 301 AND 330
                THEN 'p_活跃301~330天玩家'

            WHEN date_diff(
                'day',
                date(b.openid_create_role),
                date(a."$part_date")
            ) + 1 BETWEEN 331 AND 360
                THEN 'q_活跃331~360天玩家'
        END activedays_lv

    FROM
    (
        /* =========================================================
           下方了活跃

           DAU严格以 in_out_log 判断
           ========================================================= */
        SELECT
            "#account_id",
            "$part_date"

        FROM ta.v_event_41

        WHERE
            "$part_event" = 'in_out_log'

            AND ${PartDate:date1}

            AND date("$part_date") <= current_date

            AND "domain" = 'release'

            AND "#account_id" IS NOT NULL

        GROUP BY
            "#account_id",
            "$part_date"

    ) a

    /* =============================================================
       当天付费

       下方了：
       payment单位为分
       /100转元

       不套用步步的：
       change_reason = 1
       pay_result = 1
       ============================================================= */
    LEFT JOIN
    (
        SELECT
            "#account_id",
            "$part_date",

            sum(
                "payment"
            ) / 100.0 payment

        FROM ta.v_event_41

        WHERE
            "$part_event" = 'pay_log'

            AND ${PartDate:date1}

            AND date("$part_date") <= current_date

            AND "domain" = 'release'

            AND "#account_id" IS NOT NULL

            AND "payment" > 0

        GROUP BY
            "#account_id",
            "$part_date"

    ) p

        ON a."#account_id" = p."#account_id"

        AND a."$part_date" = p."$part_date"


    /* =============================================================
       玩家生命周期起点

       下方了 create_role_time 已经是 timestamp
       不使用 from_unixtime

       生命周期沿用原步步逻辑：
       按同一 nb_open_id 最早创角时间作为生命周期起点
       ============================================================= */
    INNER JOIN
    (
        SELECT
            "#account_id",

            min(
                "create_role_time"
            ) OVER
            (
                PARTITION BY "nb_open_id"
            ) openid_create_role

        FROM ta.v_user_41

        WHERE
            "#reg_time" IS NOT NULL

            AND "domain" = 'release'

            AND "nb_open_id" IS NOT NULL

            AND "create_role_time" IS NOT NULL

    ) b

        ON a."#account_id" = b."#account_id"

)

WHERE
    activedays_lv IS NOT NULL

GROUP BY
    "$part_date",
    activedays_lv

ORDER BY
    "$part_date",
    activedays_lv
;