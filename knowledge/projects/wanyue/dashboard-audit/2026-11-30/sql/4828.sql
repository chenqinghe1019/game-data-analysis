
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
    WHERE date(create_role_ts) BETWEEN date '2026-06-01' AND date '2026-06-03'
),
month_card_product AS (
    SELECT DISTINCT CAST("product_id@product_id" AS double) AS product_id
    FROM ta_dim.dim_44_0_21188
    WHERE "product_id@name" = '畅玩月卡'
),
month_card_pay AS (
    SELECT
        e."#account_id",
        e."#event_time",
        e."order_id",
        row_number() OVER (
            PARTITION BY e."#account_id"
            ORDER BY e."#event_time", e."order_id"
        ) AS rn
    FROM ta.v_event_44 e
    JOIN new_account n
      ON e."#account_id" = n."#account_id"
    JOIN month_card_product p
      ON CAST(e."product_id" AS double) = p.product_id
    WHERE e."$part_event" = 'pay_log'
      AND e."#account_id" IS NOT NULL
      AND e."product_id" IS NOT NULL
      AND CAST(e."$part_date" AS date) >= date '2026-06-01'
      AND CAST(e."payment" AS double) > 0
),
first_month_card_pay AS (
    SELECT
        n."新增日期",
        p."#account_id",
        p."#event_time" AS first_pay_time
    FROM month_card_pay p
    JOIN new_account n
      ON p."#account_id" = n."#account_id"
    WHERE p.rn = 1
),
buyer_rollup AS (
    SELECT
        CASE WHEN grouping("新增日期") = 1 THEN '汇总' ELSE "新增日期" END AS "新增日期",
        grouping("新增日期") AS date_grouping,
        count(DISTINCT "#account_id") AS buyer_count
    FROM first_month_card_pay
    GROUP BY GROUPING SETS (("新增日期"), ())
),
direct_buyers AS (
    SELECT
        p."新增日期",
        p."#account_id"
    FROM first_month_card_pay p
    LEFT JOIN ta.v_event_44 a
      ON a."#account_id" = p."#account_id"
     AND a."$part_event" = 'ad_log'
     AND a."#event_time" < p.first_pay_time
     AND CAST(a."$part_date" AS date) BETWEEN date '2026-06-01' AND date(p.first_pay_time)
    GROUP BY
        p."新增日期",
        p."#account_id"
    HAVING count(a."#event_time") = 0
),
direct_rollup AS (
    SELECT
        CASE WHEN grouping("新增日期") = 1 THEN '汇总' ELSE "新增日期" END AS "新增日期",
        grouping("新增日期") AS date_grouping,
        count(DISTINCT "#account_id") AS direct_buy_count
    FROM direct_buyers
    GROUP BY GROUPING SETS (("新增日期"), ())
),
ad_events AS (
    SELECT
        p."新增日期",
        coalesce(CAST(a."location_id" AS varchar), '未知广告位') AS "local_id",
        p."#account_id",
        a."change_reason"
    FROM first_month_card_pay p
    JOIN ta.v_event_44 a
      ON a."#account_id" = p."#account_id"
     AND a."$part_event" = 'ad_log'
     AND a."#event_time" < p.first_pay_time
     AND CAST(a."$part_date" AS date) BETWEEN date '2026-06-01' AND date(p.first_pay_time)
),
ad_rollup AS (
    SELECT
        CASE WHEN grouping("新增日期") = 1 THEN '汇总' ELSE "新增日期" END AS "新增日期",
        CASE WHEN grouping("local_id") = 1 THEN '汇总' ELSE "local_id" END AS "local_id",
        grouping("新增日期") AS date_grouping,
        grouping("local_id") AS local_grouping,
        count(DISTINCT "#account_id") AS ad_buyer_count,
        count(CASE WHEN "change_reason" = '点击' THEN 1 END) AS click_count,
        count(CASE WHEN "change_reason" = '完成' THEN 1 END) AS complete_count,
        count(CASE WHEN "change_reason" = '取消' THEN 1 END) AS cancel_count,
        count(CASE WHEN "change_reason" = '没有广告' THEN 1 END) AS no_ad_count
    FROM ad_events
    GROUP BY GROUPING SETS (
        ("新增日期", "local_id"),
        ("新增日期"),
        ("local_id"),
        ()
    )
),
result_rows AS (
    SELECT
        a."新增日期",
        a."local_id",
        b.buyer_count AS "畅玩月卡购买人数",
        coalesce(d.direct_buy_count, 0) AS "没看广告直接购买人数",
        a.ad_buyer_count AS "看过该广告位购买人数",
        a.click_count AS "购买前广告总次数",
        round(a.click_count * 1.0000 / NULLIF(b.buyer_count, 0), 2) AS "人均购买前广告次数",
        a.click_count AS "点击次数",
        a.complete_count AS "完成次数",
        a.cancel_count AS "取消次数",
        a.no_ad_count AS "没有广告次数",
        round(a.complete_count * 1.0000 / NULLIF(a.click_count, 0), 4) AS "完成率",
        round(a.cancel_count * 1.0000 / NULLIF(a.click_count, 0), 4) AS "取消率",
        round(a.no_ad_count * 1.0000 / NULLIF(a.click_count, 0), 4) AS "没有广告率",
        a.date_grouping,
        a.local_grouping
    FROM ad_rollup a
    JOIN buyer_rollup b
      ON a.date_grouping = b.date_grouping
     AND a."新增日期" = b."新增日期"
    LEFT JOIN direct_rollup d
      ON a.date_grouping = d.date_grouping
     AND a."新增日期" = d."新增日期"
)
SELECT
    "新增日期",
    "local_id",
    "畅玩月卡购买人数",
    "没看广告直接购买人数",
    "看过该广告位购买人数",
    "购买前广告总次数",
    "人均购买前广告次数",
    "点击次数",
    "完成次数",
    "取消次数",
    "没有广告次数",
    "完成率",
    "取消率",
    "没有广告率"
FROM result_rows
ORDER BY
    date_grouping,
    "新增日期",
    local_grouping,
    "local_id";
