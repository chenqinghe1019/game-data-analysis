SELECT
    q.first_day_payment_R AS "首日付费分层",
    q.active_days + 1 AS "新增天数",

    count(DISTINCT q."#account_id") AS "新增玩家数",

    count(
        DISTINCT CASE
            WHEN q.is_active = 1 THEN q."#account_id"
        END
    ) AS "活跃玩家数",

    round(
        count(
            DISTINCT CASE
                WHEN q.is_active = 1 THEN q."#account_id"
            END
        ) * 1.0000 / NULLIF(count(DISTINCT q."#account_id"), 0),
        4
    ) AS "留存率",

    count(
        DISTINCT CASE
            WHEN q.daily_payment > 0 THEN q."#account_id"
        END
    ) AS "付费人数",

    round(
        count(
            DISTINCT CASE
                WHEN q.daily_payment > 0 THEN q."#account_id"
            END
        ) * 1.0000
        / NULLIF(
            count(
                DISTINCT CASE
                    WHEN q.is_active = 1 THEN q."#account_id"
                END
            ),
            0
        ),
        4
    ) AS "活跃付费率",

    round(sum(COALESCE(q.daily_payment, 0)), 2) AS "付费总额",

    round(
        sum(COALESCE(q.daily_payment, 0))
        / NULLIF(
            count(
                DISTINCT CASE
                    WHEN q.is_active = 1 THEN q."#account_id"
                END
            ),
            0
        ),
        2
    ) AS "ARPU",

    round(
        sum(COALESCE(q.daily_payment, 0))
        / NULLIF(
            count(
                DISTINCT CASE
                    WHEN q.daily_payment > 0 THEN q."#account_id"
                END
            ),
            0
        ),
        2
    ) AS "ARPPU",

    count(
        DISTINCT CASE
            WHEN q.account_day_max_power IS NOT NULL THEN q."#account_id"
        END
    ) AS "有战力玩家数",

    round(avg(q.account_day_max_power), 2) AS "人均最高战力"
FROM
(
    SELECT
        p."#account_id",
        p.create_role_time,
        p.create_role_date,
        p.first_day_payment_R,
        d.active_days,
        IF(COALESCE(a.active_event_count, 0) > 0, 1, 0) AS is_active,
        COALESCE(a.daily_payment, 0) AS daily_payment,
        b.account_day_max_power
    FROM
    (
        SELECT
            u."#account_id",
            u.create_role_time,
            u.create_role_date,
            CASE
                WHEN COALESCE(fp.first_day_payment, 0) = 0 THEN 'a_free'
                WHEN COALESCE(fp.first_day_payment, 0) > 0 AND COALESCE(fp.first_day_payment, 0) <= 6 THEN 'b_(0,6]'
                WHEN COALESCE(fp.first_day_payment, 0) > 6 AND COALESCE(fp.first_day_payment, 0) <= 30 THEN 'c_(6,30]'
                WHEN COALESCE(fp.first_day_payment, 0) > 30 AND COALESCE(fp.first_day_payment, 0) <= 100 THEN 'd_(30,100]'
                WHEN COALESCE(fp.first_day_payment, 0) > 100 AND COALESCE(fp.first_day_payment, 0) <= 300 THEN 'e_(100,300]'
                WHEN COALESCE(fp.first_day_payment, 0) > 300 AND COALESCE(fp.first_day_payment, 0) <= 500 THEN 'f_(300,500]'
                WHEN COALESCE(fp.first_day_payment, 0) > 500 AND COALESCE(fp.first_day_payment, 0) <= 1000 THEN 'g_(500,1000]'
                WHEN COALESCE(fp.first_day_payment, 0) > 1000 THEN 'h_(1000,+)'
            END AS first_day_payment_R
        FROM
        (
            SELECT
                u_raw."#account_id",
                u_raw.create_role_time,
                u_raw.create_role_date,
                u_raw.region_id,
                u_raw.ad_platform
            FROM
            (
                SELECT
                    CAST(v."#account_id" AS varchar) AS "#account_id",
                    v."create_role_time" AS create_role_time,
                    date(v."create_role_time") AS create_role_date,
                    TRY_CAST(v."region_id" AS integer) AS region_id,
                    date_format(v."create_role_time", '%Y-%m-%d') AS "$part_date",
                    COALESCE(CAST(v."ad_platform" AS varchar), '自然量') AS ad_platform
                FROM ta.v_user_41 v
                WHERE v."domain" = 'release'
                  AND v."#account_id" IS NOT NULL
                  AND v."create_role_time" IS NOT NULL
            ) u_raw
            WHERE u_raw.${PartDate:date2}
              AND coalesce("ad_platform",'自然量')${Text:text2}
              AND u_raw.region_id${Number:number8}
        ) u
        LEFT JOIN
        (
            SELECT
                CAST(e."#account_id" AS varchar) AS "#account_id",
                CAST(e."$part_date" AS date) AS pay_date,
                sum(COALESCE(TRY_CAST(e."payment" AS double), 0)) / 100.0 AS first_day_payment
            FROM ta.v_event_41 e
            WHERE e."$part_event" = 'pay_log'
              AND e.${PartDate:date1}
              AND e."domain" = 'release'
            GROUP BY
                CAST(e."#account_id" AS varchar),
                CAST(e."$part_date" AS date)
        ) fp
        ON u."#account_id" = fp."#account_id"
        AND u.create_role_date = fp.pay_date
    ) p
    CROSS JOIN UNNEST(sequence(0, 13)) AS d(active_days)
    LEFT JOIN
    (
        SELECT
            CAST(e."#account_id" AS varchar) AS "#account_id",
            CAST(e."$part_date" AS date) AS active_date,
            count(DISTINCT e."#event_time") AS active_event_count,
            sum(
                CASE
                    WHEN e."$part_event" = 'pay_log'
                        THEN COALESCE(TRY_CAST(e."payment" AS double), 0) / 100.0
                    ELSE 0
                END
            ) AS daily_payment
        FROM ta.v_event_41 e
        WHERE e."$part_event" IN ('ta_app_start', 'ta_app_end', 'active_log', 'in_out_log', 'pay_log')
          AND e.${PartDate:date1}
          AND e."domain" = 'release'
        GROUP BY
            CAST(e."#account_id" AS varchar),
            CAST(e."$part_date" AS date)
    ) a
    ON p."#account_id" = a."#account_id"
    AND a.active_date = date_add('day', d.active_days, p.create_role_date)
    LEFT JOIN
    (
        SELECT
            CAST(e."#account_id" AS varchar) AS "#account_id",
            CAST(e."$part_date" AS date) AS battle_date,
            max(TRY_CAST(e."power" AS double)) AS account_day_max_power
        FROM ta.v_event_41 e
        WHERE e."$part_event" IN ('battle_star', 'battle_result','change_power_log')
          AND e.${PartDate:date1}
          AND e."domain" = 'release'
        GROUP BY
            CAST(e."#account_id" AS varchar),
            CAST(e."$part_date" AS date)
    ) b
    ON p."#account_id" = b."#account_id"
    AND b.battle_date = date_add('day', d.active_days, p.create_role_date)
    WHERE d.active_days${Number:number6}
) q
GROUP BY
    q.first_day_payment_R,
    q.active_days
ORDER BY
    q.first_day_payment_R,
    q.active_days