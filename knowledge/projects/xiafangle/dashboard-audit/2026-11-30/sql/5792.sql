SELECT 
    cumulative_payment_R, 
    active_days, 
    count("最高战力") AS "战力人数", 
    round(avg("最高战力"), 2) AS "均值最高战力", 
    round(min("最高战力"), 2) AS "P0战力", 
    round(approx_percentile("最高战力", 0.25), 2) AS "P25战力", 
    round(approx_percentile("最高战力", 0.50), 2) AS "P50战力", 
    round(approx_percentile("最高战力", 0.75), 2) AS "P75战力", 
    round(max("最高战力"), 2) AS "P100战力" 
FROM 
( 
    SELECT 
        a."#account_id", 
        a.active_days, 
 
        CASE 
            WHEN a.cumulative_payment <= 0 THEN 'a_free' 
            WHEN a.cumulative_payment <= 6 THEN 'b_(0,6]' 
            WHEN a.cumulative_payment <= 30 THEN 'c_(6,30]' 
            WHEN a.cumulative_payment <= 100 THEN 'd_(30,100]' 
            WHEN a.cumulative_payment <= 300 THEN 'e_(100,300]' 
            WHEN a.cumulative_payment <= 500 THEN 'f_(300,500]' 
            WHEN a.cumulative_payment <= 1000 THEN 'g_(500,1000]' 
            ELSE 'h_(1000,+)' 
        END AS cumulative_payment_R, 
 
        b.power AS "最高战力" 
 
    FROM 
    ( 
        SELECT 
            x."#account_id", 
            x.create_role_time, 
            x."$part_date", 
            x.active_days, 
 
            sum(x.daily_payment) OVER 
            ( 
                PARTITION BY x."#account_id" 
                ORDER BY x.active_days 
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW 
            ) AS cumulative_payment 
 
        FROM 
        ( 
            SELECT 
                e."#account_id", 
                u.create_role_time, 
                e."$part_date", 
 
                date_diff( 
                    'day', 
                    date(u.create_role_time), 
                    date(e."$part_date") 
                ) + 1 AS active_days, 
 
                sum( 
                    CASE 
                        WHEN e."$part_event" <> 'pay_log' 
                            THEN 0 
 
                        WHEN e."product_type" = '直充' 
                         AND NOT regexp_like( 
                             coalesce(cast(e."product_name" AS varchar), ''), 
                             '钻石' 
                         ) 
                            THEN 0 
 
                        WHEN coalesce( 
                            try_cast(e."payment" AS double), 
                            0 
                        ) > 0 
                            THEN coalesce( 
                                try_cast(e."payment" AS double), 
                                0 
                            ) / 100.0 
 
                        WHEN coalesce( 
                            try_cast(e."token_payment" AS double), 
                            0 
                        ) > 0 
                            THEN coalesce( 
                                try_cast(e."token_payment" AS double), 
                                0 
                            ) / 100.0 
 
                        ELSE 0 
                    END 
                ) AS daily_payment 
 
            FROM ta.v_event_41 e 
 
            JOIN 
            ( 
                SELECT 
                    "#account_id", 
                    create_role_time 
                FROM ta.v_user_41 
                WHERE "domain" = 'release' 
                  AND create_role_time ${Time:time} 
            ) u 
                ON e."#account_id" = u."#account_id" 
 
            WHERE e."domain" = 'release' 
              AND e."$part_event" IN 
              ( 
                  'ta_app_start', 
                  'ta_app_end', 
                  'active_log', 
                  'in_out_log', 
                  'pay_log' 
              ) 
              AND date_diff( 
                    'day', 
                    date(u.create_role_time), 
                    date(e."$part_date") 
                  ) BETWEEN 0 AND 6 
 
            GROUP BY 
                e."#account_id", 
                u.create_role_time, 
                e."$part_date", 
                date_diff( 
                    'day', 
                    date(u.create_role_time), 
                    date(e."$part_date") 
                ) + 1 
        ) x 
    ) a 
 
    LEFT JOIN 
    ( 
        SELECT 
            e."#account_id", 
            e."$part_date", 
            max(try_cast(e."after" AS double)) AS power 
 
        FROM ta.v_event_41 e 
 
        JOIN 
        ( 
            SELECT 
                "#account_id", 
                create_role_time 
            FROM ta.v_user_41 
            WHERE "domain" = 'release' 
              AND create_role_time ${Time:time} 
        ) u 
            ON e."#account_id" = u."#account_id" 
 
        WHERE e."domain" = 'release' 
          AND e."$part_event" = 'change_power_log'
          AND date_diff( 
                'day', 
                date(u.create_role_time), 
                date(e."$part_date") 
              ) BETWEEN 0 AND 6 
 
        GROUP BY 
            e."#account_id", 
            e."$part_date" 
    ) b 
        ON a."#account_id" = b."#account_id" 
       AND a."$part_date" = b."$part_date" 
 
    WHERE a.active_days${Number:number6} 
) 
 
GROUP BY 
    cumulative_payment_R, 
    active_days 
 
ORDER BY 
    active_days, 
    cumulative_payment_R