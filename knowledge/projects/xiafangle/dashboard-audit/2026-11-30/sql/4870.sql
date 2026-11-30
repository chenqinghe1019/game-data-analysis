SELECT 
    firstday_payment_R,
    active_days,
    paixu,
    "product_id",
    "product_name",
    "product_type",
    payment,
    "角色数",
    "付费人数",
    "付费金额",
    CASE 
        WHEN "分层付费金额" = 0 THEN 0
        ELSE round("付费金额" * 1.0000 / "分层付费金额", 4)
    END AS "分层内付费金额占比",
    CASE 
        WHEN "分层付费人数" = 0 THEN 0
        ELSE round("付费人数" * 1.0000 / "分层付费人数", 4)
    END AS "分层内付费人数占比"
FROM
(
    SELECT 
        firstday_payment_R,
        active_days,
        paixu,
        "product_id",
        "product_name",
        "product_type",
        payment,
        "汇总排序",
        "角色数",
        "付费人数",
        "付费金额",
        sum("付费金额") OVER (
            PARTITION BY firstday_payment_R, active_days
        ) AS "分层付费金额",
        sum("付费人数分母贡献") OVER (
            PARTITION BY firstday_payment_R, active_days
        ) AS "分层付费人数"
    FROM
    (
        SELECT 
            CASE 
                WHEN GROUPING(firstday_payment_R) = 1 THEN '汇总'
                ELSE firstday_payment_R
            END AS firstday_payment_R,
            active_days,
            paixu,
            CAST("product_id" AS varchar) AS "product_id",
            CAST("product_name" AS varchar) AS "product_name",
            CAST("product_type" AS varchar) AS "product_type",
            payment,
            CASE 
                WHEN GROUPING(firstday_payment_R) = 1 THEN 1
                ELSE 0
            END AS "汇总排序",
            count(DISTINCT "#account_id") AS "角色数",
            count(DISTINCT CASE WHEN payment > 0 THEN "#account_id" END) AS "付费人数",
            round(COALESCE(sum(payment), 0), 2) AS "付费金额",
            sum(payer_flag) AS "付费人数分母贡献"
        FROM 
        (
            SELECT 
                "#account_id",
                firstday_payment_R,
                active_days,
                paixu,
                "product_id",
                "product_name",
                "product_type",
                payment,
                CASE 
                    WHEN row_number() OVER (
                        PARTITION BY firstday_payment_R, active_days, "#account_id"
                        ORDER BY "#event_time"
                    ) = 1 THEN 1 
                    ELSE 0 
                END AS payer_flag
            FROM
            (
                SELECT 
                    t_1."#account_id",
                    active_days,
                    CASE 
                        WHEN firstday_payment = 0 OR firstday_payment IS NULL THEN 'a_free'
                        WHEN firstday_payment > 0 AND firstday_payment <= 6 THEN 'b_(0,6]'
                        WHEN firstday_payment > 6 AND firstday_payment <= 30 THEN 'c_(6,30]'
                        WHEN firstday_payment > 30 AND firstday_payment <= 100 THEN 'd_(30,100]'
                        WHEN firstday_payment > 100 AND firstday_payment <= 300 THEN 'e_(100,300]'
                        WHEN firstday_payment > 300 AND firstday_payment <= 500 THEN 'f_(300,500]'
                        WHEN firstday_payment > 500 AND firstday_payment <= 1000 THEN 'g_(500,1000]'
                        WHEN firstday_payment > 1000 THEN 'h_(1000,+)'
                    END AS firstday_payment_R,
                    t_2."#event_time",
                    t_2.paixu,
                    t_2."product_id",
                    t_2."product_name",
                    t_2."product_type",
                    t_2.payment
                FROM 
                (    
                    SELECT 
                        "#account_id",
                        "nick_name",
                        "region_id",
                        create_role_time,
                        reg_channel,
                        "ad_platform",
                        firstday_payment,
                        days AS active_days,
                        IF(sum(login_times) > 0, 1, 0) AS is_login,
                        sum(login_times) AS login_times,
                        sum(online_time) AS online_time,
                        sum(payment) AS daily_payment,
                        sum(sum(payment)) OVER (
                            PARTITION BY "#account_id" 
                            ORDER BY days 
                            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                        ) AS cumulative_payment,
                        max(last_logintime) AS last_logintime
                    FROM     
                    (
                        SELECT 
                            a."#account_id",
                            "nick_name",
                            "region_id",
                            create_role_time,
                            reg_channel,
                            "ad_platform",
                            date_diff('day', date(create_role_time), date("$part_date")) AS days,
                            "$part_date",
                            login_times,
                            online_time,
                            payment,
                            last_logintime,
                            sum(
                                IF(
                                    date_diff('day', date(create_role_time), date("$part_date")) = 0,
                                    payment,
                                    0
                                )
                            ) OVER (PARTITION BY a."#account_id") AS firstday_payment
                        FROM     
                        ( 
                            SELECT 
                                "#account_id",
                                "$part_date",
                                count(DISTINCT "#event_time") AS login_times,
                                sum("online_time") AS online_time,
                                sum(("payment" / 100)) AS payment,
                                max("#event_time") AS last_logintime
                            FROM ta.v_event_41 
                            WHERE "$part_event" IN ('ta_app_start', 'ta_app_end', 'active_log', 'log_in_out', 'pay_log')  
                              AND ${PartDate:date1}  
                              AND "domain" = 'release'
                            GROUP BY "#account_id", "$part_date"
                        ) a

                        LEFT JOIN 
                        (
                            SELECT 
                                "#account_id",
                                "nick_name",
                                "region_id",
                                "channel_id" AS reg_channel,
                                "create_role_time" AS create_role_time,
                                "nb_open_id",
                                "open_id",
                                date(min("create_role_time") OVER (
                                    PARTITION BY IF("open_id" IS NULL, "nb_open_id", "open_id")
                                )) AS openid_create_role,
                                FIRST_VALUE("channel_id") OVER (
                                    PARTITION BY IF("open_id" IS NULL, "nb_open_id", "open_id") 
                                    ORDER BY "create_role_time"
                                ) AS active_channel,
                                "ad_platform"
                            FROM ta.v_user_41   
                            WHERE "domain" = 'release'
                        ) b
                        ON a."#account_id" = b."#account_id"
                    )
                    WHERE "ad_platform"${Text:text2} 
                      AND days${Number:number3} 
                    GROUP BY 
                        "#account_id",
                        "nick_name",
                        "region_id",
                        create_role_time,
                        reg_channel,
                        "ad_platform",
                        firstday_payment,
                        days
                ) t_1

                JOIN 
                (
                    SELECT 
                        "#account_id",
                        "$part_date",
                        "#event_time",
                        "product_id",
                        "product_name",
                        "product_type",
                        ("payment" / 100) AS payment,
                        row_number() OVER (
                            PARTITION BY "#account_id" 
                            ORDER BY "#event_time"
                        ) AS paixu
                    FROM ta.v_event_41 
                    WHERE ${PartDate:date1}  
                      AND "$part_event" = 'pay_log'
                      AND ("payment" / 100) > 0
                ) t_2
                ON t_1."#account_id" = t_2."#account_id" 
               AND t_1.active_days = date_diff('day', date(t_1.create_role_time), date(t_2."$part_date"))

                WHERE date(t_1.create_role_time)${Time:time4} 
            )
        )
        GROUP BY GROUPING SETS 
        (
            (
                firstday_payment_R,
                active_days,
                paixu,
                "product_id",
                "product_name",
                "product_type",
                payment
            ),
            (
                active_days,
                paixu,
                "product_id",
                "product_name",
                "product_type",
                payment
            )
        )
    )
)
ORDER BY 
    "汇总排序",
    firstday_payment_R,
    active_days,
    paixu,
    "product_id",
    "product_name";