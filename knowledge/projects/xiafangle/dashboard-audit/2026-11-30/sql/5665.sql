SELECT
    q.intervene_level,
    q.churn_risk_score,
    q."#account_id",
    q.nick_name,
    q.create_time,
    q.last_login_time,
    q.last_event_time,
    q.channel_id,
    q.total_payment,
    q.d1_7_login_days,
    q.d8_14_login_days,
    q.d15_21_login_days,
    q.d22_28_login_days,
    q.d1_7_online,
    q.d8_14_online,
    q.d15_21_online,
    q.d22_28_online,
    q.d1_7_task_cnt,
    q.d8_14_task_cnt,
    q.d15_21_task_cnt,
    q.d22_28_task_cnt,
    q.d1_7_payment,
    q.d8_14_payment,
    q.d15_21_payment,
    q.d22_28_payment,
    q.d1_7_paytimes,
    q.d8_14_paytimes,
    q.d15_21_paytimes,
    q.d22_28_paytimes,
    q.irreversible_flag,
    q.login_score,
    q.online_score,
    q.pay_score,
    q.risk_rank,
    q.risk_pct

FROM
(
    SELECT
        z.*,

        CASE
            WHEN z.last_login_time IS NULL
                OR date_diff(
                    'day',
                    date(z.last_login_time),
                    current_date
                ) >= 3
            THEN '已流失'

            WHEN z.churn_risk_score >= 6
                AND (
                    z.d1_7_login_days <= 2
                    OR z.irreversible_flag
                )
                AND z.d1_7_login_days < z.d22_28_login_days
                AND NOT (
                    z.d1_7_login_days >= 6
                    AND z.d1_7_task_cnt = 0
                    AND z.d1_7_payment = 0
                )
            THEN '必须介入'

            WHEN z.churn_risk_score >= 6
                OR (
                    z.risk_pct <= 0.30
                    AND z.churn_risk_score >= 4
                )
            THEN '观察+轻干预'

            ELSE '不介入'
        END AS intervene_level

    FROM
    (
        SELECT
            s.*,

            dense_rank() OVER (
                ORDER BY s.churn_risk_score DESC
            ) AS risk_rank,

            cume_dist() OVER (
                ORDER BY s.churn_risk_score DESC
            ) AS risk_pct

        FROM
        (
            SELECT
                y.*,

                (
                    y.login_score * 0.40
                    + y.online_score * 0.30
                    + y.pay_score * 0.30
                ) AS churn_risk_score

            FROM
            (
                SELECT
                    t.*,

                    CASE
                        WHEN t.d22_28_login_days >= 6
                            AND t.d1_7_login_days >= 6
                        THEN 0

                        WHEN t.d22_28_login_days >= 6
                            AND t.d1_7_login_days BETWEEN 4 AND 5
                        THEN 4

                        WHEN t.d22_28_login_days >= 6
                            AND t.d1_7_login_days BETWEEN 2 AND 3
                        THEN 7

                        WHEN t.d22_28_login_days >= 6
                            AND t.d1_7_login_days <= 1
                        THEN 10

                        ELSE 0
                    END AS login_score,

                    CASE
                        WHEN t.d22_28_online > 0
                        THEN 11 - ntile(10) OVER (
                            PARTITION BY
                                CASE
                                    WHEN t.d22_28_online > 0 THEN 1
                                    ELSE 0
                                END
                            ORDER BY
                                (
                                    t.d1_7_online
                                    - t.d22_28_online
                                ) * 1.0
                                / nullif(t.d22_28_online, 0) ASC
                        )
                        ELSE 0
                    END AS online_score,

                    CASE
                        WHEN t.d22_28_payment > 0
                        THEN 11 - ntile(10) OVER (
                            PARTITION BY
                                CASE
                                    WHEN t.d22_28_payment > 0 THEN 1
                                    ELSE 0
                                END
                            ORDER BY
                                (
                                    t.d1_7_payment
                                    - t.d22_28_payment
                                ) * 1.0
                                / nullif(t.d22_28_payment, 0) ASC
                        )
                        ELSE 0
                    END AS pay_score

                FROM
                (
                    SELECT
                        u."#account_id",
                        u.nick_name,
                        u.create_role_time AS create_time,
                        u.channel_id,
                        u.total_payment,

                        max(d.last_event_time) AS last_event_time,
                        max(d.last_login_time) AS last_login_time,

                        count(
                            DISTINCT if(
                                d.dt BETWEEN date_add('day', -7, current_date)
                                    AND date_add('day', -1, current_date)
                                AND d.has_login = 1,
                                d.dt,
                                NULL
                            )
                        ) AS d1_7_login_days,

                        count(
                            DISTINCT if(
                                d.dt BETWEEN date_add('day', -14, current_date)
                                    AND date_add('day', -8, current_date)
                                AND d.has_login = 1,
                                d.dt,
                                NULL
                            )
                        ) AS d8_14_login_days,

                        count(
                            DISTINCT if(
                                d.dt BETWEEN date_add('day', -21, current_date)
                                    AND date_add('day', -15, current_date)
                                AND d.has_login = 1,
                                d.dt,
                                NULL
                            )
                        ) AS d15_21_login_days,

                        count(
                            DISTINCT if(
                                d.dt BETWEEN date_add('day', -28, current_date)
                                    AND date_add('day', -22, current_date)
                                AND d.has_login = 1,
                                d.dt,
                                NULL
                            )
                        ) AS d22_28_login_days,

                        coalesce(
                            sum(
                                if(
                                    d.dt BETWEEN date_add('day', -7, current_date)
                                        AND date_add('day', -1, current_date),
                                    d.online_time,
                                    0
                                )
                            ),
                            0
                        ) AS d1_7_online,

                        coalesce(
                            sum(
                                if(
                                    d.dt BETWEEN date_add('day', -14, current_date)
                                        AND date_add('day', -8, current_date),
                                    d.online_time,
                                    0
                                )
                            ),
                            0
                        ) AS d8_14_online,

                        coalesce(
                            sum(
                                if(
                                    d.dt BETWEEN date_add('day', -21, current_date)
                                        AND date_add('day', -15, current_date),
                                    d.online_time,
                                    0
                                )
                            ),
                            0
                        ) AS d15_21_online,

                        coalesce(
                            sum(
                                if(
                                    d.dt BETWEEN date_add('day', -28, current_date)
                                        AND date_add('day', -22, current_date),
                                    d.online_time,
                                    0
                                )
                            ),
                            0
                        ) AS d22_28_online,

                        coalesce(
                            sum(
                                if(
                                    d.dt BETWEEN date_add('day', -7, current_date)
                                        AND date_add('day', -1, current_date),
                                    d.task_cnt,
                                    0
                                )
                            ),
                            0
                        ) AS d1_7_task_cnt,

                        coalesce(
                            sum(
                                if(
                                    d.dt BETWEEN date_add('day', -14, current_date)
                                        AND date_add('day', -8, current_date),
                                    d.task_cnt,
                                    0
                                )
                            ),
                            0
                        ) AS d8_14_task_cnt,

                        coalesce(
                            sum(
                                if(
                                    d.dt BETWEEN date_add('day', -21, current_date)
                                        AND date_add('day', -15, current_date),
                                    d.task_cnt,
                                    0
                                )
                            ),
                            0
                        ) AS d15_21_task_cnt,

                        coalesce(
                            sum(
                                if(
                                    d.dt BETWEEN date_add('day', -28, current_date)
                                        AND date_add('day', -22, current_date),
                                    d.task_cnt,
                                    0
                                )
                            ),
                            0
                        ) AS d22_28_task_cnt,

                        round(
                            coalesce(
                                sum(
                                    if(
                                        d.dt BETWEEN date_add('day', -7, current_date)
                                            AND date_add('day', -1, current_date),
                                        d.pay_amount,
                                        0
                                    )
                                ),
                                0
                            ),
                            2
                        ) AS d1_7_payment,

                        round(
                            coalesce(
                                sum(
                                    if(
                                        d.dt BETWEEN date_add('day', -14, current_date)
                                            AND date_add('day', -8, current_date),
                                        d.pay_amount,
                                        0
                                    )
                                ),
                                0
                            ),
                            2
                        ) AS d8_14_payment,

                        round(
                            coalesce(
                                sum(
                                    if(
                                        d.dt BETWEEN date_add('day', -21, current_date)
                                            AND date_add('day', -15, current_date),
                                        d.pay_amount,
                                        0
                                    )
                                ),
                                0
                            ),
                            2
                        ) AS d15_21_payment,

                        round(
                            coalesce(
                                sum(
                                    if(
                                        d.dt BETWEEN date_add('day', -28, current_date)
                                            AND date_add('day', -22, current_date),
                                        d.pay_amount,
                                        0
                                    )
                                ),
                                0
                            ),
                            2
                        ) AS d22_28_payment,

                        coalesce(
                            sum(
                                if(
                                    d.dt BETWEEN date_add('day', -7, current_date)
                                        AND date_add('day', -1, current_date),
                                    d.pay_times,
                                    0
                                )
                            ),
                            0
                        ) AS d1_7_paytimes,

                        coalesce(
                            sum(
                                if(
                                    d.dt BETWEEN date_add('day', -14, current_date)
                                        AND date_add('day', -8, current_date),
                                    d.pay_times,
                                    0
                                )
                            ),
                            0
                        ) AS d8_14_paytimes,

                        coalesce(
                            sum(
                                if(
                                    d.dt BETWEEN date_add('day', -21, current_date)
                                        AND date_add('day', -15, current_date),
                                    d.pay_times,
                                    0
                                )
                            ),
                            0
                        ) AS d15_21_paytimes,

                        coalesce(
                            sum(
                                if(
                                    d.dt BETWEEN date_add('day', -28, current_date)
                                        AND date_add('day', -22, current_date),
                                    d.pay_times,
                                    0
                                )
                            ),
                            0
                        ) AS d22_28_paytimes,

                        sum(
                            if(
                                d.dt BETWEEN date_add('day', -7, current_date)
                                    AND date_add('day', -1, current_date)
                                AND d.has_login = 1
                                AND d.online_time > 600
                                AND d.task_cnt = 0
                                AND d.pay_amount = 0
                                AND d.pay_times = 0,
                                1,
                                0
                            )
                        ) >= 3 AS irreversible_flag

                    FROM
                    (
                        SELECT
                            "#account_id",
                            nick_name,
                            create_role_time,
                            channel_id,

                            round(
                                total_payment / 100.0,
                                2
                            ) AS total_payment

                        FROM ta.v_user_41

                        WHERE
                            "#reg_time" IS NOT NULL
                            AND "domain" = 'release'
                            AND total_payment  ${Number:number} * 100

                    ) u

                    LEFT JOIN
                    (
                        SELECT
                            "#account_id",
                            date("$part_date") AS dt,

                            max("#event_time") AS last_event_time,

                            max(
                                if(
                                    "$part_event" = 'in_out_log',
                                    "#event_time",
                                    NULL
                                )
                            ) AS last_login_time,

                            max(
                                if(
                                    "$part_event" = 'in_out_log',
                                    1,
                                    0
                                )
                            ) AS has_login,

                            sum(
                                if(
                                    "$part_event" = 'in_out_log'
                                    AND try_cast(online_time AS double) >= 0
                                    AND try_cast(online_time AS double) < 86400,
                                    try_cast(online_time AS double),
                                    0
                                )
                            ) AS online_time,

                            sum(
                                if(
                                    "$part_event" = 'task',
                                    1,
                                    0
                                )
                            ) AS task_cnt,

                            sum(
                                if(
                                    "$part_event" = 'pay_log'
                                    AND payment > 0
                                    AND pay_result = 1,
                                    payment / 100.0,
                                    0
                                )
                            ) AS pay_amount,

                            sum(
                                if(
                                    "$part_event" = 'pay_log'
                                    AND payment > 0
                                    AND pay_result = 1,
                                    1,
                                    0
                                )
                            ) AS pay_times

                        FROM v_event_41

                        WHERE
                            "$part_date" BETWEEN
                                date_format(
                                    date_add('day', -28, current_date),
                                    '%Y-%m-%d'
                                )
                                AND date_format(
                                    current_date,
                                    '%Y-%m-%d'
                                )

                            AND "$part_event" IN (
                                'in_out_log',
                                'task',
                                'pay_log'
                            )

                            AND "domain" = 'release'

                        GROUP BY
                            "#account_id",
                            date("$part_date")

                    ) d
                        ON u."#account_id" = d."#account_id"

                    GROUP BY
                        u."#account_id",
                        u.nick_name,
                        u.create_role_time,
                        u.channel_id,
                        u.total_payment

                ) t

            ) y

        ) s

    ) z

) q

WHERE
    q.intervene_level IN (
        '已流失',
        '必须介入',
        '观察+轻干预'
    )

ORDER BY
    CASE
        WHEN q.intervene_level = '已流失' THEN 1
        WHEN q.intervene_level = '必须介入' THEN 2
        WHEN q.intervene_level = '观察+轻干预' THEN 3
        ELSE 4
    END,
    q.churn_risk_score DESC,
    q.total_payment DESC