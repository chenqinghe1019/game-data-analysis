SELECT
    date(openid_create_role) AS "新增日期",
    active_channel,
    count(DISTINCT if(login_days = 1, player_identity, NULL)) AS "新增",
    cast(
        round(
            count(DISTINCT if(login_days = 2, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "2留",
    cast(
        round(
            count(DISTINCT if(login_days = 3, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "3留",
    cast(
        round(
            count(DISTINCT if(login_days = 4, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "4留",
    cast(
        round(
            count(DISTINCT if(login_days = 5, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "5留",
    cast(
        round(
            count(DISTINCT if(login_days = 6, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "6留",
    cast(
        round(
            count(DISTINCT if(login_days = 7, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "7留",
    cast(
        round(
            count(DISTINCT if(login_days = 8, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "8留",
    cast(
        round(
            count(DISTINCT if(login_days = 9, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "9留",
    cast(
        round(
            count(DISTINCT if(login_days = 10, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "10留",
    cast(
        round(
            count(DISTINCT if(login_days = 11, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "11留",
    cast(
        round(
            count(DISTINCT if(login_days = 12, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "12留",
    cast(
        round(
            count(DISTINCT if(login_days = 13, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "13留",
    cast(
        round(
            count(DISTINCT if(login_days = 14, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "14留",
    cast(
        round(
            count(DISTINCT if(login_days = 21, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "21留",
    cast(
        round(
            count(DISTINCT if(login_days = 30, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "30留",
    cast(
        round(
            count(DISTINCT if(login_days = 45, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "45留",
    cast(
        round(
            count(DISTINCT if(login_days = 60, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "60留",
    cast(
        round(
            count(DISTINCT if(login_days = 75, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "75留",
    cast(
        round(
            count(DISTINCT if(login_days = 90, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "90留",
    cast(
        round(
            count(DISTINCT if(login_days = 105, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "105留",
    cast(
        round(
            count(DISTINCT if(login_days = 120, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "120留",
    cast(
        round(
            count(DISTINCT if(login_days = 135, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "135留",
    cast(
        round(
            count(DISTINCT if(login_days = 150, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "150留",
    cast(
        round(
            count(DISTINCT if(login_days = 180, player_identity, NULL)) * 100.00
            / nullif(count(DISTINCT if(login_days = 1, player_identity, NULL)), 0),
            2
        ) AS varchar
    ) || '%' AS "180留"
FROM
(
    SELECT
        u.active_channel,
        u.ad_platform,
        u.player_identity,
        u.openid_create_role,
        date_diff('day', date(u.openid_create_role), a.login_date) + 1 AS login_days
    FROM
    (
        SELECT
            "#account_id",
            max(player_identity) AS player_identity,
            max(active_channel) AS active_channel,
            max(ad_platform) AS ad_platform,
            max(openid_create_role) AS openid_create_role
        FROM
        (
            SELECT
                "#account_id",
                player_identity,
                first_value(channel_value) OVER (
                    PARTITION BY player_identity
                    ORDER BY create_role_time, "#account_id"
                ) AS active_channel,
                first_value(ad_platform_value) OVER (
                    PARTITION BY player_identity
                    ORDER BY create_role_time, "#account_id"
                ) AS ad_platform,
                min(create_role_time) OVER (
                    PARTITION BY player_identity
                ) AS openid_create_role
            FROM
            (
                SELECT
                    "#account_id",
                    create_role_time,
                    coalesce(
                        nullif(trim(cast(nb_open_id AS varchar)), ''),
                        nullif(trim(cast(open_id AS varchar)), ''),
                        cast("#account_id" AS varchar)
                    ) AS player_identity,
                    coalesce(
                        nullif(trim(cast(channel_id AS varchar)), ''),
                        '未知渠道'
                    ) AS channel_value,
                    coalesce(
                        nullif(trim(cast(ad_platform AS varchar)), ''),
                        'natural'
                    ) AS ad_platform_value
                FROM ta.v_user_41
                WHERE "domain" = 'release'
                  AND "#reg_time" IS NOT NULL
                  AND create_role_time IS NOT NULL
                  AND "#account_id" IS NOT NULL
            ) u0
        ) u1
        GROUP BY "#account_id"
    ) u
    INNER JOIN
    (
        SELECT
            "#account_id",
            date("$part_date") AS login_date
        FROM ta.v_event_41
        WHERE "$part_event" = 'in_out_log'
          AND "domain" = 'release'
          AND "$part_date" >= '2025-03-13'
          AND date("$part_date") <= date_add('day', -1, date(now()))
          AND "#account_id" IS NOT NULL
        GROUP BY
            "#account_id",
            date("$part_date")
    ) a
        ON u."#account_id" = a."#account_id"
    WHERE a.login_date >= date(u.openid_create_role)
)
WHERE date(openid_create_role)${Time:time2}
  AND ad_platform${Text:text6}
  AND active_channel${Text:text5}
  ${Selector:selector4}
GROUP BY
    date(openid_create_role),
    active_channel
ORDER BY
    date(openid_create_role),
    active_channel