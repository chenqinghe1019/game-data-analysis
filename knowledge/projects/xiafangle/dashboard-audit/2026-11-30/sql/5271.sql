SELECT
    a.active_channel,
    coalesce(ch.channel_name, '未获取') AS "项目",
    cast(ch.gravity_app_id AS varchar) AS "APPID",
    a.cohort_date AS "日期",
    round(coalesce(b.cost, 0), 2) AS "前端消耗",
    a.new_players AS "新增玩家数",
    a.first_day_pay_players AS "新增首日付费玩家数",
    a.payment_1 AS "新增首日充值金额",

    cast(
        coalesce(round(a.payment_1 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_1,

    cast(
        coalesce(round(a.payment_2 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_2,

    cast(
        coalesce(round(a.payment_3 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_3,

    cast(
        coalesce(round(a.payment_4 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_4,

    cast(
        coalesce(round(a.payment_5 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_5,

    cast(
        coalesce(round(a.payment_6 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_6,

    cast(
        coalesce(round(a.payment_7 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_7,

    cast(
        coalesce(round(a.payment_8 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_8,

    cast(
        coalesce(round(a.payment_9 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_9,

    cast(
        coalesce(round(a.payment_10 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_10,

    cast(
        coalesce(round(a.payment_11 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_11,

    cast(
        coalesce(round(a.payment_12 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_12,

    cast(
        coalesce(round(a.payment_13 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_13,

    cast(
        coalesce(round(a.payment_14 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_14,

    cast(
        coalesce(round(a.payment_21 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_21,

    cast(
        coalesce(round(a.payment_30 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_30,

    cast(
        coalesce(round(a.payment_45 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_45,

    cast(
        coalesce(round(a.payment_60 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_60,

    cast(
        coalesce(round(a.payment_75 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_75,

    cast(
        coalesce(round(a.payment_90 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_90,

    cast(
        coalesce(round(a.payment_105 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_105,

    cast(
        coalesce(round(a.payment_120 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_120,

    cast(
        coalesce(round(a.payment_135 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_135,

    cast(
        coalesce(round(a.payment_150 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_150,

    cast(
        coalesce(round(a.payment_180 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_180,

    cast(
        coalesce(round(a.payment_210 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_210,

    cast(
        coalesce(round(a.payment_240 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_240,

    cast(
        coalesce(round(a.payment_270 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_270,

    cast(
        coalesce(round(a.payment_300 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_300,

    cast(
        coalesce(round(a.payment_330 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_330,

    cast(
        coalesce(round(a.payment_360 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_360,

    cast(
        coalesce(round(a.payment_390 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_390,

    cast(
        coalesce(round(a.payment_420 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_420,

    cast(
        coalesce(round(a.payment_450 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_450,

    cast(
        coalesce(round(a.payment_480 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_480,

    cast(
        coalesce(round(a.payment_510 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_510,

    cast(
        coalesce(round(a.payment_540 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_540,

    cast(
        coalesce(round(a.payment_570 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_570,

    cast(
        coalesce(round(a.payment_600 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_600,

    cast(
        coalesce(round(a.payment_630 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_630,

    cast(
        coalesce(round(a.payment_660 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_660,

    cast(
        coalesce(round(a.payment_690 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_690,

    cast(
        coalesce(round(a.payment_720 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_720,

    cast(
        coalesce(round(a.payment_750 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_750,

    cast(
        coalesce(round(a.payment_780 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_780,

    cast(
        coalesce(round(a.payment_810 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_810,

    cast(
        coalesce(round(a.payment_840 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_840,

    cast(
        coalesce(round(a.payment_870 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_870,

    cast(
        coalesce(round(a.payment_900 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_900,

    cast(
        coalesce(round(a.payment_930 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_930,

    cast(
        coalesce(round(a.payment_960 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_960,

    cast(
        coalesce(round(a.payment_990 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_990,

    cast(
        coalesce(round(a.payment_1020 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_1020,

    cast(
        coalesce(round(a.payment_1050 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_1050,

    cast(
        coalesce(round(a.payment_1080 * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_1080,

    cast(
        coalesce(round(a.payment_all * 100.00 / nullif(b.cost, 0), 2), 0.00)
        AS varchar
    ) || '%' AS Roi_all

FROM
(
    SELECT
        active_channel,
        date(openid_create_role) AS cohort_date,
        count(DISTINCT player_identity) AS new_players,
        count(DISTINCT if(pay_days = 1, player_identity, NULL)) AS first_day_pay_players,

        round(sum(if(pay_days <= 1, payment, 0)), 2) AS payment_1,
        round(sum(if(pay_days <= 2, payment, 0)), 2) AS payment_2,
        round(sum(if(pay_days <= 3, payment, 0)), 2) AS payment_3,
        round(sum(if(pay_days <= 4, payment, 0)), 2) AS payment_4,
        round(sum(if(pay_days <= 5, payment, 0)), 2) AS payment_5,
        round(sum(if(pay_days <= 6, payment, 0)), 2) AS payment_6,
        round(sum(if(pay_days <= 7, payment, 0)), 2) AS payment_7,
        round(sum(if(pay_days <= 8, payment, 0)), 2) AS payment_8,
        round(sum(if(pay_days <= 9, payment, 0)), 2) AS payment_9,
        round(sum(if(pay_days <= 10, payment, 0)), 2) AS payment_10,
        round(sum(if(pay_days <= 11, payment, 0)), 2) AS payment_11,
        round(sum(if(pay_days <= 12, payment, 0)), 2) AS payment_12,
        round(sum(if(pay_days <= 13, payment, 0)), 2) AS payment_13,
        round(sum(if(pay_days <= 14, payment, 0)), 2) AS payment_14,
        round(sum(if(pay_days <= 21, payment, 0)), 2) AS payment_21,
        round(sum(if(pay_days <= 30, payment, 0)), 2) AS payment_30,
        round(sum(if(pay_days <= 45, payment, 0)), 2) AS payment_45,
        round(sum(if(pay_days <= 60, payment, 0)), 2) AS payment_60,
        round(sum(if(pay_days <= 75, payment, 0)), 2) AS payment_75,
        round(sum(if(pay_days <= 90, payment, 0)), 2) AS payment_90,
        round(sum(if(pay_days <= 105, payment, 0)), 2) AS payment_105,
        round(sum(if(pay_days <= 120, payment, 0)), 2) AS payment_120,
        round(sum(if(pay_days <= 135, payment, 0)), 2) AS payment_135,
        round(sum(if(pay_days <= 150, payment, 0)), 2) AS payment_150,
        round(sum(if(pay_days <= 180, payment, 0)), 2) AS payment_180,
        round(sum(if(pay_days <= 210, payment, 0)), 2) AS payment_210,
        round(sum(if(pay_days <= 240, payment, 0)), 2) AS payment_240,
        round(sum(if(pay_days <= 270, payment, 0)), 2) AS payment_270,
        round(sum(if(pay_days <= 300, payment, 0)), 2) AS payment_300,
        round(sum(if(pay_days <= 330, payment, 0)), 2) AS payment_330,
        round(sum(if(pay_days <= 360, payment, 0)), 2) AS payment_360,
        round(sum(if(pay_days <= 390, payment, 0)), 2) AS payment_390,
        round(sum(if(pay_days <= 420, payment, 0)), 2) AS payment_420,
        round(sum(if(pay_days <= 450, payment, 0)), 2) AS payment_450,
        round(sum(if(pay_days <= 480, payment, 0)), 2) AS payment_480,
        round(sum(if(pay_days <= 510, payment, 0)), 2) AS payment_510,
        round(sum(if(pay_days <= 540, payment, 0)), 2) AS payment_540,
        round(sum(if(pay_days <= 570, payment, 0)), 2) AS payment_570,
        round(sum(if(pay_days <= 600, payment, 0)), 2) AS payment_600,
        round(sum(if(pay_days <= 630, payment, 0)), 2) AS payment_630,
        round(sum(if(pay_days <= 660, payment, 0)), 2) AS payment_660,
        round(sum(if(pay_days <= 690, payment, 0)), 2) AS payment_690,
        round(sum(if(pay_days <= 720, payment, 0)), 2) AS payment_720,
        round(sum(if(pay_days <= 750, payment, 0)), 2) AS payment_750,
        round(sum(if(pay_days <= 780, payment, 0)), 2) AS payment_780,
        round(sum(if(pay_days <= 810, payment, 0)), 2) AS payment_810,
        round(sum(if(pay_days <= 840, payment, 0)), 2) AS payment_840,
        round(sum(if(pay_days <= 870, payment, 0)), 2) AS payment_870,
        round(sum(if(pay_days <= 900, payment, 0)), 2) AS payment_900,
        round(sum(if(pay_days <= 930, payment, 0)), 2) AS payment_930,
        round(sum(if(pay_days <= 960, payment, 0)), 2) AS payment_960,
        round(sum(if(pay_days <= 990, payment, 0)), 2) AS payment_990,
        round(sum(if(pay_days <= 1020, payment, 0)), 2) AS payment_1020,
        round(sum(if(pay_days <= 1050, payment, 0)), 2) AS payment_1050,
        round(sum(if(pay_days <= 1080, payment, 0)), 2) AS payment_1080,
        round(sum(payment), 2) AS payment_all

    FROM
    (
        SELECT
            u.player_identity,
            u.active_channel,
            u.ad_platform,
            u.openid_create_role,
            cast(p.payment AS double) / 100 AS payment,

            date_diff(
                'day',
                date(u.openid_create_role),
                p.pay_date
            ) + 1 AS pay_days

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

        LEFT JOIN
        (
            SELECT
                "#account_id",
                date("$part_date") AS pay_date,
                payment

            FROM ta.v_event_41

            WHERE "$part_event" = 'pay_log'
              AND "domain" = 'release'
              AND payment > 0
              AND "$part_date" >= '2025-03-13'
              AND date("$part_date") <= date_add('day', -1, date(now()))
              AND "#account_id" IS NOT NULL
        ) p
            ON u."#account_id" = p."#account_id"
           AND p.pay_date >= date(u.openid_create_role)

        WHERE date(u.openid_create_role) >= date('2025-03-13')
          AND date(u.openid_create_role) <= date_add('day', -1, date(now()))

          AND u.active_channel IN
          (
              SELECT DISTINCT
                  cast("channel_id" AS varchar)
              FROM ta_ext.channel_id_41
              WHERE "gravity_app_id" IS NOT NULL
          )
    ) cohort_pay

    GROUP BY
        active_channel,
        date(openid_create_role)
) a

INNER JOIN
(
    SELECT
        cast("channel_id" AS varchar) AS channel_id,
        max(cast("channel_name" AS varchar)) AS channel_name,
        max(cast("channel_type" AS varchar)) AS channel_type,
        max(
            cast(
                cast(
                    try_cast(
                        trim(cast("gravity_app_id" AS varchar))
                        AS double
                    ) AS bigint
                ) AS varchar
            )
        ) AS gravity_app_id

    FROM ta_ext.channel_id_41

    WHERE "channel_id" IS NOT NULL
      AND "gravity_app_id" IS NOT NULL

    GROUP BY
        cast("channel_id" AS varchar)
) ch
    ON a.active_channel = ch.channel_id

LEFT JOIN
(
    SELECT
        gravity_app_id,
        cost_date,
        round(sum(cost), 2) AS cost

    FROM
    (
        SELECT
            row_number() OVER (
                PARTITION BY
                    try_cast(
                        substr(cast(e.ge_date AS varchar), 1, 10)
                        AS date
                    ),
                    cast(
                        try_cast(
                            trim(cast(e.ge_app_id AS varchar))
                            AS double
                        ) AS bigint
                    ),
                    coalesce(
                        nullif(
                            trim(cast(e.ge_ad_platform AS varchar)),
                            ''
                        ),
                        'natural'
                    )
                ORDER BY e."#event_time" DESC
            ) AS rn,

            try_cast(
                substr(cast(e.ge_date AS varchar), 1, 10)
                AS date
            ) AS cost_date,

            cast(
                cast(
                    try_cast(
                        trim(cast(e.ge_app_id AS varchar))
                        AS double
                    ) AS bigint
                ) AS varchar
            ) AS gravity_app_id,

            coalesce(
                nullif(
                    trim(cast(e.ge_ad_platform AS varchar)),
                    ''
                ),
                'natural'
            ) AS media_platform,

            coalesce(
                try_cast(e.ge_ad_cost AS double),
                0
            ) AS cost

        FROM ta.v_event_41 e

        WHERE e."$part_event" = 'roi_ad_platform'
          AND e."$part_date" >= '2025-03-13'
          AND date(e."$part_date") <= date_add('day', 0, date(now()))

          AND cast(
              cast(
                  try_cast(
                      trim(cast(e.ge_app_id AS varchar))
                      AS double
                  ) AS bigint
              ) AS varchar
          ) IN
          (
              SELECT DISTINCT
                  cast(
                      cast(
                          try_cast(
                              trim(cast("gravity_app_id" AS varchar))
                              AS double
                          ) AS bigint
                      ) AS varchar
                  )
              FROM ta_ext.channel_id_41
              WHERE "gravity_app_id" IS NOT NULL
          )
    ) cost_snapshot

    WHERE rn = 1
      AND media_platform <> 'natural'
      AND cost_date IS NOT NULL

    GROUP BY
        gravity_app_id,
        cost_date
) b
    ON ch.gravity_app_id = b.gravity_app_id
   AND a.cohort_date = b.cost_date

ORDER BY
    a.active_channel,
    a.cohort_date