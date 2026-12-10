# 【下方了】私域标签SQL

- docid: `w3_ATAAJgZqAKwCN6yF4tCRpRpKJFmGf`
- type: `doc`
- create_time: `2026-09-20 11:39:29`
- modify_time: `2026-09-20 14:58:48`
- url: https://doc.weixin.qq.com/doc/w3_ATAAJgZqAKwCN6yF4tCRpRpKJFmGf?scode=AAcAGwdDAA88a00nAsATAAJgZqAKw

---

【下方了】私域标签SQL
用户筛选在214行
 

        SELECT
    row_number() OVER (
        ORDER BY u."#account_id"
    ) AS "序号",

    u."#account_id",

    CASE
        WHEN coalesce(login_info.login_days_7d, 0) >= 5 THEN '高活'
        WHEN coalesce(login_info.login_days_7d, 0) BETWEEN 2 AND 4 THEN '中活'
        ELSE '低活'
    END AS "下方了_活跃情况",

    CASE
        WHEN coalesce(
                 login_info.latest_login_time,
                 u.latest_login_time,
                 u.create_role_time
             ) IS NOT NULL
         AND date_diff(
                'day',
                date(
                    coalesce(
                        login_info.latest_login_time,
                        u.latest_login_time,
                        u.create_role_time
                    )
                ),
                current_date
             ) <= 10
            THEN '是'
        ELSE '否'
    END AS "下方了_近10日活跃",

    CASE
        WHEN coalesce(pay.total_payment, 0) = 0 THEN '是'
        ELSE '否'
    END AS "下方了_0充用户",

    CASE
        WHEN coalesce(pay.today_payment, 0) > 0 THEN '是'
        ELSE '否'
    END AS "下方了_今日已付费",

    concat(
        'VIP',
        cast(coalesce(vip.vip_level, 0) AS varchar)
    ) AS "下方了_VIP等级",

    CASE
        WHEN coalesce(pay.today_payment, 0) >= 10000 THEN '是'
        ELSE '否'
    END AS "下方了_当天高付费",

    CASE
        WHEN coalesce(pay.previous_10_pay_days, 0) = 10
         AND coalesce(pay.recent_3_payment, 0) = 0
            THEN '是'
        ELSE '否'
    END AS "下方了_充值中断预警",

    CASE
        WHEN coalesce(task.task_success_days_7d, 0) >= 4 THEN '否'
        WHEN coalesce(task.task_success_days_7d, 0) <= 2 THEN '是'
        WHEN coalesce(online_time.previous_7d_duration, 0) > 0
         AND coalesce(online_time.recent_7d_duration, 0)
                <= online_time.previous_7d_duration * 0.5
            THEN '是'
        ELSE '否'
    END AS "下方了_消耗流失预警",

    CASE
        WHEN u.last_login_days IS NULL THEN '未获取'
        WHEN u.last_login_days BETWEEN 4 AND 6 THEN '流失4天'
        WHEN u.last_login_days BETWEEN 7 AND 13 THEN '流失7天'
        WHEN u.last_login_days BETWEEN 14 AND 20 THEN '流失14天'
        WHEN u.last_login_days BETWEEN 21 AND 30 THEN '流失21天'
        WHEN u.last_login_days BETWEEN 31 AND 60 THEN '流失31天'
        WHEN u.last_login_days BETWEEN 61 AND 90 THEN '流失61天'
        WHEN u.last_login_days BETWEEN 91 AND 120 THEN '流失91天'
        WHEN u.last_login_days >= 121 THEN '流失121天以上'
        ELSE '未流失'
    END AS "下方了_流失/沉睡",

    CASE
        WHEN coalesce(pay.payment_7d, 0) >= 30000 THEN '是'
        ELSE '否'
    END AS "下方了_近七日高付费",

    CASE
        WHEN coalesce(sign_today.signed_today, 0) = 1 THEN '否'
        ELSE '是'
    END AS "下方了_签到提醒",

    CASE
        WHEN u.create_role_time IS NULL THEN '未获取'
        WHEN u.role_days < 15 THEN '未达成'
        ELSE array_join(
            filter(
                ARRAY[
                    CASE WHEN u.role_days >= 15 THEN '15' END,
                    CASE WHEN u.role_days >= 30 THEN '30' END,
                    CASE WHEN u.role_days >= 90 THEN '90' END,
                    CASE WHEN u.role_days >= 180 THEN '180' END,
                    CASE WHEN u.role_days >= 365 THEN '365' END,
                    CASE WHEN u.role_days >= 730 THEN '730' END
                ],
                x -> x IS NOT NULL
            ),
            ','
        )
    END AS "下方了_创角天数成就",

    CASE
        WHEN season.season_id IS NULL THEN '未获取'
        ELSE concat('S', cast(season.season_id AS varchar))
    END AS "下方了_当前赛季",

    u.create_role_time AS "下方了_注册时间"

FROM
(
    SELECT
        ub."#account_id",
        ub.create_role_time,
        ub.latest_login_time,

        CASE
            WHEN coalesce(
                     li.latest_login_time,
                     ub.latest_login_time,
                     ub.create_role_time
                 ) IS NULL
                THEN NULL
            ELSE date_diff(
                    'day',
                    date(
                        coalesce(
                            li.latest_login_time,
                            ub.latest_login_time,
                            ub.create_role_time
                        )
                    ),
                    current_date
                 )
        END AS last_login_days,

        CASE
            WHEN ub.create_role_time IS NULL THEN NULL
            ELSE date_diff(
                    'day',
                    date(ub.create_role_time),
                    current_date
                 ) + 1
        END AS role_days

    FROM
    (
        SELECT
            cast("#account_id" AS varchar) AS "#account_id",
            create_role_time,

            CASE
                WHEN latest_login_time <= localtimestamp
                    THEN latest_login_time
                ELSE NULL
            END AS latest_login_time

        FROM ta.v_user_41

        WHERE "domain" = 'release'
          AND "#account_id" IN ('GJLDTOH8C988')
          AND (
                create_role_time IS NULL
                OR create_role_time <= localtimestamp
              )
    ) ub

    LEFT JOIN
    (
        SELECT
            cast(e."#account_id" AS varchar) AS "#account_id",
            max(e."#event_time") AS latest_login_time

        FROM ta.v_event_41 e

        WHERE e."$part_event" = 'in_out_log'
          AND e."domain" = 'release'
          AND e."#account_id" IS NOT NULL
          AND e."#event_time" <= localtimestamp
          AND cast(e."$part_date" AS date)
              BETWEEN date_add('day', -120, current_date)
                  AND current_date

        GROUP BY 1
    ) li
        ON ub."#account_id" = li."#account_id"
) u

LEFT JOIN
(
    SELECT
        cast(e."#account_id" AS varchar) AS "#account_id",
        count(
            DISTINCT cast(e."$part_date" AS date)
        ) AS login_days_7d,
        max(e."#event_time") AS latest_login_time

    FROM ta.v_event_41 e

    WHERE e."$part_event" = 'in_out_log'
      AND e."domain" = 'release'
      AND e."#account_id" IS NOT NULL
      AND e."#event_time" <= localtimestamp
      AND cast(e."$part_date" AS date)
          BETWEEN date_add('day', -6, current_date)
              AND current_date

    GROUP BY 1
) login_info
    ON u."#account_id" = login_info."#account_id"

LEFT JOIN
(
    SELECT
        cast(e."#account_id" AS varchar) AS "#account_id",

        sum(
            coalesce(
                try_cast(e."payment" AS double),
                0
            )
        ) / 100.0000 AS total_payment,

        sum(
            CASE
                WHEN cast(e."$part_date" AS date) = current_date
                    THEN coalesce(
                             try_cast(e."payment" AS double),
                             0
                         ) / 100.0000
                ELSE 0
            END
        ) AS today_payment,

        sum(
            CASE
                WHEN cast(e."$part_date" AS date)
                     BETWEEN date_add('day', -6, current_date)
                         AND current_date
                    THEN coalesce(
                             try_cast(e."payment" AS double),
                             0
                         ) / 100.0000
                ELSE 0
            END
        ) AS payment_7d,

        count(
            DISTINCT CASE
                WHEN cast(e."$part_date" AS date)
                     BETWEEN date_add('day', -12, current_date)
                         AND date_add('day', -3, current_date)
                    THEN cast(e."$part_date" AS date)
            END
        ) AS previous_10_pay_days,

        sum(
            CASE
                WHEN cast(e."$part_date" AS date)
                     BETWEEN date_add('day', -2, current_date)
                         AND current_date
                    THEN coalesce(
                             try_cast(e."payment" AS double),
                             0
                         ) / 100.0000
                ELSE 0
            END
        ) AS recent_3_payment

    FROM ta.v_event_41 e

    WHERE e."$part_event" = 'pay_log'
      AND e."domain" = 'release'
      AND e."#account_id" IS NOT NULL
      AND coalesce(
              try_cast(e."payment" AS double),
              0
          ) > 0
      AND e."#event_time" <= localtimestamp
      AND cast(e."$part_date" AS date) <= current_date

    GROUP BY 1
) pay
    ON u."#account_id" = pay."#account_id"

LEFT JOIN
(
    SELECT
        cast(e."#account_id" AS varchar) AS "#account_id",

        max_by(
            try_cast(
                try_cast(e."after" AS double)
                AS bigint
            ),
            e."#event_time"
        ) AS vip_level

    FROM ta.v_event_41 e

    WHERE e."$part_event" = 'vip_change_log'
      AND e."domain" = 'release'
      AND e."#account_id" IS NOT NULL
      AND e."after" IS NOT NULL
      AND e."#event_time" <= localtimestamp
      AND cast(e."$part_date" AS date) <= current_date

    GROUP BY 1
) vip
    ON u."#account_id" = vip."#account_id"

LEFT JOIN
(
    SELECT
        d."#account_id",

        sum(
            CASE
                WHEN d.task_finish_count >= 11 THEN 1
                ELSE 0
            END
        ) AS task_success_days_7d

    FROM
    (
        SELECT
            cast(e."#account_id" AS varchar) AS "#account_id",
            cast(e."$part_date" AS date) AS task_date,
            count(*) AS task_finish_count

        FROM ta.v_event_41 e

        WHERE e."$part_event" = 'mission_finish_log'
          AND e."domain" = 'release'
          AND e."#account_id" IS NOT NULL
          AND try_cast(e."task_type" AS double) = 1
          AND e."#event_time" <= localtimestamp
          AND cast(e."$part_date" AS date)
              BETWEEN date_add('day', -6, current_date)
                  AND current_date

        GROUP BY 1, 2
    ) d

    GROUP BY 1
) task
    ON u."#account_id" = task."#account_id"

LEFT JOIN
(
    SELECT
        cast(e."#account_id" AS varchar) AS "#account_id",

        sum(
            CASE
                WHEN cast(e."$part_date" AS date)
                     BETWEEN date_add('day', -6, current_date)
                         AND current_date
                    THEN coalesce(
                             try_cast(e."#duration" AS double),
                             0
                         )
                ELSE 0
            END
        ) AS recent_7d_duration,

        sum(
            CASE
                WHEN cast(e."$part_date" AS date)
                     BETWEEN date_add('day', -13, current_date)
                         AND date_add('day', -7, current_date)
                    THEN coalesce(
                             try_cast(e."#duration" AS double),
                             0
                         )
                ELSE 0
            END
        ) AS previous_7d_duration

    FROM ta.v_event_41 e

    WHERE e."$part_event" = 'ta_mg_hide'
      AND e."domain" = 'release'
      AND e."#account_id" IS NOT NULL
      AND coalesce(
              try_cast(e."#duration" AS double),
              0
          ) >= 0
      AND coalesce(
              try_cast(e."#duration" AS double),
              0
          ) < 86400
      AND e."#event_time" <= localtimestamp
      AND cast(e."$part_date" AS date)
          BETWEEN date_add('day', -13, current_date)
              AND current_date

    GROUP BY 1
) online_time
    ON u."#account_id" = online_time."#account_id"

LEFT JOIN
(
    SELECT DISTINCT
        cast(e."#account_id" AS varchar) AS "#account_id",
        1 AS signed_today

    FROM ta.v_event_41 e

    WHERE e."$part_event" = 'daily_sign_log'
      AND e."domain" = 'release'
      AND e."#account_id" IS NOT NULL
      AND cast(e."$part_date" AS date) = current_date
      AND e."#event_time" <= localtimestamp
      AND trim(
              cast(e."sign_name" AS varchar)
          ) IN (
              '七日签到',
              '福利签到',
              '豪华签到',
              '超值签到'
          )
) sign_today
    ON u."#account_id" = sign_today."#account_id"

LEFT JOIN
(
    SELECT
        cast(e."#account_id" AS varchar) AS "#account_id",

        max_by(
            try_cast(
                try_cast(e."season" AS double)
                AS bigint
            ),
            e."#event_time"
        ) AS season_id

    FROM ta.v_event_41 e

    WHERE e."$part_event" = 'in_out_log'
      AND e."domain" = 'release'
      AND e."#account_id" IS NOT NULL
      AND e."season" IS NOT NULL
      AND e."#event_time" <= localtimestamp
      AND cast(e."$part_date" AS date) <= current_date

    GROUP BY 1
) season
    ON u."#account_id" = season."#account_id"

ORDER BY 1
;
  
