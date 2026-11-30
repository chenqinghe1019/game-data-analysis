
SELECT
    x."#account_id",
    x.nick_name,
    x."认证时间",
    x.R,
    x.total_payment,
    x.season,
    x.region_id,
    x.channel_id,
    x.create_role_time,
    x.last_online_time,
    x.lost_days
FROM
(
    SELECT
        c."#account_id",
        c.nick_name,
        c.season,
        c.channel_id,
        c.region_id,
        c.create_role_time,
        c.last_online_time,
        c.total_payment,
        c.R,
        d."认证时间",
        date_diff(
            'day',
            date(c.last_online_time),
            date(now())
        ) + 1 AS lost_days
    FROM
    (
        SELECT
            a."#account_id",
            b.nick_name,
            b.season,
            b.channel_id,
            b.region_id,
            b.create_role_time,
            a.last_online_time,
            a.total_payment,
            CASE
                WHEN a.total_payment = 0
                  OR a.total_payment IS NULL
                    THEN 'a_free'
                WHEN a.total_payment >= 1
                 AND a.total_payment < 500
                    THEN 'b_[1, 500)'
                WHEN a.total_payment >= 500
                 AND a.total_payment < 2000
                    THEN 'c_[500, 2k)'
                WHEN a.total_payment >= 2000
                 AND a.total_payment < 5000
                    THEN 'd_[2k, 5k)'
                WHEN a.total_payment >= 5000
                 AND a.total_payment < 10000
                    THEN 'e_[5k, 1w)'
                WHEN a.total_payment >= 10000
                 AND a.total_payment < 30000
                    THEN 'f_[1w, 3w)'
                WHEN a.total_payment >= 30000
                 AND a.total_payment < 50000
                    THEN 'g_[3w, 5w)'
                WHEN a.total_payment >= 50000
                 AND a.total_payment < 100000
                    THEN 'h_[5w, 10w)'
                WHEN a.total_payment >= 100000
                 AND a.total_payment < 200000
                    THEN 'i_[10w, 20w)'
                WHEN a.total_payment >= 200000
                 AND a.total_payment < 300000
                    THEN 'j_[20w, 30w)'
                WHEN a.total_payment >= 300000
                 AND a.total_payment < 400000
                    THEN 'k_[30w, 40w)'
                WHEN a.total_payment >= 400000
                 AND a.total_payment < 500000
                    THEN 'l_[40w, 50w)'
                WHEN a.total_payment >= 500000
                 AND a.total_payment < 600000
                    THEN 'm_[50w, 60w)'
                WHEN a.total_payment >= 600000
                 AND a.total_payment < 700000
                    THEN 'n_[60w, 70w)'
                WHEN a.total_payment >= 700000
                 AND a.total_payment < 800000
                    THEN 'o_[70w, 80w)'
                WHEN a.total_payment >= 800000
                 AND a.total_payment < 900000
                    THEN 'p_[80w, 90w)'
                WHEN a.total_payment >= 900000
                 AND a.total_payment < 1000000
                    THEN 'q_[90w, 100w)'
                WHEN a.total_payment >= 1000000
                    THEN 'r_[100w, +)'
            END AS R
        FROM
        (
            SELECT
                "#account_id",
                MAX("#event_time") AS last_online_time,
                MAX(total_payment) / 100.0 AS total_payment
            FROM v_event_41
            WHERE "$part_event" = 'in_out_log'
              AND domain = 'release'
              AND "$part_date" >= '2024-08-01'
            GROUP BY "#account_id"
        ) a
        LEFT JOIN
        (
            SELECT
                "#account_id",
                nick_name,
                nb_open_id,
                open_id,
                season,
                channel_id,
                region_id,
                create_role_time
            FROM ta.v_user_41
            WHERE domain = 'release'
        ) b
            ON a."#account_id" = b."#account_id"
    ) c
    LEFT JOIN
    (
        SELECT
            CAST(account_id AS VARCHAR) AS account_id,
            MIN(authentication_time) AS "认证时间"
        FROM ta_ext.vip_authentication_41
        WHERE account_id IS NOT NULL
        GROUP BY CAST(account_id AS VARCHAR)
    ) d
        ON CAST(c."#account_id" AS VARCHAR) = d.account_id
) x
WHERE x.lost_days ${Number:number3}
  AND x.total_payment ${Number:number2}
  AND DATE(x.last_online_time) ${Time:time1}
