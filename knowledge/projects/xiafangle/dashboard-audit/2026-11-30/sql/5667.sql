SELECT 
    "#account_id",
    "nick_name",
    IF("认证时间" IS NULL, '未认证', '已认证') AS "是否认证",
    R,
    total_payment,
    "season",
    "region_id",
    "channel_id",
    create_role_time,
    last_online_time,
    lost_days
FROM 
(
    SELECT 
        c."#account_id",
        "nick_name",
        "season",
        "channel_id",
        "region_id",
        create_role_time,
        last_online_time,
        total_payment,
        R,
        "认证时间",
        date_diff(
            'day',
            date(last_online_time),
            date(now())
        ) + 1 AS lost_days
    FROM 
    (
        SELECT 
            a."#account_id",
            "nick_name",
            "season",
            "channel_id",
            "region_id",
            create_role_time,
            last_online_time,
            total_payment,
            CASE 
                WHEN total_payment = 0 OR total_payment IS NULL 
                    THEN 'a_free'
                WHEN total_payment >= 1 AND total_payment < 500 
                    THEN 'b_[1, 500)'
                WHEN total_payment >= 500 AND total_payment < 2000 
                    THEN 'c_[500, 2k)'
                WHEN total_payment >= 2000 AND total_payment < 5000 
                    THEN 'd_[2k, 5k)'
                WHEN total_payment >= 5000 AND total_payment < 10000 
                    THEN 'e_[5k, 1w)'
                WHEN total_payment >= 10000 AND total_payment < 30000 
                    THEN 'f_[1w, 3w)'
                WHEN total_payment >= 30000 AND total_payment < 50000 
                    THEN 'g_[3w, 5w)'
                WHEN total_payment >= 50000 AND total_payment < 100000 
                    THEN 'h_[5w, 10w)'
                WHEN total_payment >= 100000 AND total_payment < 200000 
                    THEN 'i_[10w, 20w)'
                WHEN total_payment >= 200000 AND total_payment < 300000 
                    THEN 'j_[20w, 30w)'
                WHEN total_payment >= 300000 AND total_payment < 400000 
                    THEN 'k_[30w, 40w)'
                WHEN total_payment >= 400000 AND total_payment < 500000 
                    THEN 'l_[40w, 50w)'
                WHEN total_payment >= 500000 AND total_payment < 600000 
                    THEN 'm_[50w, 60w)'
                WHEN total_payment >= 600000 AND total_payment < 700000 
                    THEN 'n_[60w, 70w)'
                WHEN total_payment >= 700000 AND total_payment < 800000 
                    THEN 'o_[70w, 80w)'
                WHEN total_payment >= 800000 AND total_payment < 900000 
                    THEN 'p_[80w, 90w)'
                WHEN total_payment >= 900000 AND total_payment < 1000000 
                    THEN 'q_[90w, 100w)'
                WHEN total_payment >= 1000000 
                    THEN 'r_[100w, +)'
            END AS R
        FROM 
        (
            SELECT 
                "#account_id",
                max("#event_time") AS last_online_time,
                max("total_payment") / 100.0 AS total_payment
            FROM v_event_41 
            WHERE "$part_event" = 'in_out_log'
              AND "domain" = 'release'
              AND "$part_date" >= '2024-08-01'
            GROUP BY "#account_id"
        ) a
        LEFT JOIN 
        (
            SELECT 
                "#account_id",
                "nick_name",
                "nb_open_id",
                "open_id",
                "season",
                "channel_id",
                "region_id",
                "create_role_time" AS create_role_time
            FROM ta.v_user_41
            WHERE "domain" = 'release'
        ) b
            ON a."#account_id" = b."#account_id"
    ) c
    LEFT JOIN 
    (
        SELECT 
            "#account_id@account_id",
            min(date("#account_id@authentication_time")) AS "认证时间"
        FROM ta_dim.dim_41_0_16377
        WHERE "#account_id@authentication_time" IS NOT NULL
        GROUP BY "#account_id@account_id"
    ) d
        ON c."#account_id" = d."#account_id@account_id"
)
WHERE lost_days ${Number:number3}
  AND total_payment ${Number:number2}
  AND date(last_online_time) ${Time:time1}