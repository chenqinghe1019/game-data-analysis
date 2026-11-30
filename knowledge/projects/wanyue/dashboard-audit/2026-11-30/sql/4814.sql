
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
        max(CASE WHEN rn = 1 THEN product_name END) AS "礼包名"
    FROM pay_ranked
    GROUP BY "#account_id"
),
date_base AS (
    SELECT
        "新增日期",
        count(DISTINCT "#account_id") AS new_accounts
    FROM new_account
    GROUP BY "新增日期"
),
date_pay_base AS (
    SELECT
        n."新增日期",
        count(DISTINCT p."#account_id") AS day1_pay_accounts,
        sum(p.day1_pay_rmb) AS day1_pay_amount
    FROM new_account n
    JOIN day1_pay p
      ON n."#account_id" = p."#account_id"
    GROUP BY n."新增日期"
),
product_pay AS (
    SELECT
        n."新增日期",
        p."礼包名",
        count(DISTINCT p."#account_id") AS pay_accounts,
        sum(p.day1_pay_rmb) AS pay_amount
    FROM new_account n
    JOIN day1_pay p
      ON n."#account_id" = p."#account_id"
    GROUP BY
        n."新增日期",
        p."礼包名"
)
SELECT
    p."新增日期",
    p."礼包名",
    b.new_accounts AS "新增人数",
    p.pay_accounts AS "付费人数",
    round(p.pay_accounts * 1.0000 / NULLIF(b.new_accounts, 0), 4) AS "付费率",
    round(p.pay_accounts * 1.0000 / NULLIF(pb.day1_pay_accounts, 0), 4) AS "付费人数占比",
    round(p.pay_amount, 2) AS "付费金额",
    round(p.pay_amount * 1.0000 / NULLIF(pb.day1_pay_amount, 0), 4) AS "付费金额占比",
    round(p.pay_amount / NULLIF(p.pay_accounts, 0), 2) AS "ARPPU"
FROM product_pay p
JOIN date_base b
  ON p."新增日期" = b."新增日期"
JOIN date_pay_base pb
  ON p."新增日期" = pb."新增日期"
ORDER BY
    p."新增日期" DESC,
    p.pay_accounts DESC,
    p.pay_amount DESC,
    p."礼包名"
