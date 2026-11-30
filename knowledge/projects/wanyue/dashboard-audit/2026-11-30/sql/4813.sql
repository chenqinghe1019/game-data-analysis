
WITH new_account AS (
    SELECT
        "#account_id",
        create_role_ts,
        date_format(create_role_ts, '%Y-%m-%d') AS "新增日期"
    FROM (
        SELECT
            "#account_id",
            from_unixtime(CAST(
                CASE
                    WHEN min("create_role_time") > 10000000000 THEN min("create_role_time") / 1000
                    ELSE min("create_role_time")
                END AS bigint
            )) AS create_role_ts
        FROM ta.v_user_44
        WHERE "#account_id" IS NOT NULL
          AND "create_role_time" IS NOT NULL
          AND "domain" = 'release'
        GROUP BY "#account_id"
    ) t
    WHERE date(create_role_ts) ${Time:time1}
),

pay_event AS (
    SELECT
        e."#account_id",
        e."#event_time",
        e."order_id",
        COALESCE(NULLIF(e."product_name", ''), '未知礼包') AS product_name,
        CAST(e."payment" AS double) / 100.0 AS payment_rmb
    FROM ta.v_event_44 e
    JOIN new_account n
      ON e."#account_id" = n."#account_id"
     AND CAST(e."$part_date" AS date) = date(n.create_role_ts)
    WHERE e."$part_event" = 'pay_log'
      AND e."#account_id" IS NOT NULL
      AND CAST(e."payment" AS double) > 0
),
pay_ranked AS (
    SELECT
        *,
        row_number() OVER (
            PARTITION BY "#account_id"
            ORDER BY "#event_time", order_id
        ) AS rn
    FROM pay_event
),
day1_pay AS (
    SELECT
        "#account_id",
        sum(payment_rmb) AS day1_pay_rmb,
        max(CASE WHEN rn = 1 THEN product_name END) AS first_product_name
    FROM pay_ranked
    GROUP BY "#account_id"
),
account_fact AS (
    SELECT
        n."新增日期",
        n."#account_id",
        p.first_product_name AS "礼包名",
        p.day1_pay_rmb AS day1_pay_rmb,
        CASE
            WHEN p.day1_pay_rmb < 6 THEN '01_0-6'
            WHEN p.day1_pay_rmb < 30 THEN '02_6-30'
            WHEN p.day1_pay_rmb < 68 THEN '03_30-68'
            WHEN p.day1_pay_rmb < 128 THEN '04_68-128'
            WHEN p.day1_pay_rmb < 328 THEN '05_128-328'
            ELSE '06_328+'
        END AS "首日付费层级",
        1 AS is_ice_break
    FROM new_account n
    JOIN day1_pay p
      ON n."#account_id" = p."#account_id"
),
date_base AS (
    SELECT
        "新增日期",
        count(DISTINCT "#account_id") AS new_accounts
    FROM new_account
    GROUP BY "新增日期"
)
SELECT
    a."新增日期",
    a."礼包名",
    a."首日付费层级",
    b.new_accounts AS "新增账号数",
    count(DISTINCT a."#account_id") AS "分组账号数",
    count(DISTINCT CASE WHEN a.is_ice_break = 1 THEN a."#account_id" END) AS "首日破冰账号数",
    round(
        count(DISTINCT CASE WHEN a.is_ice_break = 1 THEN a."#account_id" END) * 1.0000
            / NULLIF(b.new_accounts, 0),
        4
    ) AS "首日破冰率",
    round(sum(a.day1_pay_rmb), 2) AS "首日付费金额",
    round(
        sum(a.day1_pay_rmb)
            / NULLIF(count(DISTINCT CASE WHEN a.is_ice_break = 1 THEN a."#account_id" END), 0),
        2
    ) AS "首日破冰ARPPU"
FROM account_fact a
JOIN date_base b
  ON a."新增日期" = b."新增日期"
GROUP BY
    a."新增日期",
    a."礼包名",
    a."首日付费层级",
    b.new_accounts
ORDER BY
    a."新增日期" DESC,
    a."首日付费层级",
    "首日破冰账号数" DESC,
    a."礼包名"
