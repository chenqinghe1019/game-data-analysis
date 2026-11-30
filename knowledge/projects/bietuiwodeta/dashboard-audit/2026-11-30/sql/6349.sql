SELECT
    t.reg_date AS "新增日期",
    t.ad_platform AS "媒体平台",
    t.R,

    count(DISTINCT if(login_days=1,nb_open_id,NULL)) AS "新增",

    round(sum(if(pay_days=1,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV1",
    round(sum(if(pay_days<=2,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV2",
    round(sum(if(pay_days<=3,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV3",
    round(sum(if(pay_days<=4,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV4",
    round(sum(if(pay_days<=5,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV5",
    round(sum(if(pay_days<=6,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV6",
    round(sum(if(pay_days<=7,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV7",
    round(sum(if(pay_days<=8,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV8",
    round(sum(if(pay_days<=9,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV9",
    round(sum(if(pay_days<=10,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV10",
    round(sum(if(pay_days<=11,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV11",
    round(sum(if(pay_days<=12,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV12",
    round(sum(if(pay_days<=13,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV13",
    round(sum(if(pay_days<=14,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV14",

    round(sum(if(pay_days<=21,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV21",
    round(sum(if(pay_days<=30,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV30",
    round(sum(if(pay_days<=45,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV45",
    round(sum(if(pay_days<=60,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV60",
    round(sum(if(pay_days<=75,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV75",
    round(sum(if(pay_days<=90,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV90",
    round(sum(if(pay_days<=105,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV105",
    round(sum(if(pay_days<=120,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV120",
    round(sum(if(pay_days<=135,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV135",
    round(sum(if(pay_days<=150,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV150",
    round(sum(if(pay_days<=180,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV180",
    round(sum(if(pay_days<=210,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV210",
    round(sum(if(pay_days<=240,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV240",
    round(sum(if(pay_days<=270,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV270",
    round(sum(if(pay_days<=300,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV300",
    round(sum(if(pay_days<=330,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV330",
    round(sum(if(pay_days<=360,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV360",

    round(sum(if(pay_days<=10000,payment,0))*1.00/nullif(count(DISTINCT if(login_days=1,nb_open_id,NULL)),0),2) AS "LTV终身"

FROM
(
    -- 1. 首日R分层
    SELECT
        reg_date,
        ad_platform,
        nb_open_id,
        login_days,
        pay_days,
        payment,

        CASE
            WHEN first_payment IS NULL OR first_payment <= 0
                THEN 'a_free'

            WHEN first_payment <= 6
                THEN 'b_(0,6]'

            WHEN first_payment <= 30
                THEN 'c_(6,30]'

            WHEN first_payment <= 100
                THEN 'd_(30,100]'

            WHEN first_payment <= 300
                THEN 'e_(100,300]'

            WHEN first_payment <= 500
                THEN 'f_(300,500]'

            WHEN first_payment <= 1000
                THEN 'g_(500,1000]'

            WHEN first_payment > 1000
                THEN 'h_(1000,+)'
        END AS R

    FROM
    (
        -- 2. 账号维度首日累计付费
        SELECT
            a.*,

            round(
                sum(
                    if(
                        pay_days = 1,
                        coalesce(payment, 0),
                        0
                    )
                ) OVER (
                    PARTITION BY nb_open_id
                ),
                2
            ) AS first_payment

        FROM
        (
            -- 3. 登录、付费及用户信息关联
            SELECT
                t_3."#account_id",
                t_4.nb_open_id,
                t_4.ad_platform,

                date(t_4.openid_create_role) AS reg_date,

                t_3.logindate,
                t_3.paydate,

                coalesce(t_3.payment, 0) AS payment,

                date_diff(
                    'day',
                    date(t_4.openid_create_role),
                    date(t_3.logindate)
                ) + 1 AS login_days,

                date_diff(
                    'day',
                    date(t_4.openid_create_role),
                    date(t_3.paydate)
                ) + 1 AS pay_days

            FROM
            (
                -- 4. 每日登录与付费关联
                SELECT
                    t_1."#account_id",
                    t_1.logindate,
                    t_2.paydate,
                    t_2.payment

                FROM
                (
                    -- 每日登录角色去重
                    SELECT
                        "#account_id",
                        "$part_date" AS logindate

                    FROM ta.v_event_51

                    WHERE "$part_event" IN (
                        'active_log',
                        'create_role',
                        'Login',
                        'in_out_log'
                    )

                      AND ${PartDate:date1}

                    GROUP BY
                        "#account_id",
                        "$part_date"

                ) t_1

                LEFT JOIN
                (
                    -- 每日现金付费
                    SELECT
                        "#account_id",
                        "$part_date" AS paydate,

                        round(
                            sum("payment"),
                            2
                        ) AS payment

                    FROM ta.v_event_51

                    WHERE "$part_event" = 'pay_log'

                      AND "payment_method" = '现金购买'

                      AND ${PartDate:date1}

                    GROUP BY
                        "#account_id",
                        "$part_date"

                ) t_2

                    ON t_1."#account_id" = t_2."#account_id"

                   AND t_1.logindate = t_2.paydate

            ) t_3

            INNER JOIN
            (
                -- 5. 角色账号映射、首次创角时间及新增媒体
                SELECT DISTINCT
                    "#account_id",

                    cast("nb_open_id" AS varchar) AS nb_open_id,

                    -- 全历史首次创角时间
                    min("create_role_time") OVER (
                        PARTITION BY "nb_open_id"
                    ) AS openid_create_role,

                    -- 首次创角对应媒体
                    first_value(
                        coalesce(
                            nullif(
                                trim(cast("ad_platform" AS varchar)),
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

                FROM ta.v_user_51

                WHERE "nb_open_id" IS NOT NULL
                  AND "#account_id" IS NOT NULL

            ) t_4

                ON t_3."#account_id" = t_4."#account_id"

            -- 6. 保留原新增日期及媒体筛选
            WHERE date(t_4.openid_create_role)
                  >= DATE '2026-11-16'

              AND date(t_4.openid_create_role)
                  <= CURRENT_DATE

              AND t_4.ad_platform ${Text:text2}

        ) a

    ) b

) t

-- 7. 新增日期、媒体及首日R分层
GROUP BY
    t.reg_date,
    t.ad_platform,
    t.R

ORDER BY
    t.reg_date DESC,
    t.ad_platform,
    t.R